// Dn-FamiTracker plugin — FamiTracker modules (.ftm), 0CC-FamiTracker (.0cc)
// and Dn-FamiTracker (.dnm), played by the tracker's OWN engine: its sound
// generator (instrument sequences, effects, the 2A03 and the six expansion
// chips through the same emulation cores) rendered headless, one engine frame
// at a time (third_party/dnft). Furnace imports these formats too, but
// approximately; this is what the composer heard.
// Compiled only when REWAMP_WITH_DNFT is defined.
#ifdef REWAMP_WITH_DNFT

#include "stdafx.h"            // third_party/dnft/Source: the MFC stand-ins
#include "FamiTracker.h"
#include "FamiTrackerDoc.h"
#include "SoundGen.h"
#include "TrackerChannel.h"
#include "APU/APU.h"
#include "APU/Types.h"
#include "rewamp_dnft_scope.h"

#include "rewamp_plugin.h"
#include "rewamp_channel_data.h"
#include "rewamp_psf_fade.h"     // linear end ramp (also fades the scopes)
extern "C" {
#include "ModizerVoicesData.h"   // m_voice_buff / generic_mute_mask / vgm_last_*
#include "ModizerConstants.h"
}

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <mutex>
#include <vector>

namespace {

const int DNFT_RATE = 44100;   // the tracker renders mono at the device rate

const char* const kDnftExts[] = { "ftm", "0cc", "dnm", NULL };

// The document's constructor is protected (MFC's dynamic creation).
class DnftDoc : public CFamiTrackerDoc {
public:
	DnftDoc() {}
};

// ⚠️ ONE lock for everything this engine does. Loading a module goes through
// the process-wide `theApp` (the document registers its channels with "the"
// sound generator, the one theApp points at), and the module probe runs on the
// Dart thread while the producer renders: two loads at once would cross their
// documents and generators. The rendering itself shares the chips' static
// tables. The lock is never held long: a load takes a few milliseconds, a
// render a few hundred microseconds.
std::mutex g_dnft_mtx;

struct Loaded {
	CSoundGen *gen = nullptr;
	DnftDoc   *doc = nullptr;
};

// Load [path] into a fresh generator + document. Caller holds g_dnft_mtx.
bool dnft_load(const char *path, Loaded &out) {
	CSoundGen *gen = new CSoundGen();
	// Before the document: its constructor registers with theApp's generator.
	theApp.m_pSoundGenerator = gen;
	DnftDoc *doc = new DnftDoc();
	doc->OnNewDocument();
	bool ok = false;
	try {
		ok = doc->OnOpenDocument(path) != FALSE;
	} catch (...) {
		ok = false;
	}
	if (!ok || !doc->IsFileLoaded() || doc->GetTrackCount() == 0) {
		gen->RemoveDocument();
		delete doc;
		delete gen;
		theApp.m_pSoundGenerator = nullptr;
		return false;
	}
	theApp.m_pSoundGenerator = nullptr;
	out.gen = gen;
	out.doc = doc;
	return true;
}

// Caller holds g_dnft_mtx. The document's teardown reaches theApp's generator.
void dnft_unload(Loaded &l) {
	if (!l.gen) return;
	theApp.m_pSoundGenerator = l.gen;
	l.gen->RemoveDocument();
	delete l.doc;
	delete l.gen;
	theApp.m_pSoundGenerator = nullptr;
	l.gen = nullptr;
	l.doc = nullptr;
}

// One pass of [track], in seconds, and whether the song loops at all (a song
// that ends on Cxx does not: one more loop adds nothing).
double dnft_pass_seconds(const CFamiTrackerDoc *doc, int track, bool *loops) {
	const double one = doc->GetStandardLength(track, 0);
	const double two = doc->GetStandardLength(track, 1);
	if (loops) *loops = two > one + 0.001;
	return one;
}

// What a song plays with the current settings: one pass then, when it loops,
// the fade into the second (gme's convention).
double dnft_fade_seconds() {
	const double s = rewamp_get_engine_param("dnft", "fade_secs", 4.0);
	return s > 0.0 ? s : 0.0;
}

int parse_subsong(const char *path, char *clean, size_t cleanSize) {
	int subsong = 0;
	strncpy(clean, path, cleanSize - 1);
	clean[cleanSize - 1] = '\0';
	char *q = strrchr(clean, '?');
	if (q && strncmp(q, "?subsong=", 9) == 0) { subsong = atoi(q + 9); *q = '\0'; }
	return subsong;
}

const char *chip_name(int chip) {
	switch (chip) {
	case SNDCHIP_VRC6: return "VRC6";
	case SNDCHIP_VRC7: return "VRC7";
	case SNDCHIP_FDS:  return "FDS";
	case SNDCHIP_MMC5: return "MMC5";
	case SNDCHIP_N163: return "N163";
	case SNDCHIP_S5B:  return "5B";
	default:           return "2A03";
	}
}

int chip_first_channel(int chip) {
	switch (chip) {
	case SNDCHIP_VRC6: return CHANID_VRC6_PULSE1;
	case SNDCHIP_VRC7: return CHANID_VRC7_CH1;
	case SNDCHIP_FDS:  return CHANID_FDS;
	case SNDCHIP_MMC5: return CHANID_MMC5_SQUARE1;
	case SNDCHIP_N163: return CHANID_N163_CH1;
	case SNDCHIP_S5B:  return CHANID_S5B_CH1;
	default:           return CHANID_SQUARE1;
	}
}

// ⚠️ Not `struct RewampDecoder`: it holds std::vector, and a non-trivial
// destructor under that shared name would be merged with another plugin's.
struct DnftDecoder {
	Loaded   l;
	int      track = 0;
	int      voices = 0;            // document channels
	int      chanId[64];            // document channel -> Dn-FT channel id
	int      chip[64];              // document channel -> SNDCHIP_*
	int      voiceOfChan[CHANNELS]; // Dn-FT channel id -> rewamp voice
	double   clock = 0.0;           // CPU cycles per second (NTSC / PAL)
	std::vector<int16_t> pcm;       // rendered, not returned yet
	size_t   pcmPos = 0;
	uint64_t pos = 0;               // samples returned since the start
	bool     halted = false;        // the song stopped (Cxx)
	uint64_t passFrames = 0;        // one pass
	uint64_t totalFrames = 0;       // end with no loop forced (0 = none)
	uint64_t fadeFrames = 0;
	int64_t  lastMute = -1;
	double   speed = 1.0;           // native playback speed (engine frame rate)
	// Pattern view, cached at open (constant per track).
	int      patOrders = 0;
	int      patRows = 0;
	std::vector<int> patEffRows;
};

DnftDecoder *D(RewampDecoder *d) { return reinterpret_cast<DnftDecoder *>(d); }

void dnft_start(DnftDecoder *d) {
	d->l.gen->StartSong(d->track);
	dnft_scope::configure(DNFT_RATE, d->clock, d->voiceOfChan, CHANNELS);
	d->pcm.clear();
	d->pcmPos = 0;
	d->halted = false;
	d->lastMute = -1;
}

// Render one engine frame into d->pcm. Returns false once the song halted.
// A frame may yield no sample at all: right after a speed change the APU's
// frame and the engine's are out of step for one frame.
bool dnft_render_frame(DnftDecoder *d) {
	if (d->halted) return false;
	if (d->lastMute != generic_mute_mask) {
		d->lastMute = generic_mute_mask;
		d->l.gen->SetMuteMask((uint64_t)generic_mute_mask);
	}
	if (d->pcmPos > 0) {
		d->pcm.erase(d->pcm.begin(), d->pcm.begin() + (long)d->pcmPos);
		d->pcmPos = 0;
	}
	if (!d->l.gen->RenderFrame(d->pcm)) d->halted = true;
	return !d->halted;
}

void dnft_capture_notes(DnftDecoder *d) {
	CSoundGen *gen = d->l.gen;
	for (int i = 0; i < d->voices && i < SOUND_MAXVOICES_BUFFER_FX; ++i) {
		const int id = d->chanId[i];
		const int chip = d->chip[i];
		const int vol = gen->GetChannelVolume(id);
		const double hz = gen->GetChannelFrequency(chip, id - chip_first_channel(chip));
		if (vol > 0 && hz > 0.0) {
			vgm_last_note[i] = (unsigned int)hz;
			vgm_last_vol[i]  = (unsigned int)vol;
			vgm_last_instr[i] = 0;
		} else {
			vgm_last_note[i] = 0;
			vgm_last_vol[i]  = 0;
		}
	}
}

int dnft_probe(const char *ext, const uint8_t *hdr, size_t hdrSize) {
	// Above Furnace (95), which imports the same files: the tracker's own
	// engine is the reference. Furnace stays one "Play with…" away.
	if (hdr) {
		if (hdrSize >= 21 && memcmp(hdr, "Dn-FamiTracker Module", 21) == 0) return 96;
		if (hdrSize >= 18 && memcmp(hdr, "FamiTracker Module", 18) == 0) return 96;
	}
	return (ext && rewamp_ext_in_list(ext, kDnftExts)) ? 71 : 0;
}

RewampDecoder *dnft_open(const char *path, RewampAudioFormat *outFormat) {
	if (!path) return NULL;
	char clean[4096];
	const int subsong = parse_subsong(path, clean, sizeof(clean));

	DnftDecoder *d = new DnftDecoder();
	std::lock_guard<std::mutex> lk(g_dnft_mtx);
	if (!dnft_load(clean, d->l)) { delete d; return NULL; }
	CFamiTrackerDoc *doc = d->l.doc;
	CSoundGen *gen = d->l.gen;

	d->track = (subsong >= 0 && subsong < (int)doc->GetTrackCount()) ? subsong : 0;
	if (!gen->SetupAudio(DNFT_RATE)) { dnft_unload(d->l); delete d; return NULL; }
	d->clock = doc->GetMachine() == PAL ? CAPU::BASE_FREQ_PAL : CAPU::BASE_FREQ_NTSC;

	// Voices: the document's channels, in its order (what the editor shows).
	d->voices = doc->GetChannelCount();
	if (d->voices > 64) d->voices = 64;
	if (d->voices > SOUND_MAXVOICES_BUFFER_FX) d->voices = SOUND_MAXVOICES_BUFFER_FX;
	for (int c = 0; c < CHANNELS; ++c) d->voiceOfChan[c] = -1;
	rewamp_channel_data_reset(d->voices);
	rewamp_voices_meta_reset();
	int groupStart = 0;
	for (int i = 0; i < d->voices; ++i) {
		CTrackerChannel *ch = doc->GetChannel(i);
		d->chanId[i] = ch ? (int)ch->GetID() : -1;
		d->chip[i]   = ch ? (int)ch->GetChip() : 0;
		if (d->chanId[i] >= 0 && d->chanId[i] < CHANNELS) d->voiceOfChan[d->chanId[i]] = i;
		if (ch && ch->GetShortName()) rewamp_voice_set_name(i, ch->GetShortName());
		// One group per chip, consecutive in the document.
		if (i > 0 && d->chip[i] != d->chip[i - 1]) {
			rewamp_voices_add_chip(chip_name(d->chip[i - 1]), groupStart, i - groupStart);
			groupStart = i;
		}
	}
	if (d->voices > 0)
		rewamp_voices_add_chip(chip_name(d->chip[d->voices - 1]), groupStart, d->voices - groupStart);

	// Length: one pass, then (no loop forced, the song loops) a fade into the
	// next. A forced loop keeps playing: Dart counts the passes.
	bool loops = false;
	const double pass = dnft_pass_seconds(doc, d->track, &loops);
	d->passFrames = pass > 0.0 ? (uint64_t)(pass * DNFT_RATE) : 0;
	if (d->passFrames > 0) {
		const uint64_t fade = loops ? (uint64_t)(dnft_fade_seconds() * DNFT_RATE) : 0;
		d->totalFrames = d->passFrames + fade;
		d->fadeFrames = fade;
	}

	// Pattern view: an order is a "frame" (one pattern per channel); a jump
	// (Bxx), skip (Dxx) or halt (Cxx) cuts it short.
	d->patOrders = (int)doc->GetFrameCount(d->track);
	d->patRows = (int)doc->GetPatternLength(d->track);
	d->patEffRows.assign(d->patOrders > 0 ? d->patOrders : 0, d->patRows);
	for (int f = 0; f < d->patOrders; ++f) {
		int eff = d->patRows;
		for (int r = 0; r < d->patRows && eff == d->patRows; ++r)
			for (int c = 0; c < d->voices && eff == d->patRows; ++c) {
				stChanNote n;
				doc->GetNoteData(d->track, f, c, r, &n);
				const int cols = (int)doc->GetEffColumns(d->track, c) + 1;
				for (int e = 0; e < cols && e < MAX_EFFECT_COLUMNS; ++e) {
					const int fx = n.EffNumber[e];
					if (fx == EF_JUMP || fx == EF_SKIP || fx == EF_HALT) { eff = r + 1; break; }
				}
			}
		d->patEffRows[f] = eff;
	}

	// Info panel.
	const char *v;
	v = doc->GetSongName();      if (v && v[0]) rewamp_track_message_append("Title: %s\n", v);
	v = doc->GetSongArtist();    if (v && v[0]) rewamp_track_message_append("Author: %s\n", v);
	v = doc->GetSongCopyright(); if (v && v[0]) rewamp_track_message_append("Copyright: %s\n", v);
	{
		std::string chips = "2A03";
		const int ex = doc->GetExpansionChip();
		static const int kChips[] = { SNDCHIP_VRC6, SNDCHIP_VRC7, SNDCHIP_FDS,
		                              SNDCHIP_MMC5, SNDCHIP_N163, SNDCHIP_S5B };
		for (int c : kChips)
			if (ex & c) { chips += " + "; chips += chip_name(c); }
		rewamp_track_message_append("System: %s (%s)\n", chips.c_str(),
		                            doc->GetMachine() == PAL ? "PAL" : "NTSC");
	}
	if (doc->GetTrackCount() > 1) {
		rewamp_track_message_append("Subsongs: %u\n", doc->GetTrackCount());
		const CString t = doc->GetTrackTitle(d->track);
		if (!t.IsEmpty()) rewamp_track_message_append("Subsong: %s\n", (LPCTSTR)t);
	}
	rewamp_track_message_append("Channels: %d\n", d->voices);
	{
		const CString c = doc->GetComment();
		if (!c.IsEmpty()) rewamp_track_message_append("\n%s\n", (LPCTSTR)c);
	}

	dnft_start(d);

	outFormat->channels   = 1;
	outFormat->sampleRate = DNFT_RATE;
	return reinterpret_cast<RewampDecoder *>(d);
}

uint64_t dnft_read(RewampDecoder *dec, float *out, uint64_t frameCount) {
	DnftDecoder *d = D(dec);
	if (!d || !out || frameCount == 0) return 0;
	std::lock_guard<std::mutex> lk(g_dnft_mtx);

	// The end applies only while no loop is forced: repeat can be armed
	// mid-track, and then the tune must keep playing (Dart loops it).
	// Positions are in SONG time: at another speed one output sample covers
	// [speed] samples of the song.
	const double speed = d->speed > 0.0 ? d->speed : 1.0;
	const bool ends = d->totalFrames > 0 && g_force_loop_mode == 0;
	if (ends) {
		if (d->pos >= d->totalFrames) return 0;
		const uint64_t left = (uint64_t)((double)(d->totalFrames - d->pos) / speed) + 1;
		if (frameCount > left) frameCount = left;
	}

	uint64_t done = 0;
	while (done < frameCount) {
		if (d->pcmPos >= d->pcm.size()) {
			// The last frame of a halted song may still have produced samples.
			if (d->halted) break;
			dnft_render_frame(d);
			continue;
		}
		size_t n = d->pcm.size() - d->pcmPos;
		if (n > frameCount - done) n = (size_t)(frameCount - done);
		const int16_t *src = d->pcm.data() + d->pcmPos;
		for (size_t i = 0; i < n; ++i) out[done + i] = src[i] * (1.0f / 32768.0f);
		d->pcmPos += n;
		done += n;
	}
	if (done == 0) return 0;

	dnft_scope::emit((int)done);
	dnft_capture_notes(d);
	if (ends)
		rewamp_psf_fade_apply_speed(out, done, 1, d->pos, d->totalFrames, d->fadeFrames, speed);
	d->pos += (uint64_t)((double)done * speed);
	return done;
}

void dnft_seek(RewampDecoder *dec, uint64_t frameIndex) {
	DnftDecoder *d = D(dec);
	if (!d) return;
	std::lock_guard<std::mutex> lk(g_dnft_mtx);
	// No random access: replay from the start, discarding, up to the target
	// (60 s render in well under a second). Song time, so at 1x.
	if (d->speed != 1.0) d->l.gen->SetPlaybackSpeed(1.0);
	uint64_t at;
	if (frameIndex < d->pos) {
		dnft_start(d);
		at = 0;
	} else {
		at = d->pos;
	}
	while (at < frameIndex) {
		if (d->pcmPos >= d->pcm.size()) {
			if (d->halted) break;
			dnft_render_frame(d);
			continue;
		}
		size_t n = d->pcm.size() - d->pcmPos;
		if (n > frameIndex - at) n = (size_t)(frameIndex - at);
		d->pcmPos += n;
		at += n;
	}
	d->pos = at;
	if (d->speed != 1.0) d->l.gen->SetPlaybackSpeed(d->speed);
	dnft_scope::resync((int)(d->pcm.size() - d->pcmPos));
}

uint64_t dnft_length(RewampDecoder *dec) {
	DnftDecoder *d = D(dec);
	if (!d) return 0;
	return g_force_loop_mode == 0 && d->totalFrames > 0 ? d->totalFrames : d->passFrames;
}

// Native speed: the tracker's engine frames run faster or slower at the same
// chip clock — the player that DRIVES the chips speeds up, the pitch does not
// move (the NSF players' way). Below 8 engine frames per second the APU's
// buffers would overflow: refused, the generic resampler takes over.
int dnft_set_speed(RewampDecoder *dec, double speed) {
	DnftDecoder *d = D(dec);
	if (!d || speed < 0.2 || speed > 3.0) return 0;
	std::lock_guard<std::mutex> lk(g_dnft_mtx);
	if (!d->l.gen->SetPlaybackSpeed(speed)) {
		// Refused: the contract is "I stay at 1x", the resampler does the rest.
		d->l.gen->SetPlaybackSpeed(1.0);
		d->speed = 1.0;
		return 0;
	}
	d->speed = speed;
	return 1;
}

void dnft_close(RewampDecoder *dec) {
	DnftDecoder *d = D(dec);
	if (!d) return;
	std::lock_guard<std::mutex> lk(g_dnft_mtx);
	dnft_scope::disable();
	dnft_unload(d->l);
	delete d;
}

// ── Pattern view ──────────────────────────────────────────────────────────
// A FamiTracker "frame" maps one pattern per channel, so the viewable unit is
// the frame (pattern == order, as for Furnace).

int dnft_pattern_song_info(RewampDecoder *dec, RewampPatternSongInfo *out) {
	DnftDecoder *d = D(dec);
	if (!d || !out || d->patOrders <= 0 || d->voices <= 0) return 0;
	out->num_channels = d->voices;
	out->num_orders   = d->patOrders;
	out->num_patterns = d->patOrders;
	int maxFx = 1;
	for (int c = 0; c < d->voices; ++c) {
		const int n = (int)d->l.doc->GetEffColumns(d->track, c) + 1;
		if (n > maxFx) maxFx = n;
	}
	out->max_fx_cols  = maxFx;
	out->vol_chars    = 1;     // volume is one hex digit
	out->fxcode_chars = 1;     // effect is one letter
	return 1;
}

int dnft_pattern_order(RewampDecoder *dec, int order) {
	DnftDecoder *d = D(dec);
	return (d && order >= 0 && order < d->patOrders) ? order : -1;
}

int dnft_pattern_num_rows(RewampDecoder *dec, int pattern) {
	DnftDecoder *d = D(dec);
	if (!d || pattern < 0 || pattern >= d->patOrders) return 0;
	return d->patEffRows[pattern];
}

int dnft_pattern_get(RewampDecoder *dec, int pattern, RewampPatternCell *out, int maxCells) {
	DnftDecoder *d = D(dec);
	if (!d || !out || pattern < 0 || pattern >= d->patOrders) return 0;
	static const char *H = "0123456789ABCDEF";
	const int rows = d->patRows, chans = d->voices;
	int k = 0;
	for (int r = 0; r < rows; ++r)
		for (int c = 0; c < chans; ++c) {
			if (k >= maxCells) return k;
			stChanNote n;
			d->l.doc->GetNoteData(d->track, pattern, c, r, &n);
			RewampPatternCell *cell = &out[k++];
			memset(cell, 0, sizeof(*cell));
			if (n.Note >= NOTE_C && n.Note <= NOTE_B)
				cell->note = (int16_t)(n.Octave * 12 + (n.Note - NOTE_C));
			else if (n.Note == RELEASE) cell->note = REWAMP_NOTE_OFF;
			else if (n.Note == HALT)    cell->note = REWAMP_NOTE_CUT;
			else                        cell->note = REWAMP_NOTE_EMPTY;
			cell->instrument = n.Instrument < MAX_INSTRUMENTS ? n.Instrument : -1;
			cell->volume = -1;
			if (n.Vol < MAX_VOLUME) cell->vol[0] = H[n.Vol & 15];
			int nfx = 0;
			const int cols = (int)d->l.doc->GetEffColumns(d->track, c) + 1;
			for (int e = 0; e < cols && e < MAX_EFFECT_COLUMNS && nfx < REWAMP_PATTERN_MAX_FX; ++e) {
				const int fx = n.EffNumber[e];
				if (fx == EF_NONE || fx >= EF_COUNT) continue;
				cell->fx[nfx][0] = EFF_CHAR[fx];
				cell->fxval[nfx] = n.EffParam[e];
				nfx++;
			}
			cell->num_fx = (uint8_t)nfx;
			for (int e = nfx; e < REWAMP_PATTERN_MAX_FX; ++e) cell->fxval[e] = -1;
		}
	return k;
}

void dnft_pattern_cursor(RewampDecoder *dec, int *order, int *row) {
	DnftDecoder *d = D(dec);
	if (order) *order = d ? d->l.gen->GetPlayerFrame() : -1;
	if (row)   *row   = d ? d->l.gen->GetPlayerRow()   : -1;
}

const RewampPluginVTable kDnftVTable = {
	"dnft",
	dnft_probe,
	dnft_open,
	dnft_read,
	dnft_seek,
	dnft_length,
	dnft_close,
	NULL,                    /* configure_loop: Dart counts the passes */
	1,                       /* supportsNativeFadeout: our own end fade */
	"dnft",                  /* engine_id (fade_secs) */
	NULL,                    /* param_changed */
	dnft_pattern_song_info,
	dnft_pattern_order,
	dnft_pattern_num_rows,
	dnft_pattern_get,
	dnft_pattern_cursor,
	NULL,                    /* probe_path */
	0,                       /* noPrefixProbe */
	dnft_set_speed,          /* native speed (engine frame rate) */
};

}  // namespace

extern "C" const RewampPluginVTable *rewamp_dnft_plugin(void) { return &kDnftVTable; }

// ── Subsong probe — static cache read by the accessors ──────────────────────
// A module holds several tracks; titles and lengths come from the document
// (no rendering).

#define DNFT_PROBE_MAX 256
static int  s_dprobe_count = 0;
static char s_dprobe_titles[DNFT_PROBE_MAX][256];
static int  s_dprobe_durations_ms[DNFT_PROBE_MAX];
static char s_dprobe_path[4096] = { 0 };

extern "C" int rewamp_dnft_probe_subsong_info(const char *path) {
	if (!path) { s_dprobe_count = 0; s_dprobe_path[0] = '\0'; return 0; }
	char clean[4096];
	parse_subsong(path, clean, sizeof(clean));
	if (s_dprobe_count > 0 && strcmp(s_dprobe_path, clean) == 0) return s_dprobe_count;
	s_dprobe_count = 0;
	s_dprobe_path[0] = '\0';
	const char *dot = strrchr(clean, '.');
	if (!dot || !rewamp_ext_in_list(dot + 1, kDnftExts)) return 0;

	std::lock_guard<std::mutex> lk(g_dnft_mtx);
	Loaded l;
	if (!dnft_load(clean, l)) return 0;
	int count = (int)l.doc->GetTrackCount();
	if (count < 1) count = 1;
	if (count > DNFT_PROBE_MAX) count = DNFT_PROBE_MAX;
	const double fade = dnft_fade_seconds();
	for (int i = 0; i < count; ++i) {
		const CString t = l.doc->GetTrackTitle(i);
		strncpy(s_dprobe_titles[i], (LPCTSTR)t, sizeof(s_dprobe_titles[i]) - 1);
		s_dprobe_titles[i][sizeof(s_dprobe_titles[i]) - 1] = '\0';
		bool loops = false;
		const double pass = dnft_pass_seconds(l.doc, i, &loops);
		s_dprobe_durations_ms[i] = pass > 0.0 ? (int)((pass + (loops ? fade : 0.0)) * 1000.0) : -1;
	}
	dnft_unload(l);
	s_dprobe_count = count;
	strncpy(s_dprobe_path, clean, sizeof(s_dprobe_path) - 1);
	s_dprobe_path[sizeof(s_dprobe_path) - 1] = '\0';
	return count;
}

extern "C" const char *rewamp_dnft_probe_get_title(int idx) {
	return (idx >= 0 && idx < s_dprobe_count) ? s_dprobe_titles[idx] : "";
}

extern "C" int rewamp_dnft_probe_get_duration_ms(int idx) {
	return (idx >= 0 && idx < s_dprobe_count) ? s_dprobe_durations_ms[idx] : -1;
}

#endif /* REWAMP_WITH_DNFT */
