// Android: engine file access inside SAF linked folders, without copying.
//
// A SAF linked root (app/lib/local_roots.dart, LocalRootKind.saf) has a
// staging directory `<cache>/roots/<id>` that stands for the user's tree. The
// engine opens files by PATH (fopen/stat/opendir in ~30 vendored libraries) and
// looks for companions by NAME next to the module. Instead of copying the file
// and its neighbours there before each load, the plugin is linked with
// `-Wl,--wrap=<fn>` (android/CMakeLists.txt): every call from our .so lands
// here first. A path outside a registered root goes straight to libc. A path
// inside one is served from the real tree through JNI → Kotlin
// (RewampAudioPlugin.vfs*): the document is resolved by names and opened with
// ContentResolver.openFileDescriptor, and the fd is handed to fdopen.
//
// Rules:
//  - a FILE already present in the staging dir wins (earlier copy, or the
//    fallback copy below); a DIRECTORY is always listed from the tree, since
//    the staging copy holds only what was copied.
//  - read-only: any write mode goes to libc unchanged.
//  - a provider that returns an unseekable fd (pipe — some cloud providers)
//    is answered by a copy into the staging dir, then a plain fopen.
//  - C++ streams (std::ifstream) are NOT covered: they call fopen inside
//    libc++_shared.so, outside this link.

#include <jni.h>
#include <android/log.h>
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#include <string>
#include <vector>

#include "../rewamp_audio.h"

#define VLOG(...) __android_log_print(ANDROID_LOG_INFO, "RewampVfs", __VA_ARGS__)

extern "C" {
FILE* __real_fopen(const char* path, const char* mode);
FILE* __real_fopen64(const char* path, const char* mode);
int   __real_stat(const char* path, struct stat* st);
int   __real_lstat(const char* path, struct stat* st);
int   __real_stat64(const char* path, struct stat64* st);
int   __real_lstat64(const char* path, struct stat64* st);
int   __real_access(const char* path, int mode);
DIR*  __real_opendir(const char* path);
struct dirent*   __real_readdir(DIR* d);
struct dirent64* __real_readdir64(DIR* d);
int   __real_closedir(DIR* d);
void  __real_rewinddir(DIR* d);
long  __real_telldir(DIR* d);
void  __real_seekdir(DIR* d, long loc);
int   __real_dirfd(DIR* d);
}

// ── JNI state ───────────────────────────────────────────────────────────────
static JavaVM* g_vm  = nullptr;
static jclass  g_cls = nullptr;
static jmethodID g_open = nullptr, g_stat = nullptr, g_list = nullptr;

extern "C" JNIEXPORT void JNICALL
Java_com_modizer_rewamp_rewamp_1audio_RewampAudioPlugin_nativeVfsAttach(
        JNIEnv* env, jclass cls) {
    env->GetJavaVM(&g_vm);
    if (g_cls) env->DeleteGlobalRef(g_cls);
    g_cls  = (jclass)env->NewGlobalRef(cls);
    g_open = env->GetStaticMethodID(cls, "vfsOpen",
                 "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I");
    g_stat = env->GetStaticMethodID(cls, "vfsStat",
                 "(Ljava/lang/String;Ljava/lang/String;)[J");
    g_list = env->GetStaticMethodID(cls, "vfsList",
                 "(Ljava/lang/String;Ljava/lang/String;)[Ljava/lang/String;");
    if (env->ExceptionCheck()) {
        env->ExceptionClear();
        g_open = g_stat = g_list = nullptr;
        VLOG("vfs methods not found — direct SAF reads disabled");
    }
}

namespace {

// Attaches the calling thread for the duration of one call. Detaching matters:
// ART aborts a native thread that exits while still attached, and the loads run
// on Dart isolate threads we do not own.
struct JniScope {
    JNIEnv* env = nullptr;
    bool attached = false;
    JniScope() {
        if (!g_vm || !g_cls) return;
        if (g_vm->GetEnv((void**)&env, JNI_VERSION_1_6) == JNI_EDETACHED) {
            if (g_vm->AttachCurrentThread(&env, nullptr) != JNI_OK) { env = nullptr; return; }
            attached = true;
        }
    }
    ~JniScope() { if (attached) g_vm->DetachCurrentThread(); }
    bool ok() const { return env != nullptr; }
    bool failed() {
        if (!env->ExceptionCheck()) return false;
        env->ExceptionClear();
        return true;
    }
};

struct Root { std::string dir; std::string uri; };
pthread_mutex_t g_roots_lock = PTHREAD_MUTEX_INITIALIZER;
std::vector<Root> g_roots;
// Re-entrance guard: JNI/ART itself may stat or open files on this thread.
thread_local int t_depth = 0;

// Collapses "//" and resolves "." / ".." so a resolver's "dir/../x" still maps.
std::string normalize(const char* path) {
    std::vector<std::string> parts;
    const char* s = path;
    while (*s) {
        while (*s == '/') s++;
        const char* e = s;
        while (*e && *e != '/') e++;
        std::string seg(s, e - s);
        if (seg == "..") { if (!parts.empty()) parts.pop_back(); }
        else if (!seg.empty() && seg != ".") parts.push_back(seg);
        s = e;
    }
    std::string out;
    for (auto& p : parts) { out += '/'; out += p; }
    return out.empty() ? "/" : out;
}

// path inside a registered root ⇒ (uri, rel). rel "" = the root itself.
bool lookup(const char* path, std::string* uri, std::string* rel) {
    if (!path || path[0] != '/' || t_depth > 0 || !g_open) return false;
    pthread_mutex_lock(&g_roots_lock);
    bool empty = g_roots.empty();
    pthread_mutex_unlock(&g_roots_lock);
    if (empty) return false;
    std::string n = normalize(path);
    bool hit = false;
    pthread_mutex_lock(&g_roots_lock);
    for (auto& r : g_roots) {
        if (n == r.dir) { *uri = r.uri; rel->clear(); hit = true; break; }
        if (n.size() > r.dir.size() && n.compare(0, r.dir.size(), r.dir) == 0 &&
            n[r.dir.size()] == '/') {
            *uri = r.uri; *rel = n.substr(r.dir.size() + 1); hit = true; break;
        }
    }
    pthread_mutex_unlock(&g_roots_lock);
    return hit;
}

bool readOnly(const char* mode) {
    return mode && !strpbrk(mode, "wa+");
}

// ≥0 fd · -1 absent · -2 copied to `copyTo` (retry with libc)
int vfsOpen(const std::string& uri, const std::string& rel, const char* copyTo) {
    JniScope j;
    if (!j.ok()) return -1;
    t_depth++;
    jstring a = j.env->NewStringUTF(uri.c_str());
    jstring b = j.env->NewStringUTF(rel.c_str());
    jstring c = j.env->NewStringUTF(copyTo);
    jint fd = j.env->CallStaticIntMethod(g_cls, g_open, a, b, c);
    if (j.failed()) fd = -1;
    j.env->DeleteLocalRef(a); j.env->DeleteLocalRef(b); j.env->DeleteLocalRef(c);
    t_depth--;
    return fd;
}

// kind 0 absent, 1 file, 2 dir
bool vfsStat(const std::string& uri, const std::string& rel,
             long long* kind, long long* size, long long* mtimeMs) {
    JniScope j;
    if (!j.ok()) return false;
    t_depth++;
    jstring a = j.env->NewStringUTF(uri.c_str());
    jstring b = j.env->NewStringUTF(rel.c_str());
    jlongArray arr = (jlongArray)j.env->CallStaticObjectMethod(g_cls, g_stat, a, b);
    bool ok = false;
    if (!j.failed() && arr && j.env->GetArrayLength(arr) >= 3) {
        jlong v[3];
        j.env->GetLongArrayRegion(arr, 0, 3, v);
        *kind = v[0]; *size = v[1]; *mtimeMs = v[2];
        ok = true;
    }
    if (arr) j.env->DeleteLocalRef(arr);
    j.env->DeleteLocalRef(a); j.env->DeleteLocalRef(b);
    t_depth--;
    return ok;
}

bool vfsList(const std::string& uri, const std::string& rel,
             std::vector<std::string>* out) {
    JniScope j;
    if (!j.ok()) return false;
    t_depth++;
    jstring a = j.env->NewStringUTF(uri.c_str());
    jstring b = j.env->NewStringUTF(rel.c_str());
    jobjectArray arr = (jobjectArray)j.env->CallStaticObjectMethod(g_cls, g_list, a, b);
    bool ok = false;
    if (!j.failed() && arr) {
        jsize n = j.env->GetArrayLength(arr);
        for (jsize i = 0; i < n; i++) {
            jstring s = (jstring)j.env->GetObjectArrayElement(arr, i);
            if (!s) continue;
            const char* u = j.env->GetStringUTFChars(s, nullptr);
            if (u) { out->emplace_back(u); j.env->ReleaseStringUTFChars(s, u); }
            j.env->DeleteLocalRef(s);
        }
        ok = true;
    }
    if (arr) j.env->DeleteLocalRef(arr);
    j.env->DeleteLocalRef(a); j.env->DeleteLocalRef(b);
    t_depth--;
    return ok;
}

FILE* openVia(const char* path, const char* mode, FILE* (*real)(const char*, const char*)) {
    std::string uri, rel;
    if (!readOnly(mode) || !lookup(path, &uri, &rel) || rel.empty())
        return real(path, mode);
    struct stat st;
    if (__real_stat(path, &st) == 0 && S_ISREG(st.st_mode)) return real(path, mode);
    int fd = vfsOpen(uri, rel, normalize(path).c_str());
    if (fd == -2) return real(path, mode);
    if (fd < 0) {
        VLOG("open %s → absent", rel.c_str());
        errno = ENOENT;
        return nullptr;
    }
    FILE* f = fdopen(fd, mode);
    if (!f) close(fd);
    VLOG("open %s → %s", rel.c_str(), f ? "saf" : "fail");
    return f;
}

template <typename ST>
int statVia(const char* path, ST* st, int (*real)(const char*, ST*)) {
    std::string uri, rel;
    if (!lookup(path, &uri, &rel)) return real(path, st);
    if (!rel.empty() && real(path, st) == 0 && S_ISREG(st->st_mode)) return 0;
    long long kind = 0, size = 0, mtime = 0;
    if (!vfsStat(uri, rel, &kind, &size, &mtime) || kind == 0) {
        errno = ENOENT;
        return -1;
    }
    memset(st, 0, sizeof(*st));
    st->st_mode  = (kind == 2 ? S_IFDIR | 0555 : S_IFREG | 0444);
    st->st_nlink = 1;
    st->st_size  = size < 0 ? 0 : size;
    st->st_mtime = (time_t)(mtime / 1000);
    st->st_atime = st->st_ctime = st->st_mtime;
    st->st_blksize = 4096;
    st->st_blocks  = (st->st_size + 511) / 512;
    return 0;
}

// Directory handles we hand out instead of a libc DIR*.
struct FakeDir {
    std::vector<std::string> names;  // "name" or "name/" for a directory
    size_t idx = 0;
    struct dirent   ent;
    struct dirent64 ent64;
    FakeDir* next = nullptr;
};
pthread_mutex_t g_dirs_lock = PTHREAD_MUTEX_INITIALIZER;
FakeDir* g_dirs = nullptr;

FakeDir* findDir(DIR* d) {
    pthread_mutex_lock(&g_dirs_lock);
    FakeDir* f = g_dirs;
    while (f && (DIR*)f != d) f = f->next;
    pthread_mutex_unlock(&g_dirs_lock);
    return f;
}

template <typename E>
E* nextEntry(FakeDir* f, E* e) {
    if (f->idx >= f->names.size()) return nullptr;
    std::string n = f->names[f->idx++];
    bool dir = !n.empty() && n.back() == '/';
    if (dir) n.pop_back();
    memset(e, 0, sizeof(*e));
    e->d_ino = f->idx;
    e->d_type = dir ? DT_DIR : DT_REG;
    e->d_reclen = sizeof(*e);
    strncpy(e->d_name, n.c_str(), sizeof(e->d_name) - 1);
    return e;
}

}  // namespace

extern "C" {

// Dart (local_roots.dart) registers each available SAF root; uri NULL/"" removes.
REWAMP_EXPORT void rewamp_vfs_set_root(const char* dir, const char* uri) {
    if (!dir || !*dir) return;
    std::string d = normalize(dir);
    pthread_mutex_lock(&g_roots_lock);
    for (size_t i = 0; i < g_roots.size(); i++) {
        if (g_roots[i].dir == d) { g_roots.erase(g_roots.begin() + i); break; }
    }
    if (uri && *uri) g_roots.push_back({d, uri});
    pthread_mutex_unlock(&g_roots_lock);
}

REWAMP_EXPORT int rewamp_vfs_available(void) { return g_open != nullptr; }

FILE* __wrap_fopen(const char* p, const char* m)   { return openVia(p, m, __real_fopen); }
FILE* __wrap_fopen64(const char* p, const char* m) { return openVia(p, m, __real_fopen64); }
int __wrap_stat(const char* p, struct stat* s)       { return statVia(p, s, __real_stat); }
int __wrap_lstat(const char* p, struct stat* s)      { return statVia(p, s, __real_lstat); }
int __wrap_stat64(const char* p, struct stat64* s)   { return statVia(p, s, __real_stat64); }
int __wrap_lstat64(const char* p, struct stat64* s)  { return statVia(p, s, __real_lstat64); }

int __wrap_access(const char* p, int mode) {
    std::string uri, rel;
    if (!lookup(p, &uri, &rel)) return __real_access(p, mode);
    if (mode & W_OK) return __real_access(p, mode);
    struct stat st;
    return __wrap_stat(p, &st);
}

DIR* __wrap_opendir(const char* p) {
    std::string uri, rel;
    if (!lookup(p, &uri, &rel)) return __real_opendir(p);
    auto* f = new FakeDir();
    if (!vfsList(uri, rel, &f->names)) {
        delete f;
        errno = ENOENT;
        return nullptr;
    }
    pthread_mutex_lock(&g_dirs_lock);
    f->next = g_dirs;
    g_dirs = f;
    pthread_mutex_unlock(&g_dirs_lock);
    return (DIR*)f;
}

struct dirent* __wrap_readdir(DIR* d) {
    FakeDir* f = findDir(d);
    return f ? nextEntry(f, &f->ent) : __real_readdir(d);
}

struct dirent64* __wrap_readdir64(DIR* d) {
    FakeDir* f = findDir(d);
    return f ? nextEntry(f, &f->ent64) : __real_readdir64(d);
}

// ⚠️ EVERY function that takes a DIR* must be wrapped: handed one of our fake
// handles, libc's version locks the mutex it expects inside a real DIR and
// blocks forever (UADE's uade_amiga_scandir calls rewinddir between its exact
// and case-insensitive passes — a .dum hung on its .ins bank).
void __wrap_rewinddir(DIR* d) {
    FakeDir* f = findDir(d);
    if (f) f->idx = 0; else __real_rewinddir(d);
}

long __wrap_telldir(DIR* d) {
    FakeDir* f = findDir(d);
    return f ? (long)f->idx : __real_telldir(d);
}

void __wrap_seekdir(DIR* d, long loc) {
    FakeDir* f = findDir(d);
    if (f) f->idx = loc < 0 ? 0 : (size_t)loc; else __real_seekdir(d, loc);
}

int __wrap_dirfd(DIR* d) {
    if (findDir(d)) { errno = ENOTSUP; return -1; }
    return __real_dirfd(d);
}

int __wrap_closedir(DIR* d) {
    pthread_mutex_lock(&g_dirs_lock);
    FakeDir** pp = &g_dirs;
    while (*pp && (DIR*)*pp != d) pp = &(*pp)->next;
    FakeDir* f = *pp;
    if (f) *pp = f->next;
    pthread_mutex_unlock(&g_dirs_lock);
    if (!f) return __real_closedir(d);
    delete f;
    return 0;
}

}  // extern "C"
