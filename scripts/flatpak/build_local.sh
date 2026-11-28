#!/usr/bin/env bash
# Construit et installe le flatpak LOCAL depuis le bundle déjà bâti.
#
#   scripts/flatpak/build_bundle_in_sdk.sh   # d'abord, une fois
#   scripts/flatpak/build_local.sh [--run]
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
HERE="$SRC/scripts/flatpak"
APPID=app.rewamp.Rewamp

bold() { printf '\033[1m==> %s\033[0m\n' "$1"; }
die()  { printf '\033[31mERREUR: %s\033[0m\n' "$1" >&2; exit 1; }

[[ -e "$SRC/app/build/linux/bundle/rewamp" ]] \
  || die "bundle absent — lancer d'abord scripts/flatpak/build_bundle_in_sdk.sh"

MARKER="$SRC/app/build/linux/.toolchain"
[[ -f "$MARKER" && "$(cat "$MARKER")" == sdk-* ]] \
  || die "le bundle n'a pas été bâti dans le SDK ($(cat "$MARKER" 2>/dev/null || echo 'aucun marqueur')).
       Un bundle construit sur l'hôte ne charge PAS dans le runtime.
       Voir l'en-tête de build_bundle_in_sdk.sh."

bold "flatpak-builder"
flatpak-builder --force-clean --user --install \
  --state-dir "$HERE/.flatpak-builder" \
  "$HERE/.build" "$HERE/$APPID.local.yml"

bold "Installé: $APPID"
flatpak info "$APPID" | sed -n '1,12p'

if [[ "${1:-}" == "--run" ]]; then
  bold "flatpak run $APPID"
  exec flatpak run "$APPID"
fi
echo
echo "  flatpak run $APPID"
