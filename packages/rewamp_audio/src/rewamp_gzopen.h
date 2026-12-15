/* rewamp_gzopen.h — gzopen() that also reaches files of Android linked folders.
 *
 * On Android a file inside a linked (SAF) folder is not on the filesystem: the
 * engine library intercepts fopen()/stat()/opendir()… at link time and serves
 * those paths through the content resolver (src/android/rewamp_vfs_android.cpp).
 * zlib's gzopen() lives in the system libz and calls open() itself, which
 * nothing intercepts — so every library that reads through gzopen() (libgme,
 * libvgm, the V2M loader) failed on such a file while fopen-based ones played
 * it. Here the file is opened with the intercepted fopen() and zlib receives a
 * duplicate of its descriptor. Elsewhere this is plain gzopen().
 *
 * Header-only so vendored C and C++ sources can use it without a link change.
 */
#ifndef REWAMP_GZOPEN_H
#define REWAMP_GZOPEN_H

#include <zlib.h>

#ifdef __ANDROID__
#include <stdio.h>
#include <unistd.h>

static inline gzFile rewamp_gzopen(const char* path, const char* mode) {
    FILE* f = fopen(path, "rb");
    if (!f) return NULL;
    int fd = dup(fileno(f));
    fclose(f);
    if (fd < 0) return NULL;
    gzFile g = gzdopen(fd, mode);
    if (!g) close(fd);
    return g;
}
#else
static inline gzFile rewamp_gzopen(const char* path, const char* mode) {
    return gzopen(path, mode);
}
#endif

#endif /* REWAMP_GZOPEN_H */
