// rewamp_dnft_scope.cpp — rewamp: see rewamp_dnft_scope.h.
#include "stdafx.h"
#include "rewamp_dnft_scope.h"
#include "FamiTrackerTypes.h"   // CHANNELS
#include <math.h>
#include <string.h>

extern "C" {
#include "ModizerConstants.h"
#include "ModizerVoicesData.h"
}

namespace dnft_scope {
namespace {

// rewamp_channel_data's default ring length (a power of two), which
// rewamp_channel_data_reset restores: the plugin keeps it.
const int64_t RING = SOUND_BUFFER_SIZE_SAMPLE * 4 * 4;
// Staging: rendering is at most one engine frame (< 2000 samples at the
// slowest engine speed the tracker allows) ahead of what was returned.
const int64_t STAGE = 8192;

struct Voice {
	int     voice = -1;     // rewamp voice slot, -1 = not drawn
	int     raw = 0;        // current chip output
	int     range = 1;      // the chip's output range for this channel
	double  dc = 0.0;       // DC blocker state (running mean of raw)
	bool    dcInit = false;
};

bool    g_on = false;
double  g_samplesPerCycle = 0.0;
double  g_dcAlpha = 0.0;     // per-sample weight of the ~20 Hz DC blocker
int64_t g_frameBase = 0;     // absolute sample index of the frame start
int64_t g_emitted = 0;       // absolute samples copied to the visible ring
int64_t g_vis = 0;           // visible-ring position of sample g_emitted: the
                             // voice pointers never go back (a seek restarts
                             // the song, not the oscilloscope)
int64_t g_written[CHANNELS]; // absolute samples staged so far, per channel
Voice   g_ch[CHANNELS];
signed char g_stage[CHANNELS][STAGE];

signed char scaled(const Voice &v) {
	const int x = (int)((v.raw - v.dc) * 254.0 / v.range);
	return (signed char)(x > 127 ? 127 : x < -127 ? -127 : x);
}

// Stage [c]'s current level up to absolute sample [upTo]. Most chips output a
// unipolar level: a one-pole high-pass (~20 Hz, run per SAMPLE of the held
// level, whatever the chip's update rate) recentres it, and a held level —
// a halted or muted channel — settles back to the middle line.
void fill(int c, int64_t upTo) {
	Voice &v = g_ch[c];
	int64_t at = g_written[c];
	if (upTo - at > STAGE) at = upTo - STAGE;
	for (; at < upTo; ++at) {
		g_stage[c][at & (STAGE - 1)] = scaled(v);
		v.dc += (v.raw - v.dc) * g_dcAlpha;
	}
	g_written[c] = upTo;
}

void latch(int c, int value, int range) {
	Voice &v = g_ch[c];
	v.range = range > 0 ? range : 1;
	v.raw = value;
	if (!v.dcInit) { v.dc = value; v.dcInit = true; }
}

void stamp(int chanId, int64_t at, int value, int range) {
	if (at > g_written[chanId]) fill(chanId, at);
	latch(chanId, value, range);
}

}  // namespace

void configure(int sampleRate, double clockRate, const int *voiceOfChannel, int channelCount) {
	const int rate = sampleRate > 0 ? sampleRate : 44100;
	g_samplesPerCycle = clockRate > 0 ? rate / clockRate : 0.0;
	g_dcAlpha = 1.0 - exp(-2.0 * 3.14159265358979 * 20.0 / rate);
	g_frameBase = 0;
	g_emitted = 0;
	for (int c = 0; c < CHANNELS; ++c) {
		g_ch[c] = Voice();
		g_ch[c].voice = (voiceOfChannel && c < channelCount) ? voiceOfChannel[c] : -1;
		g_written[c] = 0;
	}
	memset(g_stage, 0, sizeof(g_stage));
	// Carry on from where the voices are: 0 right after the plugin's open
	// (rewamp_channel_data_reset), the current position after a seek.
	g_vis = 0;
	for (int c = 0; c < CHANNELS; ++c)
		if (g_ch[c].voice >= 0) {
			g_vis = m_voice_current_ptr[g_ch[c].voice] >> MODIZER_OSCILLO_OFFSET_FIXEDPOINT;
			break;
		}
	g_on = true;
}

void disable() {
	g_on = false;
}

void level(int chanId, uint32_t cycle, int value, int range) {
	if (!g_on || chanId < 0 || chanId >= CHANNELS || g_ch[chanId].voice < 0) return;
	stamp(chanId, g_frameBase + (int64_t)(cycle * g_samplesPerCycle), value, range);
}

void level_sample(int chanId, uint32_t sample, int value, int range) {
	if (!g_on || chanId < 0 || chanId >= CHANNELS || g_ch[chanId].voice < 0) return;
	stamp(chanId, g_frameBase + sample, value, range);
}

void end_frame(uint32_t samples) {
	if (!g_on) return;
	const int64_t end = g_frameBase + samples;
	for (int c = 0; c < CHANNELS; ++c)
		if (g_ch[c].voice >= 0) fill(c, end);
	g_frameBase = end;
}

void emit(int frames) {
	if (!g_on || frames <= 0) return;
	const int64_t from = g_emitted, to = g_emitted + frames;
	const int64_t shift = g_vis - g_emitted;   // stage index -> visible index
	for (int c = 0; c < CHANNELS; ++c) {
		const int v = g_ch[c].voice;
		if (v < 0) continue;
		signed char *buf = m_voice_buff[v];
		if (buf) {
			int64_t at = from;
			if (to - at > RING) at = to - RING;
			for (; at < to; ++at) {
				// A sample not staged yet (rounding at a frame edge) repeats
				// the channel's current value.
				const signed char s = at < g_written[c]
					? g_stage[c][at & (STAGE - 1)]
					: scaled(g_ch[c]);
				buf[(at + shift) & (RING - 1)] = s;
			}
		}
		m_voice_current_ptr[v] = (int64_t)(to + shift) << MODIZER_OSCILLO_OFFSET_FIXEDPOINT;
	}
	g_emitted = to;
	g_vis = to + shift;
}

void resync(int pending) {
	g_emitted = g_frameBase - (pending > 0 ? pending : 0);
	if (g_emitted < 0) g_emitted = 0;
}

}  // namespace dnft_scope
