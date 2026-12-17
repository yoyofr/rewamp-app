/*
** Dn-FamiTracker - NES/Famicom sound tracker
** Copyright (C) 2020-2025 D.P.C.M.
** FamiTracker Copyright (C) 2005-2020 Jonathan Liss
** 0CC-FamiTracker Copyright (C) 2014-2018 HertzDevil
**
** This program is free software: you can redistribute it and/or modify
** it under the terms of the GNU General Public License as published by
** the Free Software Foundation, either version 3 of the License, or
** (at your option) any later version.
**
** This program is distributed in the hope that it will be useful,
** but WITHOUT ANY WARRANTY; without even the implied warranty of
** MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
** GNU General Public License for more details.
**
** You should have received a copy of the GNU General Public License
** along with this program. If not, see https://www.gnu.org/licenses/.
*/

#pragma once

// rewamp: HEADLESS sound generator. The editor's CSoundGen is a Windows
// thread that owns the audio device, the tracker view, the visualizer and the
// instrument recorder; this one keeps only the playback engine — the same
// per-frame steps (RunFrame, PlayChannelNotes, UpdatePlayer, UpdateChannels,
// UpdateAPU) and the same period/vibrato tables — and is driven one frame at
// a time by its caller (RenderFrame), which collects the APU's samples.
// Function bodies are Dn-FamiTracker's own (SoundGen.cpp), minus the device,
// thread and view code; every departure is marked "rewamp:".

#include "Common.h"
#include "FamiTrackerTypes.h"
#include "ChannelState.h"
#include <cstdint>
#include <memory>
#include <vector>

const int VIBRATO_LENGTH = 256;
const int TREMOLO_LENGTH = 256;

// Player modes
enum play_mode_t : int {
	MODE_PLAY,				// Play from top of pattern
	MODE_PLAY_START,		// Play from start of song
	MODE_PLAY_REPEAT,		// Play and repeat
	MODE_PLAY_CURSOR,		// Play from cursor
	MODE_PLAY_FRAME,		// Play frame
	MODE_PLAY_MARKER,		// // // 050B (row marker, aka "bookmark")
};

class stChanNote;		// // //
struct stRecordSetting;
enum note_prio_t : int;
class CChannelHandler;
class CFamiTrackerDoc;
class CInstrument;		// // //
class CSequence;		// // //
class CAPU;
class CDSample;
class CTrackerChannel;
class CFTMComponentInterface;		// // //
class CRegisterState;		// // //

class CSoundGen : public IAudioCallback
{
public:
	CSoundGen();
	virtual ~CSoundGen();

	// ── rewamp: the headless driver ─────────────────────────────────────────
	/// Sets the APU up for [SampleRate] (mono, as the tracker renders) and
	/// applies the emulation and mixer settings: the audio part of the
	/// editor's ResetAudioDevice, without a device.
	bool SetupAudio(int SampleRate);
	/// Starts [Track] from its beginning.
	void StartSong(int Track);
	/// Runs ONE engine frame and appends the samples it produced to [Out].
	/// Returns false once the song has halted (Cxx) or the player stopped.
	bool RenderFrame(std::vector<int16_t> &Out);
	/// How many times playback came back to a frame it had already played
	/// (the song looped).
	int GetLoopCount() const { return m_iLoopCount; }
	/// Channels (document order) whose notes are not played: the editor's
	/// mute, which turns a row into a note halt, global effects excepted.
	void SetMuteMask(uint64_t Mask);
	CAPU *GetAPU() const { return m_pAPU; }
	/// Playback speed: engine frames run [Speed] times as often — rows,
	/// instrument sequences and effects all go faster, the chips' clock (the
	/// pitch) does not move. False when the frame rate would fall below what
	/// the APU's buffers hold (8 Hz).
	bool SetPlaybackSpeed(double Speed);

	// IAudioCallback: one APU frame of samples.
	void FlushBuffer(int16_t const * pBuffer, uint32_t Size) override;

	// One time initialization
	void		AssignDocument(CFamiTrackerDoc *pDoc);
	void		RemoveDocument();

	// Multiple times initialization
	void		RegisterChannels(int Chip, CFamiTrackerDoc *pDoc);
	void		SelectChip(int Chip);
	void		LoadMachineSettings();		// // // 050B

	CChannelHandler *GetChannel(int Index) const;
	void		DocumentPropertiesChanged(CFamiTrackerDoc *pDocument);

	// Vibrato
	void		 GenerateVibratoTable(vibrato_t Type);
	void		 SetupVibratoTable(vibrato_t Type);
	int			 ReadVibratoTable(int index) const;

	// Period
	int			 ReadPeriodTable(int Index, int Table) const;		// // //

	// Player interface
	void		 StopPlayer();
	void		 LoadSettings();
	void		 SilentAll();
	void		 ResetState();
	void		 ResetTempo();
	void		 SetHighlightRows(int Rows);		// // //
	float		 GetTempo() const;
	bool		 IsPlaying() const { return m_bPlaying; };

	void		 SetJumpPattern(int Pattern);
	void		 SetSkipRow(int Row);
	void		 EvaluateGlobalEffects(stChanNote *NoteData, int EffColumns);
	stDPCMState	 GetDPCMState() const;
	int			 GetChannelVolume(int Channel) const;		// // //

	/** Add cycles to model execution time (capped at vblank). */
	void		AddCyclesUnlessEndOfFrame(int Count);

	uint8_t		GetReg(int Chip, int Reg) const;
	CRegisterState *GetRegState(unsigned Chip, unsigned Reg) const;		// // //
	double		GetChannelFrequency(unsigned Chip, int Channel) const;		// // //
	int		GetFDSModCounter() const;

	void		WaveChanged();
	bool		HasWaveChanged() const;

	void		WriteRegister(uint16_t Reg, uint8_t Value);
	void		RegisterKeyState(int Channel, int Note);

	int			GetPlayerRow() const;
	int			GetPlayerFrame() const;
	int			GetPlayerTrack() const;
	int			GetPlayerTicks() const;
	void		QueueNote(int Channel, stChanNote &NoteData, note_prio_t Priority) const;
	void		ForceReloadInstrument(int Channel);		// // //

	// Instrument recorder: not built (editor feature); kept for the document.
	CInstrument		*GetRecordInstrument() const { return nullptr; }
	void			ResetDumpInstrument() {}
	int				GetRecordChannel() const { return -1; }
	void			SetRecordChannel(int) {}

	bool HasDocument() const { return m_pDocument != NULL; };
	CFamiTrackerDoc *GetDocument() const { return m_pDocument; };
	CFTMComponentInterface *GetDocumentInterface() const;

	void SetSequencePlayPos(const CSequence *pSequence, int Pos);
	int GetSequencePlayPos(const CSequence *pSequence);

	int GetDefaultInstrument() const { return 0; }

	static const double NEW_VIBRATO_DEPTH[];
	static const double OLD_VIBRATO_DEPTH[];

	std::vector<int16_t> SurveyMixLevels;

private:
	void		CreateChannels();
	void		AssignChannel(CTrackerChannel *pTrackerChannel);		// // //
	void		ResetAPU();
	void		ApplyAudioSettings();

	void		UpdateChannels();
	void		UpdateAPU();
	void		UpdatePlayer();
	void		PlayChannelNotes();
	void	 	PlayNote(int Channel, stChanNote *NoteData, int EffColumns);
	void		RunFrame();
	void		CheckControl();
	void		BeginPlayer(play_mode_t Mode, int Track);
	void		HaltPlayer();
	void		MakeSilent();
	void		SetupSpeed();
	bool		PlayerGetNote(int Track, int Frame, int Channel, int Row, stChanNote &NoteData);

	void		ReadPatternRow();
	void		PlayerStepRow();
	void		PlayerStepFrame();
	void		PlayerJumpTo(int Frame);
	void		PlayerSkipTo(int Row);
	void		MarkFramePlayed();

	void		ApplyGlobalState();		// // //
	void		ApplyGlobalTempoState(stFullState *pState);

private:
	CChannelHandler		*m_pChannels[CHANNELS];
	CTrackerChannel		*m_pTrackerChannels[CHANNELS];
	size_t				m_iChannelPos = 0;		// rewamp: was a function static (one generator per process)
	CFamiTrackerDoc		*m_pDocument;
	CAPU				*m_pAPU;

	bool UseExtOPLL;
	int OPLLDefaultPatchSet;
	std::vector<uint8_t> OPLLHardwarePatchBytes;
	std::vector<std::string> OPLLHardwarePatchNames;
	bool UseSurveyMix;
	std::vector<int16_t> DeviceMixOffset;

	// rewamp: output of the frame being rendered, and the audio set-up state.
	std::vector<int16_t> *m_pOut = nullptr;
	int					m_iSampleRate = 0;
	uint64_t			m_iMuteMask = 0;
	int					m_iLoopCount = 0;
	double				m_dSpeed = 1.0;		// rewamp: playback speed

	// Tracker playing variables
	unsigned int		m_iTempo;							// Tempo and speed
	unsigned int		m_iSpeed;
	int					m_iGrooveIndex;						// // // Current groove
	unsigned int		m_iGroovePosition;					// // // Groove position
	int					m_iTempoAccum;						// Used for speed calculation
	unsigned int		m_iPlayTicks;
	bool				m_bPlaying;							// True when tracker is playing back the module
	bool				m_bHaltRequest;						// True when a halt is requested
	bool				m_bPlayLooping;
	int					m_iFrameCounter;

	int					m_iUpdateCycles;					// Number of cycles/APU update
	int					m_iConsumedCycles;					// Cycles consumed by the update registers functions

	unsigned int		m_iSpeedSplitPoint;					// Speed/tempo split point fetched from the module
	unsigned int		m_iFrameRate;						// Module frame rate
	int					m_iLastHighlight;					// // //

	int					m_iJumpToPattern;
	int					m_iSkipToRow;
	bool				m_bDoHalt;							// // // Cxx effect
	int					m_iStepRows;						// # of rows skipped last update
	int					m_iRowTickCount;					// // // 050B
	play_mode_t			m_iPlayMode;

	unsigned int		m_iNoteLookupTableNTSC[96];			// For 2A03
	unsigned int		m_iNoteLookupTablePAL[96];			// For 2A07
	unsigned int		m_iNoteLookupTableSaw[96];			// For VRC6 sawtooth
	unsigned int		m_iNoteLookupTableVRC7[12];			// // // For VRC7
	unsigned int		m_iNoteLookupTableFDS[96];			// For FDS
	unsigned int		m_iNoteLookupTableN163[96];			// For N163
	unsigned int		m_iNoteLookupTableS5B[96];			// // // For 5B, internal use only
	int					m_iVibratoTable[VIBRATO_LENGTH];

	machine_t			m_iMachineType;						// // // NTSC/PAL

	static const int	AVERAGE_BPM_SIZE = 24;		// // // 050B
	float				m_fBPMCacheValue[AVERAGE_BPM_SIZE];
	int					m_iBPMCacheTicks[AVERAGE_BPM_SIZE];
	int					m_iBPMCachePosition = 0;

	int					m_iTempoDecrement;
	int					m_iTempoRemainder;
	bool				m_bUpdateRow;

	volatile bool		m_bWaveChanged;
	volatile bool		m_bInternalWaveChanged;

	int					m_iQueuedFrame;					// Queued frame
	int					m_iPlayTrack;					// Current track that is playing
	int					m_iPlayFrame;					// Current frame to play
	int					m_iPlayRow;						// Current row to play
	bool				m_bDirty;						// Row/frame has changed
	unsigned int		m_iFramesPlayed;				// Total number of frames played since start
	unsigned int		m_iRowsPlayed;					// Total number of rows played since start
	bool				m_bFramePlayed[MAX_FRAMES];		// true for each frame played

	const CSequence		*m_pSequencePlayPos;
	int					m_iSequencePlayPos;
	int					m_iSequenceTimeout;
};
