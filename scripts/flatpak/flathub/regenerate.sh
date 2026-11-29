#!/usr/bin/env bash
# Regenerates the OFFLINE Flathub manifest from flatpak-flutter.yml, in the
# layout the Flathub reviewers asked for (2026-11-29):
#   - no generated/ folder: modules/, sources/, patches/ sit next to the
#     manifest (the SDK module's ../patches/ path stays valid);
#   - no comment header, no blank lines.
# Output, all in this folder and ignored by git (they go to the Flathub repo):
#   app.rewamp.Rewamp.yml  modules/  sources/  patches/
#
# Needs flatpak-flutter (FLATPAK_FLUTTER, default ~/flatpak-flutter) with its
# Python requirements, and the tag named in flatpak-flutter.yml pushed to the
# public repository.
set -euo pipefail

cd "$(dirname "$0")"
FF="${FLATPAK_FLUTTER:-$HOME/flatpak-flutter}/flatpak-flutter.py"
[[ -f "$FF" ]] || { echo "error: $FF not found (set FLATPAK_FLUTTER)" >&2; exit 1; }

rm -rf generated modules sources patches app.rewamp.Rewamp.yml

python3 "$FF" --app-module rewamp --app-pubspec app \
  --extra-pubspecs packages/rewamp_audio flatpak-flutter.yml

mv generated/* .
rmdir generated

# generated/<x> -> <x>, then drop comment lines and blank lines.
sed -i -e 's#generated/##g' -e '/^[[:space:]]*#/d' -e '/^[[:space:]]*$/d' app.rewamp.Rewamp.yml
grep -rl 'generated/' modules sources 2>/dev/null | xargs -r sed -i 's#generated/##g'

# Every file in patches/ must be referenced, or it is a stale leftover.
for f in $(find patches -type f); do
  grep -rqF "${f#*/}" app.rewamp.Rewamp.yml modules sources \
    || { echo "error: $f is not referenced" >&2; exit 1; }
done

echo "OK: app.rewamp.Rewamp.yml $(find modules sources patches -type f | tr '\n' ' ')"
