// Archive extraction via libarchive — handles 7z, zip, tar, lha, gz, bz2, xz, rar.
// Compiled only when REWAMP_WITH_ARCHIVE is defined (enabled alongside libgme).
#ifdef REWAMP_WITH_ARCHIVE

#include "rewamp_audio.h"

#include <archive.h>
#include <archive_entry.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef _WIN32
#  include <direct.h>
#  define MKDIR(p) _mkdir(p)
#else
#  include <sys/stat.h>
#  define MKDIR(p) mkdir(p, 0755)
#endif

static int copy_data(struct archive* ar, struct archive* aw) {
    const void* buf;
    size_t      size;
    int64_t     offset;
    for (;;) {
        int r = archive_read_data_block(ar, &buf, &size, &offset);
        if (r == ARCHIVE_EOF) return ARCHIVE_OK;
        if (r < ARCHIVE_OK)  return r;
        if (archive_write_data_block(aw, buf, size, offset) < ARCHIVE_OK)
            return ARCHIVE_FAILED;
    }
}

// Creates all directories in [path] up to (not including) the final component.
static void ensure_parents(const char* path) {
    char tmp[4096];
    strncpy(tmp, path, sizeof(tmp) - 1);
    tmp[sizeof(tmp) - 1] = '\0';
    // Walk forward creating each intermediate directory.
    for (char* p = tmp + 1; *p; p++) {
        if (*p == '/') {
            *p = '\0';
            MKDIR(tmp);  // ignore error — dir may already exist
            *p = '/';
        }
    }
}

// Chemin relatif SÛR d'une entrée d'archive, écrit dans out: séparateurs en '/',
// slashes de tête retirés; NULL pour une entrée à sauter (composant ".." = sortie
// du dossier, entrée de dossier pur, "." / ".."). Partagé avec le module de
// dépliage web (web/rewamp_extract_main.c), qui écrit vers JS au lieu du disque.
const char* rewamp_extract_safe_relpath(const char* raw, char* out, size_t n) {
    if (!raw || raw[0] == '\0' || n == 0) return NULL;
    strncpy(out, raw, n - 1);
    out[n - 1] = '\0';
    for (char* q = out; *q; q++) if (*q == '\\') *q = '/';

    // Strip any leading slashes (convert absolute → relative).
    const char* relp = out;
    while (*relp == '/') relp++;

    // Reject path traversal — only a literal ".." path *component* is unsafe,
    // not any "type with '..'.psf" filename, so match component boundaries.
    for (const char* c = relp; c; ) {
        if (c[0] == '.' && c[1] == '.' && (c[2] == '/' || c[2] == '\0')) return NULL;
        const char* slash = strchr(c, '/');
        c = slash ? slash + 1 : NULL;
    }

    // Skip pure directory entries (path ends with '/') and . / ..
    const char* base = strrchr(relp, '/');
    base = base ? base + 1 : relp;
    if (base[0] == '\0'
            || (base[0] == '.' && (base[1] == '\0' || (base[1] == '.' && base[2] == '\0'))))
        return NULL;
    return relp;
}

// Last extraction error string — written by rewamp_extract_archive, read by accessor.
static char s_extract_error[512] = "";

const char* rewamp_extract_last_error(void) { return s_extract_error; }

/* ── Ouverture ─────────────────────────────────────────────────────────────
 *
 * Android: un chemin d'un dossier lié (SAF) n'existe pas sur le disque. La
 * couche src/android/rewamp_vfs_android.cpp intercepte fopen() et le sert par
 * un descripteur — mais libarchive ouvre par open(), qui ne l'est pas. On
 * passe donc par fopen() et on donne à libarchive le DESCRIPTEUR
 * (archive_read_open_fd sait se repositionner: zip et 7z lisent leur index en
 * fin de fichier; le lecteur FILE*, lui, ne sait que sauter en avant). */
#ifdef __ANDROID__
#  include <unistd.h>
#endif

static int open_reader(struct archive* a, const char* path, int* fd_out) {
    *fd_out = -1;
#ifdef __ANDROID__
    FILE* f = fopen(path, "rb");
    if (f) {
        int fd = dup(fileno(f));
        fclose(f);
        if (fd >= 0) {
            *fd_out = fd;
            return archive_read_open_fd(a, fd, 65536);
        }
    }
#endif
    return archive_read_open_filename(a, path, 65536);
}

static void close_reader(struct archive* a, int fd) {
    archive_read_close(a);
    archive_read_free(a);
#ifdef __ANDROID__
    if (fd >= 0) close(fd);
#else
    (void)fd;
#endif
}

static int has_ext(const char* path, const char* ext) {
    const char* dot = strrchr(path, '.');
    if (!dot) return 0;
    dot++;
    for (; *dot && *ext; dot++, ext++) {
        char c = *dot;
        if (c >= 'A' && c <= 'Z') c = (char)(c - 'A' + 'a');
        if (c != *ext) return 0;
    }
    return *dot == '\0' && *ext == '\0';
}

/* Le nom du fichier que contient un flux compressé SEUL (`morceau.mod.gz`):
 * celui de l'archive, sans sa dernière extension. Le format « brut » de
 * libarchive nomme son unique entrée "data". */
static void raw_member_name(const char* path, char* out, size_t n) {
    const char* base = strrchr(path, '/');
#ifdef _WIN32
    const char* bs = strrchr(path, '\\');
    if (bs && (!base || bs > base)) base = bs;
#endif
    base = base ? base + 1 : path;
    snprintf(out, n, "%s", base);
    char* dot = strrchr(out, '.');
    if (dot && dot != out) *dot = '\0';
}

/* Ce qu'un parcours fait de chaque entrée. `rel` est le chemin relatif SÛR.
 * Rend 0, ou un code < 0 quand les DONNÉES de l'entrée n'ont pas pu être
 * lues (compté, pas fatal: voir walk_archive). */
typedef int (*entry_fn)(struct archive* a, struct archive_entry* e,
                        const char* rel, void* ud);

/* Parcourt l'archive par libarchive. `raw` = flux compressé seul (gz/xz/bz2
 * sans tar dedans). Rend 0 ou le code d'erreur libarchive; *entries reçoit le
 * nombre d'entrées vues, *data_errors celles dont les données ont échoué. */
static int walk_archive(const char* path, int raw, entry_fn fn, void* ud,
                        int* entries, int* data_errors) {
    *entries = 0;
    *data_errors = 0;
    struct archive* a = archive_read_new();
    if (!a) { snprintf(s_extract_error, sizeof(s_extract_error), "archive_read_new failed"); return -1; }
    if (raw) archive_read_support_format_raw(a);
    else     archive_read_support_format_all(a);
    archive_read_support_filter_all(a);

    int fd = -1;
    int rc = 0;
    int r2 = open_reader(a, path, &fd);
    if (r2 != ARCHIVE_OK) {
        snprintf(s_extract_error, sizeof(s_extract_error), "open failed (%d): %s",
                 r2, archive_error_string(a) ? archive_error_string(a) : "?");
        close_reader(a, fd);
        return r2; // preserve actual error code for caller
    }

    struct archive_entry* entry;
    for (;;) {
        int r = archive_read_next_header(a, &entry);
        if (r == ARCHIVE_EOF)  break;
        if (r < ARCHIVE_OK) {
            snprintf(s_extract_error, sizeof(s_extract_error),
                     "read_next_header (%d): %s", r,
                     archive_error_string(a) ? archive_error_string(a) : "?");
            rc = r;
            break;
        }
        char rel[4096];
        const char* relp;
        if (raw) {
            /* Le brut « reconnaît » n'importe quoi: sans un vrai filtre de
             * compression (le dernier de la liste est toujours "none"), ce
             * n'est pas une archive — on ne recopie pas un fichier
             * quelconque sous un autre nom. */
            if (archive_filter_count(a) < 2) {
                snprintf(s_extract_error, sizeof(s_extract_error),
                         "not a compressed stream");
                rc = ARCHIVE_FATAL;
                break;
            }
            raw_member_name(path, rel, sizeof(rel));
            relp = rel[0] ? rel : NULL;
        } else {
            relp = rewamp_extract_safe_relpath(archive_entry_pathname(entry),
                                               rel, sizeof(rel));
        }
        if (!relp) { archive_read_data_skip(a); continue; }
        (*entries)++;
        if (fn(a, entry, relp, ud) < 0) (*data_errors)++;
    }
    close_reader(a, fd);
    return rc;
}

/* ── UnRAR: les RAR « solides » ────────────────────────────────────────────
 *
 * Le lecteur RAR de libarchive ne décode pas une archive solide (chaque
 * fichier dépend des précédents): l'ouverture réussit, les en-têtes se
 * lisent, les DONNÉES échouent. La bibliothèque UnRAR officielle, déjà
 * embarquée pour les .rsn de libgme, sait. Son interface est du C
 * (third_party/unrar/dll.hpp); on n'en déclare ici que ce qu'on appelle, à
 * l'identique, pour ne pas tirer son en-tête C++ dans ce fichier C. */
#ifdef REWAMP_WITH_UNRAR
#pragma pack(push, 1)
struct RwRARHeaderData {
    char         ArcName[260];
    char         FileName[260];
    unsigned int Flags, PackSize, UnpSize, HostOS, FileCRC, FileTime, UnpVer,
                 Method, FileAttr;
    char*        CmtBuf;
    unsigned int CmtBufSize, CmtSize, CmtState;
};
struct RwRAROpenArchiveData {
    char*        ArcName;
    unsigned int OpenMode, OpenResult;
    char*        CmtBuf;
    unsigned int CmtBufSize, CmtSize, CmtState;
};
#pragma pack(pop)
#ifdef _WIN32
#  define RW_RARAPI __stdcall
#else
#  define RW_RARAPI
#endif
void* RW_RARAPI RAROpenArchive(struct RwRAROpenArchiveData* d);
int   RW_RARAPI RARCloseArchive(void* h);
int   RW_RARAPI RARReadHeader(void* h, struct RwRARHeaderData* hd);
int   RW_RARAPI RARProcessFile(void* h, int op, char* destPath, char* destName);
#define RW_RAR_OM_LIST    0
#define RW_RAR_OM_EXTRACT 1
#define RW_RAR_SKIP       0
#define RW_RAR_EXTRACT    2
#define RW_RHDF_DIRECTORY 0x20

/* dest_dir NULL = lister seulement: `list_fn(rel, size, ud)` par fichier.
 * Rend le nombre de fichiers traités, ou -1. */
static int unrar_walk(const char* path, const char* dest_dir,
                      void (*list_fn)(const char*, long long, void*), void* ud) {
    struct RwRAROpenArchiveData od;
    memset(&od, 0, sizeof(od));
    char arc[4096];
    snprintf(arc, sizeof(arc), "%s", path);
    od.ArcName  = arc;
    od.OpenMode = dest_dir ? RW_RAR_OM_EXTRACT : RW_RAR_OM_LIST;
    void* h = RAROpenArchive(&od);
    if (!h || od.OpenResult != 0) {
        if (h) RARCloseArchive(h);
        snprintf(s_extract_error, sizeof(s_extract_error),
                 "unrar open failed (%u)", od.OpenResult);
        return -1;
    }
    int done = 0;
    struct RwRARHeaderData hd;
    for (;;) {
        memset(&hd, 0, sizeof(hd));
        if (RARReadHeader(h, &hd) != 0) break; /* ERAR_END_ARCHIVE ou erreur */
        char rel[4096];
        const char* relp = (hd.Flags & RW_RHDF_DIRECTORY)
            ? NULL
            : rewamp_extract_safe_relpath(hd.FileName, rel, sizeof(rel));
        if (!relp) {
            if (RARProcessFile(h, RW_RAR_SKIP, NULL, NULL) != 0) break;
            continue;
        }
        if (!dest_dir) {
            if (list_fn) list_fn(relp, (long long)hd.UnpSize, ud);
            if (RARProcessFile(h, RW_RAR_SKIP, NULL, NULL) != 0) break;
            done++;
            continue;
        }
        char dest[4096];
        snprintf(dest, sizeof(dest), "%s/%s", dest_dir, relp);
        ensure_parents(dest);
        if (RARProcessFile(h, RW_RAR_EXTRACT, NULL, dest) != 0) {
            snprintf(s_extract_error, sizeof(s_extract_error),
                     "unrar: extraction failed at %s", relp);
            RARCloseArchive(h);
            return -1;
        }
        done++;
    }
    RARCloseArchive(h);
    return done;
}
#endif /* REWAMP_WITH_UNRAR */

/* ── Extraction ────────────────────────────────────────────────────────── */

struct extract_ctx { struct archive* ext; const char* dest_dir; int extracted; };

static int extract_entry(struct archive* a, struct archive_entry* entry,
                         const char* relp, void* ud) {
    struct extract_ctx* x = (struct extract_ctx*)ud;
    // Build full dest path preserving subdirectory structure.
    char dest[4096];
    snprintf(dest, sizeof(dest), "%s/%s", x->dest_dir, relp);
    ensure_parents(dest);
    archive_entry_set_pathname(entry, dest);

    if (archive_write_header(x->ext, entry) < ARCHIVE_OK) {
        archive_read_data_skip(a);
        return 0;
    }
    int rc = 0;
    // Un flux brut n'annonce pas sa taille: on copie tant qu'il en vient.
    if (!archive_entry_size_is_set(entry) || archive_entry_size(entry) > 0) {
        if (copy_data(a, x->ext) < ARCHIVE_OK) rc = -1;
    }
    archive_write_finish_entry(x->ext);
    x->extracted++;
    return rc;
}

static int extract_with(const char* archive_path, const char* dest_dir, int raw,
                        int* extracted, int* data_errors) {
    struct archive* ext = archive_write_disk_new();
    if (!ext) { snprintf(s_extract_error, sizeof(s_extract_error), "archive_write_disk_new failed"); return -1; }
    archive_write_disk_set_options(ext,
        ARCHIVE_EXTRACT_TIME | ARCHIVE_EXTRACT_PERM | ARCHIVE_EXTRACT_ACL);
    archive_write_disk_set_standard_lookup(ext);
    struct extract_ctx x = { ext, dest_dir, 0 };
    int entries = 0;
    int rc = walk_archive(archive_path, raw, extract_entry, &x, &entries, data_errors);
    archive_write_close(ext);
    archive_write_free(ext);
    *extracted = x.extracted;
    return rc;
}

int rewamp_extract_archive(const char* archive_path, const char* dest_dir) {
    s_extract_error[0] = '\0';
    if (!archive_path || !dest_dir) { snprintf(s_extract_error, sizeof(s_extract_error), "null args"); return -1; }

    int extracted = 0, data_errors = 0;
    int rc = extract_with(archive_path, dest_dir, 0, &extracted, &data_errors);

#ifdef REWAMP_WITH_UNRAR
    /* RAR que libarchive n'a pas su rendre (solide: les données échouent):
     * UnRAR reprend l'archive entière et réécrit par-dessus. */
    if (has_ext(archive_path, "rar") && (rc != 0 || data_errors > 0 || extracted == 0)) {
        int n = unrar_walk(archive_path, dest_dir, NULL, NULL);
        if (n > 0) { s_extract_error[0] = '\0'; return 0; }
    }
#endif

    /* Rien reconnu: un fichier compressé SEUL (`morceau.mod.gz`, .xz, .bz2),
     * que les formats d'archive ne couvrent pas — seul le brut le lit. */
    if (rc != 0 && extracted == 0 &&
        (has_ext(archive_path, "gz") || has_ext(archive_path, "xz") ||
         has_ext(archive_path, "bz2"))) {
        char first[sizeof(s_extract_error)];
        snprintf(first, sizeof(first), "%s", s_extract_error);
        int n = 0, de = 0;
        int r = extract_with(archive_path, dest_dir, 1, &n, &de);
        if (r == 0 && n > 0 && de == 0) { s_extract_error[0] = '\0'; return 0; }
        snprintf(s_extract_error, sizeof(s_extract_error), "%s", first);
    }

    // Opened + iterated OK but nothing came out → report it.
    if (rc == 0 && extracted == 0) {
        snprintf(s_extract_error, sizeof(s_extract_error),
                 "no entries extracted");
        rc = -2;
    }
    return rc;
}

/* ── Listage sans extraction ───────────────────────────────────────────── */

struct list_buf { char* p; size_t len, cap; int failed; };

static void list_add(const char* rel, long long size, void* ud) {
    struct list_buf* b = (struct list_buf*)ud;
    if (b->failed) return;
    size_t need = strlen(rel) + 32;
    if (b->len + need > b->cap) {
        size_t cap = b->cap ? b->cap * 2 : 4096;
        while (cap < b->len + need) cap *= 2;
        char* np = (char*)realloc(b->p, cap);
        if (!np) { b->failed = 1; return; }
        b->p = np; b->cap = cap;
    }
    int n = snprintf(b->p + b->len, b->cap - b->len, "%lld\t", size);
    b->len += (size_t)n;
    /* Une ligne par entrée: un nom ne peut pas en porter le séparateur. */
    for (const char* c = rel; *c; c++)
        b->p[b->len++] = (*c == '\n' || *c == '\t' || *c == '\r') ? ' ' : *c;
    b->p[b->len++] = '\n';
    b->p[b->len] = '\0';
}

static int list_entry(struct archive* a, struct archive_entry* e,
                      const char* rel, void* ud) {
    list_add(rel, archive_entry_size_is_set(e) ? (long long)archive_entry_size(e) : -1, ud);
    archive_read_data_skip(a);
    return 0;
}

char* rewamp_archive_list(const char* archive_path) {
    s_extract_error[0] = '\0';
    if (!archive_path) return NULL;
    struct list_buf b = { NULL, 0, 0, 0 };
    int entries = 0, de = 0;
    int rc = walk_archive(archive_path, 0, list_entry, &b, &entries, &de);
#ifdef REWAMP_WITH_UNRAR
    /* Solide: libarchive rend la première entrée puis s'arrête — la liste
     * serait tronquée. UnRAR la refait en entier. */
    if (rc != 0 && has_ext(archive_path, "rar")) {
        b.len = 0;
        if (b.p) b.p[0] = '\0';
        entries = 0;
        if (unrar_walk(archive_path, NULL, list_add, &b) > 0) rc = 0;
    }
#endif
    if (rc != 0 && entries == 0 &&
        (has_ext(archive_path, "gz") || has_ext(archive_path, "xz") ||
         has_ext(archive_path, "bz2"))) {
        rc = walk_archive(archive_path, 1, list_entry, &b, &entries, &de);
    }
    /* Une liste incomplète ne se rend pas: l'appelant la croirait entière. */
    if (b.failed || rc != 0) { free(b.p); return NULL; }
    if (!b.p) { b.p = (char*)malloc(1); if (b.p) b.p[0] = '\0'; }
    if (b.p) s_extract_error[0] = '\0';
    return b.p;
}

void rewamp_archive_list_free(char* list) { free(list); }

#else /* REWAMP_WITH_ARCHIVE not set */

int rewamp_extract_archive(const char* archive_path, const char* dest_dir) {
    (void)archive_path;
    (void)dest_dir;
    return -1;
}
const char* rewamp_extract_last_error(void) { return "libarchive not compiled in"; }
char* rewamp_archive_list(const char* archive_path) { (void)archive_path; return 0; }
void  rewamp_archive_list_free(char* list) { (void)list; }

#endif /* REWAMP_WITH_ARCHIVE */
