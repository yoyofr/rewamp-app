/* rewamp_loaded_files — the files a decode ACTUALLY opened, with their sizes.
 *
 * Why it exists: many formats do not fit in one file. A `.minipsf` needs its
 * `.psflib`, a `mdat.NAME` its `smpl.NAME`, a `.mdx` its `.pdx`, an `.eup` its
 * `.fmb`/`.pmb` banks, a Quartet `.4v` its `SMP.set`. The ⓘ panel used to guess
 * the companions from the file NAME — same stem, either naming convention —
 * which is wrong in both directions: it misses a companion that does not share
 * the stem (a `.psflib` is usually named after the game, not the tune), and it
 * can pick up a neighbour that merely looks related.
 *
 * Only the plugin knows. So each loader that opens a file registers it here,
 * and the UI reads the list instead of deriving it.
 *
 * Threading: written on the DECODE side (the producer thread, or whatever
 * thread `open()` runs on) and read from Dart. The list only changes while a
 * file is being opened — long before the UI can ask about it — so a mutex
 * would protect nothing a reader could observe; the count is published last so
 * a reader never sees a half-written entry.
 */
#ifndef REWAMP_LOADED_FILES_H
#define REWAMP_LOADED_FILES_H

/* Porte la déclaration EXPORTÉE de rewamp_loaded_files_json() — voir plus bas
 * pourquoi elle n'est pas redéclarée ici. */
#include "rewamp_audio.h"

#ifdef __cplusplus
extern "C" {
#endif

/* Forget everything. Called by rewamp_load_file() before the plugin opens. */
void rewamp_loaded_files_reset(void);

/* Register one file. Ignores NULL/empty, a path already present, and a file
 * it cannot stat — a loader may probe several candidate names before finding
 * the right one, and only the ones that exist should be listed. */
void rewamp_loaded_files_add(const char* path);

/* Register a file a loader ASKED for and could not open — the companion a
 * partial folder lacks. Ignores NULL/empty, duplicates, and a path that does
 * exist. Why: on Android a linked folder is read through a staging cache that
 * holds only the files copied so far (LocalRoots.materialize); the app reads
 * this list after the load, copies what the real folder does have, and loads
 * again. Recorded whether or not the load succeeded: a TFMX without its
 * `smpl.*` opens and plays silence. Read back by rewamp_missed_files_json()
 * (declared in rewamp_audio.h, same rule as below). */
void rewamp_missed_files_add(const char* path);

/* `[{"name":"mdat.monkey island","size":52014}, …]`, or `[]`.
 * The buffer is static and valid until the next reset/add.
 *
 *   const char* rewamp_loaded_files_json(void);
 *
 * ⚠️ Déclarée dans rewamp_audio.h (inclus ci-dessus), avec REWAMP_EXPORT, et
 * NULLE PART ailleurs: une seconde déclaration sans l'export passe chez GCC et
 * clang, mais MSVC refuse de voir `dllexport` arriver APRÈS une déclaration
 * nue (C2375 « liaison différente »), dans chaque TU qui inclut les deux. */

#ifdef __cplusplus
}
#endif

#endif /* REWAMP_LOADED_FILES_H */
