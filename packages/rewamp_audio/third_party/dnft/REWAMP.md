# Dn-FamiTracker in Rewamp

Upstream: https://github.com/Dn-Programming-Core-Management/Dn-FamiTracker
commit `e029d74f5160f728453fef74334ee9c0bf85a18e` (2026-12-08).
Licence: GPL-3.0-or-later — see `LICENSE.md` (and the licences of the bundled
libraries next to their sources: Blip_Buffer LGPL-2.1, Mesen GPL-3.0+,
emu2413 / emu2149 MIT, NSFPlay's permissive notice, nlohmann/json and GSL MIT).

Only the PLAYBACK core is vendored: the transitive include closure of the sound
generator, the channel handlers, instruments and sequences, the module loader,
and the APU with its expansion chips. No user interface, no audio device, no
NSF/ROM export, no MIDI. `resource.h` is upstream's, for the loader's message
ids.

## What is ours

New files:

- `Source/mfc_shim.h` — the subset of MFC / Win32 the core uses, over the
  standard library (CString, CFile, CMap, CArray-like containers, message-map
  macros as no-ops). Force-included into every C++ translation unit. Under
  MSVC it never includes `<windows.h>`, keeps the CRT's real secure functions
  (`sprintf_s`, `strncpy_s`, `_stricmp`…) and undefines `_WINDOWS` (set by
  CMake, it would re-enable upstream's ATL paths in `to_sv.h`). ⚠️ The Visual
  Studio generator force-includes it into the C files too (target-wide
  `ForcedIncludeFiles`): for C it reduces to `rewamp_dnft_rename.h`.
- `Source/afxmt.h` — CCriticalSection / CSingleLock over std::recursive_mutex.
- `Source/stdafx.h` — includes `mfc_shim.h` only.
- `Source/Settings.h` — a plain settings singleton holding the tracker's
  default values (upstream's reads the Windows registry).
- `Source/FamiTracker.h`, `Source/FamiTrackerApp.cpp` — a headless `theApp`:
  settings, the current sound generator, the channel map, logged messages.
- `Source/SoundGen.h`, `Source/SoundGen.cpp` — the sound generator WITHOUT its
  thread, device, view and recorder: the same per-frame steps, driven one
  engine frame at a time by the player (`SetupAudio`, `StartSong`,
  `RenderFrame`, `SetMuteMask`, `SetPlaybackSpeed`). Function bodies are upstream's; every
  departure is marked `rewamp:`.
- `Source/rewamp_dnft_rename.h` — renames the libraries other engines of the
  same binary also vendor (nsfplay's `xgm` namespace, Blip_Buffer, emu2413 /
  emu2149). Included by `mfc_shim.h`, force-included into the C files.
- `Source/rewamp_dnft_scope.{h,cpp}` — per-voice oscilloscope capture from the
  chips' timestamped level changes.

Changes to upstream files, each marked `rewamp:` in place:

- `APU/2A03.cpp`, `VRC6.cpp`, `MMC5.cpp`, `FDS.cpp`, `N163.cpp`, `S5B.cpp`,
  `VRC7.cpp` — report each channel's output to the oscilloscope capture.
- `APU/APU.cpp` — no speed dialog (`RATE_MIN` defined locally).
- `APU/APU.h` — `SetFrameCycles`, for the playback speed.
- `APU/VRC7.cpp` — per-frame buffer sized for the slowest frame rate.
- `APU/FDS.h` — no class qualifier inside the class (MSVC-only syntax).
- `APU/Mixer.h` — `Blip_Buffer.h` with its real case.
- `APU/Mixer.cpp` — no filter recompute while the sample rate is still 0:
  loading a module selects its expansion chip BEFORE `SetupAudio`, and
  Blip_Buffer divides by the rate as an integer — a hardware trap on x86-64
  (the app died on Windows), a silent 0 on ARM.
- `APU/nsfplay/xgm/debugout.h` — no `<windows.h>` under MSVC.
- `ChannelHandler.cpp` — a ternary MSVC finds ambiguous (literal vs CString).
- `APU/digital-sound-antiques/emu2149.{c,h}`, `APU/S5B.cpp` — the global
  `Tick` renamed `PSG_tick`.
- `Blip_Buffer/Blip_Buffer.h` — no `config.h` (another library's would be
  found).
- `FamiTrackerDoc.{h,cpp}`, `ModuleException.h`, `PatternNote.cpp`,
  `TrackerChannel.h`, `InstrumentManager.h` — portability: includes, a
  complete enum declaration, CString through varargs, no save path.
- `SeqInstHandler.cpp` — no sequence cursor reported to the editor.
