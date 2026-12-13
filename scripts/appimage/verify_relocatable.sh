#!/usr/bin/env bash
# Oracle: l'AppImage charge-t-elle SES bibliothèques, ou celles de la machine
# qui l'a compilée ?
#
# La question n'est pas rhétorique. Le 2026-09-21, un AppImage qui démarrait
# parfaitement ici chargeait `libavcodec.so.61` depuis
# `…/app/build/appimage/ffmpeg/lib` — un chemin qui n'existe sur AUCUNE autre
# machine. Cause: le gabarit Flutter installe les bibliothèques de greffons par
# `install(FILES ...)`, ce qui ne réécrit aucun RUNPATH, et un `DT_RUNPATH` ne
# s'HÉRITE PAS pour les dépendances transitives. Rien ne le signalait.
#
# ⚠️ Un contrôle statique des RUNPATH (fait par build_appimage.sh) ne suffit
# pas à le prouver: il dit ce que le binaire DEMANDE, pas ce que l'éditeur de
# liens dynamique FINIT par charger. Le seul oracle honnête est de faire
# DISPARAÎTRE l'arbre de build et de regarder /proc/<pid>/maps.
#
# Usage:  scripts/appimage/verify_relocatable.sh [chemin/vers/Rewamp-*.AppImage]
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="$SRC/app/build/appimage"

bold() { printf '\033[1m==> %s\033[0m\n' "$1"; }
die()  { printf '\033[31mERREUR: %s\033[0m\n' "$1" >&2; exit 1; }

# Même précaution que build_appimage.sh: pas de tube vers `head` (SIGPIPE).
BUILT="$(ls -t "$WORK"/Rewamp-*.AppImage 2>/dev/null || true)"
APPIMAGE="${1:-$(awk 'NR==1' <<<"$BUILT")}"
[[ -x "$APPIMAGE" ]] || die "AppImage introuvable — scripts/appimage/build_appimage.sh d'abord"

# ⚠️ L'app doit pouvoir s'afficher: c'est en démarrant pour de vrai qu'elle
# charge ses bibliothèques. Sans session graphique, cet oracle ne dit rien.
[[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]] || die "aucune session graphique — cet oracle démarre l'app"

hidden=0
cleanup() {
  [[ $hidden -eq 1 && -d "$WORK/ffmpeg.hidden" ]] && mv "$WORK/ffmpeg.hidden" "$WORK/ffmpeg"
  [[ -n "${PID:-}" ]] && kill "$PID" 2>/dev/null
  # L'arbre extrait pèse autant que l'AppDir: on ne le laisse pas derrière.
  [[ -n "${EXDIR:-}" ]] && rm -rf "$EXDIR"
  return 0
}
trap cleanup EXIT

if [[ -d "$WORK/ffmpeg" ]]; then
  mv "$WORK/ffmpeg" "$WORK/ffmpeg.hidden"; hidden=1
  bold "Arbre de build de FFmpeg caché — il ne peut plus servir de repli"
fi

# ⚠️ Un conteneur n'a PAS de FUSE, donc l'AppImage ne peut pas se MONTER — et
# c'est là que la CI est morte le 2026-09-24, après avoir pourtant produit
# l'artefact. Le repli est celui que ce projet documente déjà pour les
# utilisateurs: `--appimage-extract`, puis AppRun. Il ne dilue PAS l'oracle —
# ce qu'on mesure est la RÉSOLUTION des bibliothèques par $ORIGIN, identique
# depuis un montage ou un dossier extrait, et ce qu'on veut exclure est un
# chemin de la machine de BUILD (caché juste au-dessus).
# REWAMP_RELOC_FORCE_EXTRACT=1 force ce chemin sur une machine qui a FUSE:
# sans ça, il ne serait jamais exercé avant la CI.
RUNNER="$APPIMAGE"
EXPECT="/tmp/.mount_"
if [[ "${REWAMP_RELOC_FORCE_EXTRACT:-0}" == 1 ]] || [[ ! -e /dev/fuse ]] \
   || ! { command -v fusermount3 >/dev/null || command -v fusermount >/dev/null; }; then
  bold "Pas de FUSE (ou extraction forcée) — on extrait, le repli documenté"
  EXDIR="$WORK/reloc-extract"
  rm -rf "$EXDIR"; mkdir -p "$EXDIR"
  # ⚠️ `--appimage-extract` écrit `squashfs-root/` dans le dossier COURANT, et
  # `--appimage-extract-run` n'existe pas dans ce runtime (il répond
  # « not yet implemented »).
  ( cd "$EXDIR" && "$APPIMAGE" --appimage-extract >/dev/null )
  RUNNER="$EXDIR/squashfs-root/AppRun"
  EXPECT="$EXDIR/squashfs-root/"
  [[ -x "$RUNNER" ]] || die "extraction ratée: pas d'AppRun dans $EXDIR"
fi

# Les exceptions C++ se rattrapent-elles? Sous Flutter 3.50 l'embarqué exporte
# un unwinder LLVM qui, résolu avant libgcc_s, transformait TOUT throw en
# « terminate » (voir app/linux/runner/CMakeLists.txt). Le binaire lance et
# rattrape une exception puis sort: « eh ok » ou rien.
bold "Exceptions C++"
EH="$(REWAMP_SELFTEST_EH=1 "$RUNNER" 2>&1 || true)"
grep -q '^eh ok' <<<"$EH" || { echo "$EH" | tail -5; die "une exception C++ rattrapée tue le processus — l'unwinder résolu n'est pas celui de libstdc++"; }
echo "    $EH ✓"

"$RUNNER" >/tmp/rewamp-reloc.log 2>&1 &
PID=""
for _ in $(seq 1 40); do
  for d in /proc/[0-9]*; do
    case "$(readlink "$d/exe" 2>/dev/null)" in */usr/rewamp/rewamp*) PID="${d#/proc/}";; esac
  done
  [[ -n "$PID" ]] && break
  sleep 1
done
# ⚠️ Chercher le processus par `pgrep -f` se trompe: la ligne de commande de ce
# script CONTIENT le motif, donc pgrep se trouve lui-même. On passe par
# /proc/<pid>/exe, qui ne ment pas.
[[ -n "$PID" ]] || { tail -20 /tmp/rewamp-reloc.log; die "l'app n'a pas démarré"; }

sleep 4
# Mort pendant l'attente: dire POURQUOI plutôt qu'un « cat: /proc/…/maps: No
# such file » (CI du 2026-11-17: « Aborted (core dumped) » sans un mot de plus).
MAPS="$(cat /proc/$PID/maps 2>/dev/null)" || {
  echo "--- /tmp/rewamp-reloc.log ---"; tail -60 /tmp/rewamp-reloc.log
  die "l'app est morte dans les 4 s qui ont suivi son démarrage"
}

bold "D'où viennent les bibliothèques embarquées"
bad=0
for lib in libavcodec libavformat libavutil libswresample libsecret libgcrypt libbz2; do
  path="$(grep -oE "/[^ ]*${lib}[^ ]*" <<<"$MAPS" | sort -u | head -1 || true)"
  if [[ -z "$path" ]]; then
    printf '    %-14s %s\n' "$lib" "(pas chargée)"
  elif [[ "$path" == "$EXPECT"* ]]; then
    printf '    %-14s ✓ depuis l'"'"'AppImage\n' "$lib"
  else
    printf '    %-14s ✗ %s\n' "$lib" "$path"; bad=1
  fi
done
[[ $bad -eq 0 ]] || die "une bibliothèque vient d'AILLEURS que de l'AppImage —
       sur la machine d'un utilisateur, ce chemin n'existera pas."

bold "OK — l'AppImage ne dépend d'aucun chemin de cette machine"
