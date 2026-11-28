#include <uade/ossupport.h>

/* rewamp: run uadecore in a pthread instead of fork+exec (iOS has no subprocess).
   Harness hardcodes it; the real build sets -DUADE_IN_PROCESS. */
#define UADE_IN_PROCESS 1

/* UNIX support tools

   Copyright 2000-2011 (C) Heikki Orsila <heikki.orsila@iki.fi>
   
   This module is licensed under the GNU LGPL.
*/

#include <uade/uadeipc.h>
#include <uade/unixatomic.h>

#include <assert.h>
#include <ctype.h>
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#ifndef _WIN32
#include <libgen.h>
#endif
#include <limits.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#ifndef _WIN32
#include <sys/socket.h>
#endif
#include <sys/stat.h>
#include <sys/types.h>
#ifndef _WIN32
#include <sys/wait.h>
#endif
#include <unistd.h>

/* rewamp: l'accroche des fichiers chargés (panneau ⓘ). Incluse ICI, au niveau
   du fichier, et plus dans le corps de uade_find_amiga_file: depuis que
   rewamp_loaded_files.h tire rewamp_audio.h (donc <stdint.h>), un #include
   dans une fonction est une ERREUR sous clang avec modules (Xcode,
   -Wmodules-import-nested-redundant) — l'archive iOS échouait là. */
#ifdef UADE_IN_PROCESS
#include "rewamp_loaded_files.h"
#endif

#ifdef _WIN32
/* rewamp: Windows n'a ni <libgen.h> ni socketpair(). Voir uade_dirname et
   uade_arch_spawn ci-dessous; docs/BUILD_WINDOWS.md §6.3. */
#include <io.h>
#ifndef PATH_MAX
#define PATH_MAX 260
#endif

/* dirname() POSIX, en place, pour les DEUX séparateurs: « a/b/c » → « a/b »,
   « c » → « . », « / » → « / », « C:\x » → « C: ». */
static char *rewamp_win_dirname(char *path)
{
	char *end;
	if (path == NULL || path[0] == '\0')
		return ".";
	end = path + strlen(path) - 1;
	while (end > path && (*end == '/' || *end == '\\'))
		end--;
	while (end > path && *end != '/' && *end != '\\')
		end--;
	if (end == path)
		return (*path == '/' || *path == '\\') ? (path[1] = '\0', path) : ".";
	while (end > path && (*end == '/' || *end == '\\'))
		end--;
	end[1] = '\0';
	return path;
}
#define dirname(p) rewamp_win_dirname(p)
#define realpath(p, r) _fullpath((r), (p), PATH_MAX)
#endif

int uade_filesize(size_t *size, const char *pathname)
{
	struct stat st;
	if (stat(pathname, &st))
		return -1;
	if (size)
		*size = st.st_size;
	return 0;
}

static int uade_amiga_scandir(char *real, char *dirname, char *fake, int ml)
{
	DIR *dir;
	struct dirent *direntry;
	if (!(dir = opendir(dirname))) {
		uade_warning("Can't open dir (%s) (amiga scandir)\n", dirname);
		return 0;
	}
	while ((direntry = readdir(dir))) {
		if (!strcmp(fake, direntry->d_name)) {
			if (((int) strlcpy(real, direntry->d_name, ml)) >= ml) {
				uade_warning("uade: %s does not fit real",
					     direntry->d_name);
				closedir(dir);
				return 0;
			}
			break;
		}
	}
	if (direntry) {
		closedir(dir);
		return 1;
	}
	rewinddir(dir);
	while ((direntry = readdir(dir))) {
		if (!strcasecmp(fake, direntry->d_name)) {
			if (((int) strlcpy(real, direntry->d_name, ml)) >= ml) {
				fprintf(stderr, "uade: %s does not fit real", direntry->d_name);
				closedir(dir);
				return 0;
			}
			break;
		}
	}
	closedir(dir);
	return direntry != NULL;
}

char *uade_dirname(char *dst, char *src, size_t maxlen)
{
	char *srctemp = strdup(src);
	if (srctemp == NULL)
		return NULL;
	strlcpy(dst, dirname(srctemp), maxlen);
	free(srctemp);
	return dst;
}


static int uade_find_amiga_file_impl(char *realname, size_t maxlen,
				     const char *aname, const char *playerdir,
				     const char *moduledir);

/* rewamp: tout fichier que le 68k ouvre passe par ici. Un échec est NOTÉ
   (rewamp_missed_files_add): sur Android un dossier lié n'est présent que
   par les fichiers déjà mis en scène, et l'app va chercher le compagnon
   demandé puis recharge. Le nom noté est celui du dossier du MODULE — c'est
   là que vivent les compagnons; ENV: et S: sont la configuration du player,
   pas des fichiers du morceau. */
extern void rewamp_missed_files_add(const char *path);

int uade_find_amiga_file(char *realname, size_t maxlen, const char *aname,
			 const char *playerdir, const char *moduledir)
{
	int r = uade_find_amiga_file_impl(realname, maxlen, aname, playerdir,
					  moduledir);
	if (r != 0 && aname != NULL && moduledir != NULL && moduledir[0] &&
	    strncasecmp(aname, "ENV:", 4) != 0 && strncasecmp(aname, "S:", 2) != 0) {
		const char *base = aname;
		const char *p;
		char miss[PATH_MAX];
		for (p = aname; *p; p++)
			if (*p == '/' || *p == ':')
				base = p + 1;
		if (base[0] && snprintf(miss, sizeof(miss), "%s/%s", moduledir, base)
				< (int)sizeof(miss))
			rewamp_missed_files_add(miss);
	}
	return r;
}

/* Find file in amiga namespace */
static int uade_find_amiga_file_impl(char *realname, size_t maxlen,
				     const char *aname, const char *playerdir,
				     const char *moduledir)
{
	char *separator;
	char *ptr;
	char copy[PATH_MAX];
	char dirname[PATH_MAX];
	char fake[PATH_MAX];
	char real[PATH_MAX];
	int len;
	DIR *dir;
	FILE *file;
	size_t strip_offset;

	if (strlcpy(copy, aname, sizeof(copy)) >= sizeof(copy)) {
		uade_warning("error: amiga tried to open a very long "
			     "filename.\nPlease REPORT THIS!\n");
		return -1;
	}

#ifdef UADE_IN_PROCESS
	/* rewamp: macOS/iOS sandbox + TCC forbid opendir() on a path's ancestor
	   directories (e.g. "/Users/"), which makes the case-insensitive component
	   walk below fail even when the requested file exists at an exact path
	   (multifile formats: TFMX .mdat/.smpl, sampled songs, …). open() of an
	   exact path is still permitted, so resolve the file directly without any
	   opendir(): try the literal name, then the name relative to the module's
	   directory, and use the first one that is a readable regular file. */
	{
		struct stat _rw_st;
		char _rw_cand[PATH_MAX];
		const char *_rw_try[2];
		int _rw_n = 0;
		_rw_try[_rw_n++] = aname;
		if (aname[0] != '/' && moduledir != NULL && moduledir[0]) {
			snprintf(_rw_cand, sizeof(_rw_cand), "%s/%s", moduledir, aname);
			_rw_try[_rw_n++] = _rw_cand;
		}
		for (int _rw_i = 0; _rw_i < _rw_n; _rw_i++) {
			if (stat(_rw_try[_rw_i], &_rw_st) == 0 && S_ISREG(_rw_st.st_mode)) {
				FILE *_rw_f = fopen(_rw_try[_rw_i], "rb");
				if (_rw_f != NULL) {
					fclose(_rw_f);
					strlcpy(realname, _rw_try[_rw_i], maxlen);
					/* rewamp: pour le panneau ⓘ. C'est ICI que passent TOUS les
					   fichiers que le 68k ouvre — le module et ses compagnons
					   (smpl.NOM d'un TFMX, banques d'échantillons) — donc c'est
					   le seul endroit qui les connaisse vraiment. */
					rewamp_loaded_files_add(realname);
					return 0;
				}
			}
		}

		/* rewamp: même nom, autre CASSE, dans le dossier du fichier SEULEMENT.
		   Des players écrivent le préfixe du compagnon en MAJUSCULES quelle
		   que soit la casse du module: SoundPlayer (Scott Johnston) teste
		   « sjs. » sans casse puis écrit « SMP. » en dur, alors que modland
		   livre « smp.NOM ». Sur un système de fichiers insensible à la casse
		   (macOS) le stat exact ci-dessus réussit; sur iOS il échoue, et le
		   parcours générique plus bas, qui part de « / », est refusé par le
		   bac à sable (opendir des ancêtres) — le morceau ne jouait pas.
		   On ne lit ici QUE le dossier qui contient le fichier demandé (le
		   nôtre), jamais ses ancêtres. */
		for (int _rw_i = 0; _rw_i < _rw_n; _rw_i++) {
			const char *slash = strrchr(_rw_try[_rw_i], '/');
			if (slash == NULL || slash == _rw_try[_rw_i] || slash[1] == '\0')
				continue;
			char _rw_dir[PATH_MAX];
			char _rw_real[PATH_MAX];
			char _rw_full[PATH_MAX];
			size_t dlen = (size_t)(slash - _rw_try[_rw_i]);
			if (dlen + 1 >= sizeof(_rw_dir))
				continue;
			memcpy(_rw_dir, _rw_try[_rw_i], dlen);
			_rw_dir[dlen] = '/';
			_rw_dir[dlen + 1] = '\0';
			if (!uade_amiga_scandir(_rw_real, _rw_dir, (char *)(slash + 1),
					       sizeof(_rw_real)))
				continue;
			int wrote = snprintf(_rw_full, sizeof(_rw_full), "%s%s",
					     _rw_dir, _rw_real);
			if (wrote <= 0 || (size_t)wrote >= sizeof(_rw_full) ||
			    stat(_rw_full, &_rw_st) != 0 || !S_ISREG(_rw_st.st_mode))
				continue;
			FILE *_rw_f = fopen(_rw_full, "rb");
			if (_rw_f == NULL)
				continue;
			fclose(_rw_f);
			strlcpy(realname, _rw_full, maxlen);
			rewamp_loaded_files_add(realname);
			return 0;
		}

		/* rewamp: bibliothèque AmigaOS qu'un player charge depuis le disque
		   (OpenLibrary d'un nom nu ou « LIBS:nom »): StoneTracker 1.6 ouvre
		   « stonepacker.library » et refuse de jouer sans. Sur Amiga elle vit
		   dans LIBS:, donc ni à côté du module ni dans le dossier courant, les
		   deux seuls endroits essayés jusqu'ici: on la cherche dans
		   <playerdir>/LIBS/ (casse indifférente, ce dossier SEULEMENT). Pas de
		   rewamp_loaded_files_add: une bibliothèque n'est pas un fichier du
		   morceau, le panneau ⓘ n'a pas à la lister. */
		if (playerdir != NULL && playerdir[0]) {
			const char *lib = aname;
			if (strncasecmp(lib, "LIBS:", 5) == 0)
				lib += 5;
			size_t llen = strlen(lib);
			if (llen > 8 && strchr(lib, '/') == NULL &&
			    strchr(lib, ':') == NULL &&
			    strcasecmp(lib + llen - 8, ".library") == 0) {
				char _rw_dir[PATH_MAX];
				char _rw_real[PATH_MAX];
				char _rw_full[PATH_MAX];
				snprintf(_rw_dir, sizeof(_rw_dir), "%s/LIBS/", playerdir);
				if (uade_amiga_scandir(_rw_real, _rw_dir, (char *)lib,
						       sizeof(_rw_real))) {
					int wrote = snprintf(_rw_full, sizeof(_rw_full),
							     "%s%s", _rw_dir, _rw_real);
					if (wrote > 0 && (size_t)wrote < sizeof(_rw_full) &&
					    stat(_rw_full, &_rw_st) == 0 &&
					    S_ISREG(_rw_st.st_mode)) {
						strlcpy(realname, _rw_full, maxlen);
						return 0;
					}
				}
			}
		}

		/* rewamp: SUFFIX-convention companion. Amiga multifile formats use the
		   PREFIX convention ("mdat.NAME" + "smpl.NAME"), and the eagleplayer
		   derives the companion by swapping the prefix token. When the user
		   opens a SUFFIX-form module instead ("NAME.mdat" + "NAME.smpl", e.g. a
		   local file not from modland), the player requests "smpl.NAME.mdat",
		   which doesn't exist. Remap "TOK.STEM.EXT" -> "STEM.TOK" (the sample
		   sibling of the suffix-form module) and try it next to the module. */
		{
			const char *base = strrchr(aname, '/');
			base = base ? base + 1 : aname;
			const char *dot1 = strchr(base, '.');
			if (dot1 != NULL && dot1 > base) {
				const char *rest = dot1 + 1;          /* "STEM.EXT" */
				const char *dotN = strrchr(rest, '.');
				if (dotN != NULL && dotN > rest) {
					size_t toklen  = (size_t)(dot1 - base);
					size_t stemlen = (size_t)(dotN - rest);
					char _rw_comp[PATH_MAX];
					/* "<moduledir>/STEM.TOK" */
					int wrote = snprintf(_rw_comp, sizeof(_rw_comp),
						"%s/%.*s.%.*s",
						(moduledir && moduledir[0]) ? moduledir : ".",
						(int)stemlen, rest, (int)toklen, base);
					/* Le jeton vient du PLAYER, souvent en majuscules
					   (StoneTracker demande « SPS.NOM.spm », modland livre
					   « NOM.sps »): même règle de casse que plus haut, le
					   dossier du module SEULEMENT. */
					if (wrote > 0 && (size_t)wrote < sizeof(_rw_comp) &&
					    stat(_rw_comp, &_rw_st) != 0) {
						const char *mdir = (moduledir && moduledir[0]) ? moduledir : ".";
						char _rw_dir[PATH_MAX];
						char _rw_real[PATH_MAX];
						snprintf(_rw_dir, sizeof(_rw_dir), "%s/", mdir);
						if (uade_amiga_scandir(_rw_real, _rw_dir,
								       _rw_comp + strlen(mdir) + 1,
								       sizeof(_rw_real)))
							wrote = snprintf(_rw_comp, sizeof(_rw_comp),
									 "%s%s", _rw_dir, _rw_real);
					}
					if (wrote > 0 && (size_t)wrote < sizeof(_rw_comp) &&
					    stat(_rw_comp, &_rw_st) == 0 && S_ISREG(_rw_st.st_mode)) {
						FILE *_rw_f = fopen(_rw_comp, "rb");
						if (_rw_f != NULL) {
							fclose(_rw_f);
							strlcpy(realname, _rw_comp, maxlen);
							rewamp_loaded_files_add(realname);
							return 0;
						}
					}
				}
			}
		}

		/* rewamp: nom de module à PLUSIEURS points — le compagnon se nomme sur
		   le DÉBUT du nom, pas sur tout.

		   Les players dérivent le fichier d'échantillons en échangeant la
		   DERNIÈRE extension. Ça tient tant que le nom n'a qu'un point. Sur
		   modland, l'Infogrames « north & south.national.dum » a pour banque
		   « north & south.ins » — le player demande donc
		   « north & south.national.ins », puis « north & south.nationa.ins »
		   (sa seconde tentative retire un caractère), et échoue: « score died ».

		   Corrigé ICI plutôt que dans le player: `players/Infogrames` est un
		   binaire 68k de l'arbre de données UADE dont nous n'avons pas la
		   source (`amigasrc/` ne contient que le score), le patcher demanderait
		   de le désassembler et serait perdu à la prochaine resynchro amont —
		   alors que cette fonction est le SEUL entonnoir par où passent tous
		   les fichiers que le 68k ouvre. Et le correctif couvre toute la classe
		   du problème, pas seulement Infogrames.

		   On RACCOURCIT le radical point par point, du plus spécifique au plus
		   court, en gardant l'extension demandée. Uniquement en dernier
		   recours (les chemins exacts ont déjà échoué), uniquement vers un
		   nom PLUS COURT, et seulement à côté du module. */
		{
			const char *base = strrchr(aname, '/');
			base = base ? base + 1 : aname;
			const char *ext = strrchr(base, '.');
			if (ext != NULL && ext > base) {
				const char *dir = (moduledir && moduledir[0]) ? moduledir : ".";
				/* Chaque point du radical, du plus À DROITE au plus à gauche:
				   « a.b.c.ins » essaie « a.b.ins » puis « a.ins ». */
				for (const char *cut = ext; cut > base; cut--) {
					if (*cut != '.' || cut == ext)
						continue;
					char _rw_short[PATH_MAX];
					int wrote = snprintf(_rw_short, sizeof(_rw_short),
						"%s/%.*s%s", dir, (int)(cut - base), base, ext);
					if (wrote <= 0 || (size_t)wrote >= sizeof(_rw_short))
						continue;
					if (stat(_rw_short, &_rw_st) != 0 ||
					    !S_ISREG(_rw_st.st_mode))
						continue;
					FILE *_rw_f = fopen(_rw_short, "rb");
					if (_rw_f == NULL)
						continue;
					fclose(_rw_f);
					strlcpy(realname, _rw_short, maxlen);
					rewamp_loaded_files_add(realname);
					return 0;
				}
			}
		}

		/* rewamp: banque PARTAGÉE nommée sur le plus long PRÉFIXE du nom.

		   La règle des points ci-dessus ne coupe qu'aux points. UnExoticA livre
		   Captain Blood en « rh2.blood.dum » + « rh.ins »: une banque pour
		   plusieurs morceaux (rh1, rh2…), nommée sur leur racine commune. Le
		   player Infogrames demande « rh2.blood.ins », puis « rh2.bloo.ins »
		   (il retire UN caractère, ce qui suffit à « bob4a.dum » + « bob4.ins »
		   mais pas ici), la règle des points essaie « rh2.ins »: « score died ».

		   On sert donc, dans le dossier du module SEULEMENT, le fichier de MÊME
		   extension (casse indifférente) dont le radical est un PRÉFIXE du
		   radical demandé — le plus long s'il y en a plusieurs, ce qui garde
		   « rh-bobo.ins » devant un éventuel « rh.ins » dans un dossier
		   d'auteur modland qui mêle plusieurs jeux. Radical d'au moins deux
		   caractères: un « a.ins » ne doit pas répondre pour tout le dossier.
		   Dernier recours, après toutes les autres règles. */
		{
			const char *base = strrchr(aname, '/');
			base = base ? base + 1 : aname;
			const char *ext = strrchr(base, '.');
			const char *mdir = (moduledir && moduledir[0]) ? moduledir : NULL;
			DIR *_rw_d = (ext != NULL && ext > base + 1 && mdir) ? opendir(mdir) : NULL;
			if (_rw_d != NULL) {
				const size_t stemlen = (size_t)(ext - base);
				const size_t extlen  = strlen(ext);
				char _rw_best[PATH_MAX] = "";
				size_t bestlen = 0;
				struct dirent *de;
				while ((de = readdir(_rw_d)) != NULL) {
					const size_t nlen = strlen(de->d_name);
					if (nlen <= extlen + 1)
						continue;
					const size_t slen = nlen - extlen;   /* radical du candidat */
					if (slen < 2 || slen >= stemlen || slen <= bestlen)
						continue;
					if (strcasecmp(de->d_name + slen, ext) != 0 ||
					    strncasecmp(de->d_name, base, slen) != 0)
						continue;
					strlcpy(_rw_best, de->d_name, sizeof(_rw_best));
					bestlen = slen;
				}
				closedir(_rw_d);
				if (bestlen > 0) {
					char _rw_full[PATH_MAX];
					int wrote = snprintf(_rw_full, sizeof(_rw_full), "%s/%s",
							     mdir, _rw_best);
					if (wrote > 0 && (size_t)wrote < sizeof(_rw_full) &&
					    stat(_rw_full, &_rw_st) == 0 && S_ISREG(_rw_st.st_mode)) {
						FILE *_rw_f = fopen(_rw_full, "rb");
						if (_rw_f != NULL) {
							fclose(_rw_f);
							strlcpy(realname, _rw_full, maxlen);
							rewamp_loaded_files_add(realname);
							return 0;
						}
					}
				}
			}
		}
	}
#endif

	ptr = copy;
	if ((separator = strchr(ptr, (int) ':'))) {
		len = (int) (separator - ptr);
		memcpy(dirname, ptr, len);
		dirname[len] = 0;
		if (!strcasecmp(dirname, "ENV")) {
			snprintf(dirname, sizeof(dirname), "%s/ENV/", playerdir);
		} else if (!strcasecmp(dirname, "S")) {
			snprintf(dirname, sizeof(dirname), "%s/S/", playerdir);
		} else if (!strcasecmp(dirname, "Instruments") && moduledir != NULL) {
			// ScottJohnston player loads samples from Instruments: volume
			//
			// REWAMP: the directory name is resolved CASE-INSENSITIVELY.
			// Upstream hardcodes lowercase "instruments/", which only ever
			// worked because the machines it was tested on had a
			// case-insensitive filesystem. modland ships SMUS samples under
			// "Instruments/" (capital I) and that is the name our downloader
			// writes, so on Linux and Android the opendir() below failed and
			// the tune played with no instruments at all.
			//
			// uade_amiga_scandir() is the very helper this file already uses
			// for every other path component, for exactly this reason; the
			// lowercase spelling stays as the fallback so a tree that really
			// has "instruments/" keeps working.
			char _rw_real[PATH_MAX];
			char _rw_base[PATH_MAX];
			snprintf(_rw_base, sizeof(_rw_base), "%s/", moduledir);
			if (uade_amiga_scandir(_rw_real, _rw_base, "Instruments",
					       sizeof(_rw_real))) {
				snprintf(dirname, sizeof(dirname), "%s/%s/",
					 moduledir, _rw_real);
			} else {
				snprintf(dirname, sizeof(dirname),
					 "%s/instruments/", moduledir);
			}
		} else {
			uade_warning("open_amiga_file: unknown amiga volume "
				     "(%s)\n", aname);
			return -1;
		}
		if (!(dir = opendir(dirname))) {
			uade_warning("Can't open dir (%s) (volume parsing)\n",
				     dirname);
			return -1;
		}
		closedir(dir);
		ptr = separator + 1;
	} else {
		if (*ptr == '/') {
			/* absolute path */
			strlcpy(dirname, "/", sizeof(dirname));
			ptr++;
		} else {
			/* relative path */
			strlcpy(dirname, "./", sizeof(dirname));
		}
	}

	while ((separator = strchr(ptr, (int) '/'))) {
		len = (int) (separator - ptr);
		if (!len) {
			ptr++;
			continue;
		}
		memcpy(fake, ptr, len);
		fake[len] = 0;
		if (uade_amiga_scandir(real, dirname, fake, sizeof(real))) {
			/* found matching entry */
			if (strlcat(dirname, real, sizeof(dirname)) >= sizeof(dirname)) {
				uade_warning("Too long dir path (%s + %s)\n",
					     dirname, real);
				return -1;
			}
			if (strlcat(dirname, "/", sizeof(dirname)) >= sizeof(dirname)) {
				uade_warning("Too long dir path (%s + %s)\n",
					     dirname, "/");
				return -1;
			}
		} else {
			/* didn't find entry */
			return -1;
		}
		ptr = separator + 1;
	}

	if (!(dir = opendir(dirname))) {
		uade_warning("Can't open dir (%s) after scanning\n", dirname);
		return -1;
	}
	closedir(dir);

	if (uade_amiga_scandir(real, dirname, ptr, sizeof(real))) {
		/* found matching entry */
		if (strlcat(dirname, real, sizeof(dirname)) >= sizeof(dirname)) {
			uade_warning("Too long dir path (%s + %s)\n",
				     dirname, real);
			return -1;
		}
	} else {
		/* didn't find entry */
		return -1;
	}

	file = fopen(dirname, "rb");
	if (file == NULL) {
		uade_warning("Couldn't open file (%s) induced by (%s)\n",
			     dirname, aname);
		return -1;
	}
	fclose(file);

	/* Strip leading "./" from the real path name when copying */
	strip_offset = (strncmp(dirname, "./", 2) == 0) ? 2 : 0;

	strlcpy(realname, dirname + strip_offset, maxlen);

	return 0;
}

#ifdef UADE_IN_PROCESS
#include <pthread.h>
extern int uadecore_main(int argc, char **argv);
static pthread_t uadecore_thread;
static int       uadecore_thread_active;
static int       uadecore_thread_fd;
#ifdef _WIN32
/* Windows: deux tubes au lieu d'un socketpair — le fil lit sur l'un et écrit
   sur l'autre (uadecore reçoit déjà -i et -o séparément). */
static int       uadecore_thread_out_fd;
#endif

static void *uadecore_thread_entry(void *arg)
{
	char in[16], out[16];
	(void) arg;
	snprintf(in,  sizeof in,  "%d", uadecore_thread_fd);
#ifdef _WIN32
	snprintf(out, sizeof out, "%d", uadecore_thread_out_fd);
#else
	snprintf(out, sizeof out, "%d", uadecore_thread_fd);
#endif
	char *argv[] = {"uadecore", "-i", in, "-o", out, NULL};
	uadecore_main(5, argv);
	return NULL;
}
#endif

void uade_arch_kill_and_wait_uadecore(struct uade_ipc *ipc, pid_t *uadepid)
{
	if (*uadepid == 0)
		return;

	uade_atomic_close(ipc->in_fd);
	uade_atomic_close(ipc->out_fd);

#ifdef UADE_IN_PROCESS
	/* Closing our side gives the uadecore thread EOF → it returns. */
	if (uadecore_thread_active) {
		pthread_join(uadecore_thread, NULL);
		uadecore_thread_active = 0;
		/* L'extrémité du FIL: personne d'autre ne la ferme (uadecore ne
		   ferme jamais son descripteur d'IPC). Sans ça chaque morceau fait
		   fuir un descripteur — et sur le web une paire du canal en mémoire,
		   qui n'en a que UADE_MC_PAIRS (4): le 5e morceau UADE d'une session
		   échouait (EMFILE), la file sautait vers le repli miniaudio. */
		uade_atomic_close(uadecore_thread_fd);
#ifdef _WIN32
		uade_atomic_close(uadecore_thread_out_fd);
#endif
	}
#else
	/*
	 * Wait until one of two happens:
	 * 1. uadepid is successfully handled (waitpid() returns uadepid)
	 * 2. someone else has processed uadepid (waitpid() returns -1)
	 */
	while (waitpid(*uadepid, NULL, 0) == -1 && errno == EINTR);
#endif

	*uadepid = 0;
}

int uade_arch_spawn(struct uade_ipc *ipc, pid_t *uadepid, const char *uadename,
		    const int *keep_fds)
{
#if defined(_WIN32) && defined(UADE_IN_PROCESS)
	/* rewamp: deux tubes anonymes CRT, BLOQUANTS, un par sens:
	     to_core:   nous écrivons [1] → le fil lit   [0]
	     from_core: le fil écrit [1]  → nous lisons  [0]
	   Fermer to_core[1] donne EOF au fil, qui sort de uadecore_main — même
	   contrat que la fermeture du socketpair. Tampon de 1 Mo: un message
	   d'IPC fait au plus 8 + 4096 octets, et les deux côtés alternent requête
	   et réponse; le tampon n'est qu'une marge. _O_BINARY: pas de
	   traduction CR/LF sur des octets d'IPC. */
	int to_core[2], from_core[2];
	(void) uadename; (void) keep_fds;
	if (_pipe(to_core, 1 << 20, _O_BINARY | _O_NOINHERIT)) {
		uade_warning("Can not create pipe: %s\n", strerror(errno));
		return -1;
	}
	if (_pipe(from_core, 1 << 20, _O_BINARY | _O_NOINHERIT)) {
		uade_warning("Can not create pipe: %s\n", strerror(errno));
		_close(to_core[0]);
		_close(to_core[1]);
		return -1;
	}
	uadecore_thread_fd     = to_core[0];
	uadecore_thread_out_fd = from_core[1];
	uadecore_thread_active = 1;
	if (pthread_create(&uadecore_thread, NULL, uadecore_thread_entry, NULL)) {
		uade_warning("Can not create uadecore thread: %s\n", strerror(errno));
		uadecore_thread_active = 0;
		_close(to_core[0]); _close(to_core[1]);
		_close(from_core[0]); _close(from_core[1]);
		return -1;
	}
	*uadepid = 1; /* non-zero: frontend treats uadecore as running */
	uade_set_peer(ipc, 1, from_core[0], to_core[1]);
	return 0;
#else
	int fds[2];
	char input[32], output[32];

#ifdef __EMSCRIPTEN__
	/* rewamp (web): canal en mémoire, voir unixatomic.c. */
	extern int uade_memchan_pair(int fds[2]);
	if (uade_memchan_pair(fds)) {
#else
	if (socketpair(AF_UNIX, SOCK_STREAM, 0, fds)) {
#endif
		uade_warning("Can not create socketpair: %s\n",
			     strerror(errno));
		return -1;
	}

#ifdef UADE_IN_PROCESS
	(void) uadename; (void) keep_fds;
	uadecore_thread_fd = fds[1];
	uadecore_thread_active = 1;
	if (pthread_create(&uadecore_thread, NULL, uadecore_thread_entry, NULL)) {
		uade_warning("Can not create uadecore thread: %s\n", strerror(errno));
		uadecore_thread_active = 0;
		return -1;
	}
	*uadepid = 1; /* non-zero: frontend treats uadecore as running */
	/* fds[1] is shared with the thread — do NOT close it here. */
	uade_set_peer(ipc, 1, fds[0], fds[0]);
	return 0;
#else
	*uadepid = fork();
	if (*uadepid < 0) {
		fprintf(stderr, "Fork failed: %s\n", strerror(errno));
		return -1;
	}

	/* The child (*uadepid == 0) will execute uadecore */
	if (*uadepid == 0) {
		int fd;
		int maxfds;
		sigset_t sigset;

		/* Unblock SIGTERM in the child, we might need it */
		sigemptyset(&sigset);
		sigaddset(&sigset, SIGTERM);
		sigprocmask(SIG_UNBLOCK, &sigset, NULL);

		if ((maxfds = sysconf(_SC_OPEN_MAX)) < 0) {
			maxfds = 1024;
			fprintf(stderr, "Getting max fds failed. Using %d.\n",
				maxfds);
		}

		/*
		 * Close everything else but stdin, stdout, stderr, and
		 * in/out fds
		 */
		for (fd = 3; fd < maxfds; fd++) {
			int close_fd = (fd != fds[1]);
			for (int i = 0; keep_fds != NULL && keep_fds[i] >= 0;
			     i++) {
				if (keep_fds[i] == fd) {
					close_fd = 0;
					break;
				}
			}
			if (close_fd) {
				uade_atomic_close(fd);
			}
		}

		/* give in/out fds as command line parameters to uadecore */
		snprintf(input, sizeof input, "%d", fds[1]);
		snprintf(output, sizeof output, "%d", fds[1]);

		execlp(uadename, uadename, "-i", input, "-o", output, NULL);
		uade_die("uade execlp (%s) failed: %s\n",
			 uadename, strerror(errno));
	}

	/* Close fds that the uadecore uses */
	if (uade_atomic_close(fds[1]) < 0) {
		fprintf(stderr, "Could not close uadecore fds: %s\n",
			strerror(errno));
		kill (*uadepid, SIGKILL);
		return -1;
	}

	uade_set_peer(ipc, 1, fds[0], fds[0]);
	return 0;
#endif
#endif /* _WIN32 && UADE_IN_PROCESS */
}
#include <limits.h>
#include <stdlib.h>

char *canonicalize_file_name(const char *path)
{
	char *s = malloc(PATH_MAX);
	if (s == NULL)
		return NULL;

	if (realpath(path, s) == NULL) {
		free(s);
		return NULL;
	}

	return s;
}

