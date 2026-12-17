// rewamp_dnft_scope.h — rewamp: per-voice oscilloscope capture for
// Dn-FamiTracker's sound chips.
//
// The chips never loop over output samples: they hand Blip_Buffer level
// changes at CPU-cycle timestamps within the frame (the same updates that
// feed the editor's channel meters, m_ChannelLevels[i].update). A channel's
// output is piecewise constant between those changes, and the cycles-per-
// sample ratio is constant, so each change maps to an exact output sample:
// fill the ring forward with the OLD value up to that sample, then latch the
// new one. VRC7 renders its samples at the end of the frame instead, and
// reports them one by one (level_sample).
//
// Rendering runs ahead of what the player has returned (a whole engine frame
// at a time), so captures go to a STAGING ring and are copied into the
// visible ring only as the plugin hands the matching samples out (emit):
// the oscilloscope then lines up with the sound.
//
// Values are each chip's own channel output (unipolar for most of them),
// centred by a slow DC blocker and scaled from the chip's level range to the
// 8-bit ring, so every voice fills the scope the same way.
//
// One player renders at a time (the module probe never renders), so the
// state is global.
#pragma once

#include <stdint.h>

namespace dnft_scope {

/// New song: output rate, chip clock (CPU cycles per second), and which
/// rewamp voice each Dn-FamiTracker channel id draws into (-1 = none).
void configure(int sampleRate, double clockRate, const int *voiceOfChannel, int channelCount);
/// Capture off (no song, or the module probe).
void disable();
/// A channel's output changed at [cycle] CPU cycles into the current frame.
void level(int chanId, uint32_t cycle, int value, int range);
/// VRC7: the channel's output for sample [sample] of the current frame.
void level_sample(int chanId, uint32_t sample, int value, int range);
/// The APU closed a frame of [samples] output samples: fill every voice up
/// to the frame's end and start the next one.
void end_frame(uint32_t samples);
/// The plugin returned [frames] samples: copy them to the visible ring.
void emit(int frames);
/// After a seek: [pending] rendered samples are still to be returned, so the
/// next one emitted is that far behind the rendered end.
void resync(int pending);

}  // namespace dnft_scope
