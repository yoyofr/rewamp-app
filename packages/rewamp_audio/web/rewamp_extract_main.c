/* Module de dépliage web (rewamp_extract.wasm, voir CMakeLists.txt), appelé par
 * site/extract-worker.js dans un Worker jetable.
 *
 * rewamp_extract_to_js() déplie VERS JS au lieu du disque: chaque entrée arrive
 * dans UN tampon JS alloué à sa taille exacte (js_begin), rempli bloc par bloc
 * (js_block), puis rendu tel quel (transféré, sans copie). Déplier vers MEMFS
 * (rewamp_extract_archive) faisait grandir chaque fichier par réallocations
 * successives (×1,125 au-delà d'1 Mo: une copie ENTIÈRE à chaque pas) puis le
 * recopiait en le lisant — des centaines de Mo de tampons morts par album.
 * Chrome les ramasse; Safari garde le pic de sa zone de tampons (Gigacage)
 * pour toujours: 1,5 Go mesurés après un seul album PSF2 de 295 Mo.
 *
 * Mêmes règles de chemin que le natif (rewamp_extract_safe_relpath). */
#include <archive.h>
#include <archive_entry.h>
#include <emscripten.h>
#include <stdio.h>
#include <string.h>

const char* rewamp_extract_safe_relpath(const char* raw, char* out, size_t n);

// Taille annoncée < 0 = inconnue: JS fait grandir son tampon, puis le recoupe.
EM_JS(void, js_begin, (const char* rel, double size), { Module.onBegin(UTF8ToString(rel), size); });
// Vue prise ICI: avec threads + croissance, emcc protège HEAPU8 contre une mémoire qui a grandi.
EM_JS(void, js_block, (const void* p, double len, double off), { Module.onBlock(HEAPU8.subarray(p, p + len), off); });
EM_JS(void, js_end, (void), { Module.onEnd(); });

static char s_err[512] = "";
EMSCRIPTEN_KEEPALIVE const char* rewamp_extract_js_last_error(void) { return s_err; }

/* Une passe libarchive. `raw_name` non NULL = flux compressé SEUL (`x.mod.gz`,
 * .xz, .bz2): format « brut », dont l'unique entrée prend ce nom. *emitted
 * reçoit le nombre de fichiers rendus à JS — un repli n'est permis que s'il
 * vaut 0, sinon JS recevrait des doublons. */
static int archive_to_js(const char* archive_path, const char* raw_name, int* emitted) {
    *emitted = 0;
    struct archive* a = archive_read_new();
    if (!a) { snprintf(s_err, sizeof(s_err), "archive_read_new failed"); return -1; }
    if (raw_name) archive_read_support_format_raw(a);
    else          archive_read_support_format_all(a);
    archive_read_support_filter_all(a);

    int rc = archive_read_open_filename(a, archive_path, 65536);
    if (rc != ARCHIVE_OK) {
        snprintf(s_err, sizeof(s_err), "open failed (%d): %s", rc, archive_error_string(a) ? archive_error_string(a) : "?");
        archive_read_free(a);
        return rc;
    }
    rc = 0;
    struct archive_entry* entry;
    for (;;) {
        int r = archive_read_next_header(a, &entry);
        if (r == ARCHIVE_EOF) break;
        if (r < ARCHIVE_OK) {
            snprintf(s_err, sizeof(s_err), "read_next_header (%d): %s", r, archive_error_string(a) ? archive_error_string(a) : "?");
            rc = r;
            break;
        }
        char rel[4096];
        const char* relp;
        if (raw_name) {
            // Le brut « reconnaît » tout: sans vrai filtre de compression (le
            // dernier de la liste est toujours "none"), ce n'est pas une archive.
            if (archive_filter_count(a) < 2) { snprintf(s_err, sizeof(s_err), "not a compressed stream"); rc = ARCHIVE_FATAL; break; }
            relp = rewamp_extract_safe_relpath(raw_name, rel, sizeof(rel));
        } else {
            relp = rewamp_extract_safe_relpath(archive_entry_pathname(entry), rel, sizeof(rel));
            // Un dossier, un lien ou une entrée spéciale ne donne pas de fichier.
            if (relp && archive_entry_filetype(entry) != AE_IFREG) relp = NULL;
        }
        if (!relp) { archive_read_data_skip(a); continue; }

        js_begin(relp, archive_entry_size_is_set(entry) ? (double)archive_entry_size(entry) : -1.0);
        const void* buf; size_t size; int64_t off;
        for (;;) {
            r = archive_read_data_block(a, &buf, &size, &off);
            if (r == ARCHIVE_EOF) break;
            if (r < ARCHIVE_OK) break;   // entrée abîmée: on garde ce qui est venu, comme le natif
            js_block(buf, (double)size, (double)off);
        }
        js_end();
        (*emitted)++;
    }
    if (rc == 0 && *emitted == 0) { snprintf(s_err, sizeof(s_err), "no entries extracted"); rc = -2; }
    archive_read_close(a);
    archive_read_free(a);
    return rc;
}

/* ── RAR: par UnRAR ────────────────────────────────────────────────────────
 * Le lecteur RAR de libarchive ne décode pas une archive SOLIDE: il rend la
 * première entrée puis s'arrête — et ici elle serait déjà partie vers JS. Un
 * RAR (reconnu à sa signature, le chemin dans MEMFS n'a pas d'extension) passe
 * donc d'emblée par la bibliothèque UnRAR, qui les lit tous. Elle n'écrit
 * rien: en mode TEST, chaque bloc décompressé arrive au rappel. Interface C de
 * third_party/unrar/dll.hpp, redéclarée à l'identique (en-tête C++). */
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
typedef int (*RwRarCallback)(unsigned int msg, long user, long p1, long p2);
void* RAROpenArchive(struct RwRAROpenArchiveData* d);
int   RARCloseArchive(void* h);
int   RARReadHeader(void* h, struct RwRARHeaderData* hd);
int   RARProcessFile(void* h, int op, char* destPath, char* destName);
void  RARSetCallback(void* h, RwRarCallback cb, long user);
#define RW_RAR_OM_EXTRACT   1
#define RW_RAR_SKIP         0
#define RW_RAR_TEST         1
#define RW_RHDF_DIRECTORY   0x20
#define RW_UCM_PROCESSDATA  1

static double s_rar_off;
static int rar_data(unsigned int msg, long user, long p1, long p2) {
    (void)user;
    if (msg == RW_UCM_PROCESSDATA && p2 > 0) {
        js_block((const void*)p1, (double)p2, s_rar_off);
        s_rar_off += (double)p2;
    }
    return 1;   // continuer (-1 annulerait)
}

static int is_rar(const char* path) {
    unsigned char m[6] = {0};
    FILE* f = fopen(path, "rb");
    if (!f) return 0;
    size_t n = fread(m, 1, sizeof(m), f);
    fclose(f);
    return n == 6 && m[0] == 'R' && m[1] == 'a' && m[2] == 'r' && m[3] == '!' && m[4] == 0x1a && m[5] == 0x07;
}

static int rar_to_js(const char* archive_path) {
    struct RwRAROpenArchiveData od = {0};
    char arc[4096];
    snprintf(arc, sizeof(arc), "%s", archive_path);
    od.ArcName  = arc;
    od.OpenMode = RW_RAR_OM_EXTRACT;
    void* h = RAROpenArchive(&od);
    if (!h || od.OpenResult != 0) {
        if (h) RARCloseArchive(h);
        snprintf(s_err, sizeof(s_err), "unrar open failed (%u)", od.OpenResult);
        return -1;
    }
    RARSetCallback(h, rar_data, 0);
    int emitted = 0, rc = 0;
    struct RwRARHeaderData hd;
    for (;;) {
        hd = (struct RwRARHeaderData){0};
        if (RARReadHeader(h, &hd) != 0) break;   // fin d'archive (ou en-tête illisible)
        char rel[4096];
        const char* relp = (hd.Flags & RW_RHDF_DIRECTORY) ? NULL
            : rewamp_extract_safe_relpath(hd.FileName, rel, sizeof(rel));
        if (!relp) { if (RARProcessFile(h, RW_RAR_SKIP, NULL, NULL) != 0) break; continue; }
        js_begin(relp, (double)hd.UnpSize);
        s_rar_off = 0;
        int r = RARProcessFile(h, RW_RAR_TEST, NULL, NULL);
        js_end();
        emitted++;
        if (r != 0) { snprintf(s_err, sizeof(s_err), "unrar: failed at %s (%d)", relp, r); rc = -1; break; }
    }
    RARCloseArchive(h);
    if (rc == 0 && emitted == 0) { snprintf(s_err, sizeof(s_err), "no entries extracted"); rc = -2; }
    return rc;
}
#endif /* REWAMP_WITH_UNRAR */

/* `name` = le nom d'origine de l'archive (son chemin dans MEMFS n'en dit
 * rien), ou NULL/vide: il nomme le fichier d'un flux compressé seul. */
EMSCRIPTEN_KEEPALIVE int rewamp_extract_to_js_named(const char* archive_path, const char* name) {
    s_err[0] = '\0';
#ifdef REWAMP_WITH_UNRAR
    if (is_rar(archive_path)) return rar_to_js(archive_path);
#endif
    int emitted = 0;
    int rc = archive_to_js(archive_path, NULL, &emitted);
    /* Rien reconnu et rien rendu: peut-être un fichier compressé SEUL, que les
     * formats d'archive ne couvrent pas. Son nom = celui de l'archive sans sa
     * dernière extension. */
    if (rc != 0 && emitted == 0 && name && name[0]) {
        char first[sizeof(s_err)], inner[1024];
        snprintf(first, sizeof(first), "%s", s_err);
        snprintf(inner, sizeof(inner), "%s", name);
        char* dot = strrchr(inner, '.');
        if (dot && dot != inner) {
            *dot = '\0';
            int n = 0;
            if (archive_to_js(archive_path, inner, &n) == 0 && n > 0) { s_err[0] = '\0'; return 0; }
            if (n > 0) return -1;   // partiel déjà parti: ne pas le maquiller en « non reconnu »
        }
        snprintf(s_err, sizeof(s_err), "%s", first);
    }
    return rc;
}

EMSCRIPTEN_KEEPALIVE int rewamp_extract_to_js(const char* archive_path) {
    return rewamp_extract_to_js_named(archive_path, NULL);
}

/* Emscripten exige un main() pour un module compilé avec -pthread. */
int main(void) { return 0; }
