#!/usr/bin/env bash
# Construit le bundle Linux release À L'INTÉRIEUR du SDK flatpak, pas sur l'hôte.
#
# POURQUOI — la raison n'est pas l'hygiène, c'est que le binaire ne DÉMARRE pas
# autrement. Mesuré le 2026-09-20 :
#
#   hôte Ubuntu 24.04   libavcodec.so.60   glibc 2.39   gtk 3.24.41
#   org.gnome.Sdk//50   libavcodec.so.61   glibc 2.42   gtk 3.24.52
#
# librewamp_audio.so lie FFmpeg (vgmstream passe par ffmpeg_decoder.c). Un
# bundle construit sur l'hôte charge sur l'hôte et NULLE PART ailleurs : dans le
# runtime, `libavcodec.so.60` est introuvable, dlopen échoue, et l'app démarre
# avec `rewamp_audio: init failed` — aucun moteur ne répond (backend="" sur
# TOUS les fichiers), symptôme qu'on attribuerait d'abord à tout autre chose. Même argument pour glibc et GTK, dans l'autre sens.
#
# Le dossier de build de Flutter est FIXE (app/build/linux/<arch>/release). Deux
# chaînes d'outils ne peuvent donc pas y cohabiter : un marqueur dit laquelle a
# écrit le cache CMake, et une chaîne différente le fait effacer. Sans ça on
# retombe sur le piège du cache empoisonné (cache CMake d'une autre chaîne d'outils), en pire :
# les objets seraient MÉLANGÉS.
#
# Usage:  scripts/flatpak/build_bundle_in_sdk.sh [--clean]
set -euo pipefail

RUNTIME_VERSION="${REWAMP_FLATPAK_RUNTIME:-50}"
# La base freedesktop dont dérive le runtime GNOME: c'est ELLE qui numérote
# les extensions de SDK (GNOME 50 ⇒ freedesktop 25.08).
FDO_VERSION="${REWAMP_FLATPAK_FDO:-25.08}"
SDK="org.gnome.Sdk//${RUNTIME_VERSION}"

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
APP="$SRC/app"

bold() { printf '\033[1m==> %s\033[0m\n' "$1"; }
die()  { printf '\033[31mERREUR: %s\033[0m\n' "$1" >&2; exit 1; }

# ── Où est Flutter ────────────────────────────────────────────────────────────
# Le SDK du sandbox n'a pas Flutter ; on monte celui de l'hôte (--filesystem).
FLUTTER_ROOT="${FLUTTER_ROOT:-}"
if [[ -z "$FLUTTER_ROOT" ]]; then
  fb="$(command -v flutter || true)"
  [[ -n "$fb" ]] || die "flutter introuvable dans le PATH; poser FLUTTER_ROOT."
  FLUTTER_ROOT="$(cd "$(dirname "$(readlink -f "$fb")")/.." && pwd)"
fi
[[ -x "$FLUTTER_ROOT/bin/flutter" ]] || die "FLUTTER_ROOT invalide: $FLUTTER_ROOT"

flatpak info "$SDK" >/dev/null 2>&1 \
  || die "SDK absent. flatpak install --user flathub $SDK"

# clang, et PAS gcc. `flutter build linux` pose CC=clang / CXX=clang++ dans
# l'environnement de CMake; le SDK GNOME n'embarque que gcc, et l'échec est
# "Could not find the compiler specified in the environment variable CXX" —
# un message qui n'apprend pas qu'il faut une EXTENSION de SDK. On ne force pas
# gcc à la place: l'arbre vendoré (378 Mo) n'a jamais été compilé qu'avec clang
# sur Linux, et le runner est en -Wall -Werror.
LLVM="${REWAMP_FLATPAK_LLVM:-llvm20}"
flatpak info "org.freedesktop.Sdk.Extension.${LLVM}//${FDO_VERSION}" >/dev/null 2>&1 \
  || die "extension LLVM absente.
       flatpak install --user flathub org.freedesktop.Sdk.Extension.${LLVM}//${FDO_VERSION}"

# ── L'arche, sous les deux noms qui coexistent ────────────────────────────────
case "$(uname -m)" in
  x86_64)  FLUTTER_ARCH=x64;   FLATPAK_ARCH=x86_64 ;;
  aarch64) FLUTTER_ARCH=arm64; FLATPAK_ARCH=aarch64 ;;
  *) die "architecture non gérée: $(uname -m)" ;;
esac
BUNDLE="$APP/build/linux/$FLUTTER_ARCH/release/bundle"

# ── Le marqueur de chaîne d'outils ────────────────────────────────────────────
MARKER="$APP/build/linux/.toolchain"
WANT="sdk-${RUNTIME_VERSION}-${FLATPAK_ARCH}"
HAVE="$( [[ -f "$MARKER" ]] && cat "$MARKER" || echo host-or-unknown )"

if [[ "${1:-}" == "--clean" || ( -d "$APP/build/linux" && "$HAVE" != "$WANT" ) ]]; then
  bold "Chaîne d'outils différente ($HAVE → $WANT) — on efface app/build/linux"
  rm -rf "$APP/build/linux"
fi
mkdir -p "$APP/build/linux"

# ── Le build, dans le sandbox ─────────────────────────────────────────────────
# --share=network: `flutter pub get` et le téléchargement des artefacts moteur.
# --filesystem=home: l'arbre du dépôt, le SDK Flutter et ~/.pub-cache.
# CMAKE_POLICY_VERSION_MINIMUM: le SDK porte CMake 4, qui REFUSE un
#   `cmake_minimum_required` sous 3.5 — et un arbre vendoré en déclare
#   (libzxtune/3rdparty/z80ex dit 2.8). L'erreur ne nomme pas la variable.
# ⚠️ `app/build/flutter_assets` est PARTAGÉ entre debug et release, et
# l'installation du bundle release y copie le dossier ENTIER. Un seul
# `flutter run -d linux` y laisse donc `kernel_blob.bin` — le blob JIT du mode
# debug, 97 Mo — et il voyage jusque dans l'artefact publié, où il est MORT
# (en release le moteur charge `lib/libapp.so`). Mesuré: 79 Mo → 176 Mo de
# bundle après un lancement debug, sans que rien ne le signale.
# On l'enlève de la SOURCE, donc il n'est jamais copié; un prochain build debug
# le régénère.
rm -f "$APP/build/flutter_assets/kernel_blob.bin"

bold "flutter build linux --release dans $SDK"
flatpak run --devel --share=network --filesystem=home \
  --env=FLUTTER_ROOT="$FLUTTER_ROOT" \
  --env=CMAKE_POLICY_VERSION_MINIMUM=3.5 \
  --command=bash "$SDK" -euo pipefail -c "
    export PATH=\"/usr/lib/sdk/$LLVM/bin:$FLUTTER_ROOT/bin:\$PATH\"
    cd '$APP'
    flutter pub get
    flutter build linux --release
  "

[[ -x "$BUNDLE/rewamp" ]] || die "bundle absent après build: $BUNDLE"

# Le contrôle vaut la ceinture: il porte sur ce qui a ATTERRI dans l'artefact,
# pas sur ce qu'on a demandé avant.
if [[ -e "$BUNDLE/data/flutter_assets/kernel_blob.bin" ]]; then
  die "kernel_blob.bin (blob JIT du mode debug) est DANS le bundle release.
       Il est mort en release et pèse ~97 Mo. Source: app/build/flutter_assets,
       partagé avec le mode debug."
fi

echo "$WANT" > "$MARKER"

# Le manifeste flatpak ne sait pas écrire l'arche ; il lit ce lien.
ln -sfn "$FLUTTER_ARCH/release/bundle" "$APP/build/linux/bundle"

# ── Contrôle: aucune dépendance ne doit manquer DANS le runtime ───────────────
# ⚠️ Le contrôle se fait dans le PLATFORM, pas dans le SDK: le SDK porte des
# bibliothèques que le runtime d'EXÉCUTION n'a pas, et une dépendance qui n'existe
# que là passerait au vert ici pour manquer chez l'utilisateur.
bold "Vérification des sonames contre org.gnome.Platform//$RUNTIME_VERSION"
flatpak run --filesystem=home --command=bash \
  "org.gnome.Platform//$RUNTIME_VERSION" -c "
  miss=0
  for so in '$BUNDLE'/rewamp '$BUNDLE'/lib/*.so; do
    while read -r line; do
      case \"\$line\" in *'not found'*)
        echo \"  MANQUE  \$(basename \$so): \$line\"; miss=1 ;;
      esac
    done < <(ldd \"\$so\" 2>/dev/null)
  done
  [[ \$miss -eq 0 ]] && echo '  toutes les dépendances sont résolues dans le runtime'
  exit \$miss
" || die "le bundle réclame des bibliothèques absentes du runtime (voir ci-dessus)"

bold "OK — $BUNDLE ($(du -sh "$BUNDLE" | cut -f1))"
