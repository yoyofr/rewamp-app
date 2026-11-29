#!/usr/bin/env bash
# Applies our patches to the three upstream submodules, OFFLINE.
#
# The submodules point at untouched upstream commits; our changes are patch
# files (git diff a/ b/ format) under packages/rewamp_audio/patches/. The
# scripts/sync_*.sh helpers do the same but start with a `git fetch`, which a
# Flathub build (no network) cannot do. A patch that does not apply fails the
# build: no -f, no fuzz forcing.
#
# Usage, from the repository root:  bash scripts/flatpak/apply_submodule_patches.sh
set -euo pipefail

cd "$(dirname "$0")/../../packages/rewamp_audio"

apply() {   # apply <patch dir> <submodule dir>
  local p
  for p in "patches/$1"/*.patch; do
    patch -p1 -d "third_party/$2" < "$p"
  done
}

apply libopenmpt libopenmpt
apply vgmstream  vgmstream
apply libvgm     libvgm/libvgm
