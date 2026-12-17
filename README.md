<p align="center">
  <img src="app/assets/branding/icon/rewamp_icon_1024.png"
       alt="Rewamp" width="140">
</p>

# Rewamp - Retro Wave Media Player

Rewamp is the successor to Modizer, a demoscene and retrogaming oriented music player that was limited to iOS devices.

It is multiplatform, with a focus on **MacOS/iOS/Android** as primary targets and Linux/Windows as secondary ones.
A **web version** runs the same engine in the browser, compiled to WebAssembly — early alpha at
[rewamp.app/web](https://rewamp.app/web/), no install. 

Development of Rewamp involves AI usage, mostly as an accelerator to develop the UI part and some of the backend features.
Several playback engines customization are reusing the work I've done previously for Modizer.

## Main features

- **1260 file extensions, 51 decoding engines** — Amiga MOD, C64 SID, NSF, FamiTracker, SPC,
  GBS, PSF, VGM, SNDH, ZX Spectrum AY, PC-98, X68000, game streams (Wwise,
  FSB…). Real chip emulation, not renderings: a 6502 runs the NSF driver, a
  68000 runs the Amiga replayers.
- **Subsongs are first-class.** A `.nsf`, `.gbs`, `.sid` or `.sndh` expands
  into its tracks, named with what the file itself carries — NSFe track
  labels, [HVSC](https://www.hvsc.c64.org/)'s STIL, the
  [UADE](https://zakalwe.fi/uade/) song database — rather than numbers.
- **Seven visualizers**: stereo oscilloscope, per-voice oscilloscope, spectrum,
  live notation, a piano keyboard, the tracker's own pattern grid, and
  [Milkdrop](https://www.geisswerks.com/milkdrop/) presets through
  [projectM](https://github.com/projectM-visualizer/projectm).
  All GPU-rendered, and fed with what you are *hearing*.
- **Per-voice control**: mute or solo a single chip channel while it plays, and
  watch each one's waveform and note.
- **Playback speed from 0.2× to 3×.** Most engines change the *tempo* and keep
  the pitch — the speed-up happens in the song's own sequencer or in the
  emulated machine, not in the audio stream; the others resample.
- Gapless playback, with an optional crossfade.
- **System media controls everywhere**: Now Playing on iOS and macOS, the media
  notification on Android, MPRIS on Linux, the media overlay and media keys on
  Windows.
- **CarPlay and Siri** (iPhone, optional at build time): the queue, the library
  and the online catalogue on the car screen, and Siri plays the track you ask
  for. Started as [Heine Kastbjerg](https://github.com/bstrr)'s
  [pull request #4](https://github.com/yoyofr/rewamp-app/pull/4), reworked and
  completed in the main tree.
- Queue with shuffle and repeat, playlists, favourites, listening statistics,
  and a library that survives a reinstall.
- **Optional online catalogue** — browse and stream a large preservation
  archive with artwork, demoscene productions and per-subsong lengths. Local
  playback needs no server at all.
- Plays archives (zip/7z/rar/lha) in place, follows an M3U found inside one,
  and takes files dropped on the window or opened from the file manager.
- **19 languages.**

## Current coverage

| Platform | Minimum | Status |
| --- | --- | --- |
| **iOS** | 15.0 | Primary target — on the App Store |
| **Android** | 8.0 (API 26) | Primary target — on Google Play; Android TV support in progress |
| **macOS** | 13.0 (Ventura) | Primary target — notarized DMG, direct download |
| **Linux** | glibc 2.35 (Ubuntu 22.04, Debian 12) | Released as an AppImage, x86_64 and aarch64 — see [Releases](https://github.com/yoyofr/rewamp-app/releases) |
| **Windows** | 10, x64 | Released as a portable zip — see [Releases](https://github.com/yoyofr/rewamp-app/releases) |
| **Web** | A recent Chrome, Edge, Firefox or Safari | Early alpha at [rewamp.app/web](https://rewamp.app/web/) |

Android builds `arm64-v8a`, `x86_64` and, for **Android TV boxes** — which often
run a 32-bit userland even on a 64-bit chip — `armeabi-v7a` (new, not in a
store release yet). Every ABI carries
its own [FFmpeg](https://ffmpeg.org/): without it a build links and runs but
silently loses the formats whose codec goes through it, so the build refuses
an ABI that has none (see *Known gap* below). The app shows up in the Android
TV launcher; navigation with the remote is still being worked on.

The web version is the same C/C++ engine compiled to WebAssembly
(`packages/rewamp_audio/web`), with every decoder and the visualizers. It needs
WebAssembly threads, AudioWorklet and WebGL 2 — any current browser, desktop or
mobile. It plays from the online catalogue; opening your own files is not
supported there yet.

These floors come from what the engine needs, not from taste: API 26 is where
AAudio arrives on Android, and the Apple versions are what the GLES visualizer
stack and the Flutter toolchain require. The Linux floor is the glibc of the
container the AppImage is built in (see `.github/workflows/appimage.yml`).

The AppImage needs `fusermount3` and `/dev/fuse`, present on any modern
desktop — **not** `libfuse2`, its runtime is statically linked. If mounting
fails anyway: `./Rewamp-*.AppImage --appimage-extract && ./squashfs-root/AppRun`
(`--appimage-extract-run` does not exist in this runtime). Audio goes through
PulseAudio/PipeWire: `libpulse0` must be installed, or everything runs and
nothing plays. On an X11 session the visualizers use a CPU read-back path,
slower than the Wayland one but complete.

The Windows zip needs no installer: unpack it anywhere and run `rewamp.exe`
(the Visual C++ runtime travels with it). It is not code-signed yet, so
SmartScreen warns on the first launch. Every engine is built, and the
visualizers and projectM run on a bundled [ANGLE](https://chromium.googlesource.com/angle/angle)
over OpenGL. Demoscene production videos are not available there yet: the
embedded web view has no Windows implementation.

## Tech architecture

**[Flutter](https://flutter.dev) for the UI, C/C++ for everything that makes
sound**, joined by FFI.
[miniaudio](https://miniaud.io) drives the output device.

- **A decoder is a plugin.** Each engine exposes one vtable —
  `probe / open / read / seek / length / close` — and the registry picks a
  winner per file by scoring extension *and* header, so a format recognised by
  its magic beats one merely claimed by a generic suffix. The core itself
  knows no formats.
- **Decoding never runs in the audio callback.** A dedicated producer thread,
  in the realtime scheduling band, keeps a ring buffer filled; the callback
  only pops and copies. Audio is immune to UI load by construction rather than
  by politeness.
- **Oscilloscope data is timestamped, not sampled.** Chip cores write
  per-voice samples as a side effect of decoding, keyed by absolute frame; the
  visualizers read at the *consumer* position. That is what keeps the picture
  matching the sound under a two-second look-ahead.
- **Visualizers are native GL** (GLES 3.0) shared across platforms:
  [ANGLE](https://chromium.googlesource.com/angle/angle) over
  Metal on macOS/iOS behind a Flutter
  texture, a `SurfaceView` on Android, an EGLImage shared with GTK on Linux
  (a CPU read-back path under X11), and our own ANGLE build on Windows.
- **The engine is built twice from one source set** —
  [CocoaPods](https://cocoapods.org/) podspecs on Apple,
  [CMake](https://cmake.org/) for Android, Linux and Windows. Keeping the two in step is a
  standing constraint of the project.
- Library, playlists and history live in a local
  [SQLite](https://sqlite.org/) database. The online
  catalogue is a set of HTTPS RPCs, and the app is fully usable without it.

## Building from source

Flutter **3.50 or newer** (Dart 3; the Linux and Windows CI build with
3.50.0). Then, per platform: Xcode for macOS/iOS, the Android SDK with NDK
28.2 for Android (the Gradle wrapper fetches Gradle 9.5; AGP 9.3.1 and
Kotlin 2.4.20 — Flutter 3.50 refuses anything below Gradle 9.3.1, AGP 9.1.1
and Kotlin 2.4.10), Visual Studio 2022 or newer with the *Desktop
development with C++* workload for Windows (CMake and Ninja come with it), and
on Linux:

```bash
sudo apt install clang cmake ninja-build pkg-config \
     libgtk-3-dev libegl1-mesa-dev libgles2-mesa-dev \
     libasound2-dev libsecret-1-dev libbz2-dev \
     libavcodec-dev libavformat-dev libavutil-dev libswresample-dev
sudo apt install libpulse0        # runtime, see below
```

Two of these hide their absence. The FFmpeg `-dev` packages: without them the
build **succeeds** and vgmstream silently loses every format whose codec goes
through FFmpeg (Vorbis, Opus, AAC, ATRAC3, WMA, XMA…) — CMake picks the
system FFmpeg up through `pkg-config`, or a prebuilt one through
`REWAMP_FFMPEG_DIR`. And `libpulse0` at **runtime**: no `-dev` package pulls
it in and miniaudio only `dlopen`s it, so without it everything compiles, the
app starts, and nothing plays. On Ubuntu 22.04 the stock `clang` is 14 and is
not enough: install `clang-15` (in the distribution's repositories) and select
it with `update-alternatives`, as the CI does.

### 1. Clone, submodules included

```bash
git clone --recurse-submodules https://github.com/yoyofr/rewamp-app.git
cd rewamp-app
```

**On Windows, switch Git to LF first** — `git config --global core.autocrlf
false`, *before* cloning. With Git for Windows' default (`true`) the patch
files of step 2 are checked out with CRLF line endings and
`sync_vgmstream.sh` fails with a conflict, which looks like a stale patch and
is not.

Three decoders are git submodules pinned to genuine upstream commits
([libopenmpt](https://lib.openmpt.org/libopenmpt/),
[vgmstream](https://vgmstream.org/),
[libvgm](https://github.com/ValleyBell/libvgm)). If you already cloned
without them:
`git submodule update --init --recursive`.

### 2. Apply the rewamp patches — do not skip this

The submodules point at **unmodified** upstream. Rewamp's changes to them live
in `packages/rewamp_audio/patches/` and are applied as working-tree changes:

```bash
cd packages/rewamp_audio
./scripts/sync_libopenmpt.sh
./scripts/sync_vgmstream.sh
./scripts/sync_libvgm.sh
```

(On Windows, run them from Git Bash.) A later `git submodule update` resets
the submodules to upstream and erases the patches: run the three scripts
again after it.

Skipping this compiles fine and misbehaves quietly — no Wwise Vorbis in
vgmstream, XM modules with a broken 16-bit tempo, missing per-voice capture in
libvgm. The other vendored engines are committed already patched; only these
three need the step.

### 3. Bootstrap the platform scaffolding

```bash
./setup.sh          # regenerates the Runner glue, leaves hand-written code alone
```

### 4. Prebuilt libraries

**Apple and Windows.** None of these are committed (they are large binaries).
On Apple each release script checks for them, because the failure otherwise
surfaces as an unrelated link error:

```bash
cd packages/rewamp_audio
./scripts/build_angle_macos.sh      # or build_angle_ios.sh — offscreen GLES for the visualizers
./scripts/build_libopenmpt_macos.sh # or _ios.sh
./scripts/build_vgmstream_macos.sh  # or _ios.sh
```

Rebuild the libopenmpt/vgmstream ones after any patch change: a plain
`flutter build` links the previous `.a` and will not see it.

On Windows, once per checkout, from a PowerShell prompt (both go through the
vcpkg that ships with Visual Studio — nothing to install, network required):

```powershell
powershell -File packages/rewamp_audio/scripts/build_angle_windows.ps1   # GLES for the visualizers
powershell -File packages/rewamp_audio/scripts/build_ffmpeg_windows.ps1  # minimal FFmpeg for vgmstream
```

Without them the CMake configuration stops on purpose; set
`REWAMP_WINDOWS_VIZ=0` or `REWAMP_ALLOW_NO_FFMPEG=1` to build without the
visualizers or without FFmpeg. One more Windows trap: a plugin fetches
CppWinRT through NuGet, and a `%APPDATA%\NuGet\NuGet.Config` that declares
no package source fails with `primarySources` while blaming the package — add
`https://api.nuget.org/v3/index.json` as a source.

Android and Linux build every decoder from source through CMake — nothing to
prebuild except FFmpeg for Android (see *Known gap*).

### 5. Build and run

```bash
cd app
flutter pub get
cd macos && pod install && cd ..   # Apple only, and AFTER pub get
flutter run -d macos               # or: -d ios, -d android, -d linux, -d windows
```

The manual `pod install` is required on Apple: the Podfile reads the ephemeral
xcconfig that `flutter pub get` generates. `flutter clean` wipes it, so run
`flutter pub get` again before the next `pod install`.

### Pointing at a backend

The catalogue, artwork and account features talk to a server. A build made
here defaults to the project's own instance, `https://api.rewamp.app`, which is
what the published binaries are built against. Point a build at your own server
instead:

```bash
flutter run --dart-define=REWAMP_API_URL=https://your-instance
```

That server is run for the published app, not as a public API: treat it as
something that may rate-limit, change shape or require an authenticated client
without notice. A fork meant for other people should host its own.

Local playback of your own files needs no server at all — the catalogue is
entirely optional.

### Turning engines off

Every decoder is on by default and gated by a flag; set one to `0` to leave it
out:

```bash
REWAMP_WITH_OPENMPT=0 flutter build macos
```

The environment variable works the same way for the CMake builds (Android,
Linux, Windows); a `-D` on the CMake command line takes precedence.

### Known gap

The prebuilt **ffmpeg-kit** slices for Android (`arm64-v8a`, `x86_64`) are not
redistributed here, and the Android build **stops** on an ABI without FFmpeg —
without it vgmstream loses the formats whose codec goes through it, and that
loss would otherwise be silent. Three ways out:

- `armeabi-v7a`: `scripts/android/build_ffmpeg_android.sh armeabi-v7a` builds a
  minimal FFmpeg 7.1 with the NDK and puts it where the build looks for it;
- drop your own under
  `packages/rewamp_audio/third_party/ffmpeg-kit/android-{arm64,x86_64,arm}/ffmpeg/`,
  or point CMake at a build with `REWAMP_FFMPEG_DIR` (environment or `-D`);
- or build without, knowingly: `REWAMP_ALLOW_NO_FFMPEG=1`. Everything else is
  unaffected.
 On
Linux the system FFmpeg is found through `pkg-config` instead, and the
AppImage carries its own minimal build (`scripts/appimage/build_ffmpeg_minimal.sh`).
On Windows, `build_ffmpeg_windows.ps1` (step 4) builds it.

## Statistics

Lines of code (`cloc`, comments and blank lines excluded), Rewamp's own code
apart from the engines and libraries it bundles. Recomputed at every snapshot.

<!-- CODE STATS START -->
```
[ LANGUAGES BREAKDOWN — lines of code ]

                    Rewamp      Bundled        Total
C                   13,254    1,904,154    1,917,408
C/C++ Header         2,337    1,448,004    1,450,341
C++                 25,374    1,067,530    1,092,904
Dart               117,243            0      117,243
Assembly                 0       36,627       36,627
Objective-C++          775        3,044        3,819
Swift                1,940            0        1,940
GLSL                   837          989        1,826
Kotlin                 825            0          825
Objective-C             26            0           26
Others              10,888      264,608      275,496

TOTAL              173,499    4,724,956    4,898,455
```
<!-- CODE STATS END -->

## Thanks

- [Heine Kastbjerg (bstrr)](https://github.com/bstrr) — the CarPlay audio and
  Siri integration originates in his
  [pull request #4](https://github.com/yoyofr/rewamp-app/pull/4); it was
  reworked and completed before landing, and remains his idea and his start.

## Star History

<a href="https://www.star-history.com/?repos=yoyofr%2Frewamp-app&type=date&legend=top-left">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=yoyofr/rewamp-app&type=date&theme=dark&legend=top-left" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=yoyofr/rewamp-app&type=date&legend=top-left" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=yoyofr/rewamp-app&type=date&legend=top-left" />
 </picture>
</a>

## Licence

Rewamp is **GPL-3.0-or-later**. The app's own code could be more permissive,
but the binary statically links GPL-3 decoders
([ZXTune](https://zxtune.bitbucket.io/),
[sc68](https://sourceforge.net/projects/sc68/),
[vio2sf](https://github.com/losnoco/Cog)), so the whole is GPL-3.

Every bundled engine and library keeps its own licence and authors — see
[THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md), generated from the same list
the app shows under Settings → About.

Some licences ask for a visible credit; those appear in the app itself:
[SunVox](https://warmplace.ru/soft/sunvox/) (© Alexander Zolotov ·
WarmPlace.ru), the UADE song database (CC BY-NC-SA),
[Milkwave](https://github.com/IkeC/Milkwave)'s transition patterns (BSD-3),
and Jan Mróz's [spectrum shader](https://www.shadertoy.com/view/ttfGzH)
(CC BY 3.0).

[UnRAR](https://www.rarlab.com/license.htm) is included for solid RAR/RSN
archives under its own licence: its source
"may be used in any software to handle RAR archives without limitations free of
charge, but cannot be used to develop RAR (WinRAR) compatible archiver and to
re-create RAR compression algorithm, which is proprietary" — full text in
`packages/rewamp_audio/third_party/unrar/license.txt`.
