#!/usr/bin/env bash
# Empaquette le bundle bâti dans le SDK en une archive publiable, et imprime les
# DEUX valeurs que le manifeste Flathub exige d'elle: sha256 et taille en octets.
#
# C'est cette archive qu'on attache à une release GitHub de yoyofr/rewamp-app, et
# c'est elle que `type: extra-data` téléchargera chez l'utilisateur.
#
# ⚠️ Une archive par ARCHITECTURE: Flathub construit x86_64 et aarch64, et un
# manifeste extra-data porte une source par arche (`only-arches`). Il faut donc
# lancer ce script une fois sur chaque, sur une machine de cette arche.
#
# Usage:  scripts/flatpak/make_release_tarball.sh
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
APP="$SRC/app"
OUT="$APP/build/flatpak"

bold() { printf '\033[1m==> %s\033[0m\n' "$1"; }
die()  { printf '\033[31mERREUR: %s\033[0m\n' "$1" >&2; exit 1; }

BUNDLE="$APP/build/linux/bundle"
[[ -x "$BUNDLE/rewamp" ]] || die "bundle absent — scripts/flatpak/build_bundle_in_sdk.sh d'abord"

MARKER="$APP/build/linux/.toolchain"
[[ -f "$MARKER" && "$(cat "$MARKER")" == sdk-* ]] \
  || die "bundle bâti hors du SDK — il ne chargerait pas dans le runtime.
       Voir l'en-tête de build_bundle_in_sdk.sh."

# La version, telle que pubspec la porte: `0.6.1+13` → `0.6.1`. Le numéro de
# build ne voyage PAS dans le nom (Flathub ordonne sur la version AppStream, et
# c'est `<releases>` du metainfo qui fait foi), mais on l'imprime: c'est lui qui
# identifie l'artefact côté stores.
VERSION_FULL="$(sed -n 's/^version: *//p' "$APP/pubspec.yaml" | head -1)"
VERSION="${VERSION_FULL%%+*}"
BUILD="${VERSION_FULL##*+}"
[[ -n "$VERSION" ]] || die "version introuvable dans app/pubspec.yaml"

case "$(uname -m)" in
  x86_64)  ARCH=x86_64 ;;
  aarch64) ARCH=aarch64 ;;
  *) die "architecture non gérée: $(uname -m)" ;;
esac

TAR="$OUT/rewamp-${VERSION}-${ARCH}.tar.xz"
mkdir -p "$OUT"
rm -f "$TAR"

# Racine `rewamp/` dans l'archive: apply_extra la déplie dans /app/extra, et le
# lanceur pointe sur /app/extra/rewamp/rewamp. Le binaire garde son RPATH
# $ORIGIN/lib, donc il doit rester À CÔTÉ de son lib/ — l'archive préserve
# l'arborescence telle quelle, elle ne l'aplatit pas.
bold "Archive de $BUNDLE"
tar --create --xz \
    --owner=0 --group=0 --numeric-owner \
    --directory "$(dirname "$(readlink -f "$BUNDLE")")" \
    --transform 's,^bundle,rewamp,' \
    --file "$TAR" bundle

SHA="$(sha256sum "$TAR" | cut -d' ' -f1)"
SIZE="$(stat -c%s "$TAR")"

bold "$TAR"
cat <<EOF

  version   : $VERSION  (build $BUILD)
  arch      : $ARCH
  taille    : $SIZE octets  ($(du -h "$TAR" | cut -f1))
  sha256    : $SHA

À reporter dans scripts/flatpak/app.rewamp.Rewamp.yml, source de l'arche $ARCH:

      - type: extra-data
        only-arches: [$ARCH]
        filename: rewamp.tar.xz
        url: https://github.com/yoyofr/rewamp-app/releases/download/v$VERSION/$(basename "$TAR")
        sha256: $SHA
        size: $SIZE
EOF
