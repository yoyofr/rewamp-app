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

// rewamp: HEADLESS version of Dn-FamiTracker's SoundGen.cpp — see SoundGen.h.
// The playback functions below are the original ones; the device, thread,
// view, visualizer, WAV render, MIDI and instrument-recorder code is gone,
// and every other change is marked "rewamp:".

#include "stdafx.h"
#include "FamiTracker.h"
#include "FamiTrackerTypes.h"
#include "FTMComponentInterface.h"		// // //
#include "FamiTrackerDoc.h"
#include "APU/APU.h"
#include "ChannelHandler.h"
#include "ChannelsN163.h" // N163 channel count
#include "DSample.h"		// // //
#include "SoundGen.h"
#include "Settings.h"
#include "TrackerChannel.h"
#include "ChannelFactory.h"		// // // test
#include "DetuneTable.h"		// // //
#include <array>
#include <cstdio>
#include <stdexcept>
#include "rewamp_dnft_scope.h"	// rewamp: per-voice oscilloscopes

// The depth of each vibrato level
const double CSoundGen::NEW_VIBRATO_DEPTH[] = {
	1.0, 1.5, 2.5, 4.0, 5.0, 7.0, 10.0, 12.0, 14.0, 17.0, 22.0, 30.0, 44.0, 64.0, 96.0, 128.0
};

const double CSoundGen::OLD_VIBRATO_DEPTH[] = {
	1.0, 1.0, 2.0, 3.0, 4.0, 7.0, 8.0, 15.0, 16.0, 31.0, 32.0, 63.0, 64.0, 127.0, 128.0, 255.0
};

CSoundGen::CSoundGen() :
	m_pDocument(NULL),
	m_pAPU(NULL),
	m_iTempo(0),		// // //
	m_iSpeed(0),
	m_iGrooveIndex(-1),
	m_iGroovePosition(0),
	m_iTempoAccum(0),
	m_iPlayTicks(0),
	m_bPlaying(false),
	m_bHaltRequest(false),
	m_bPlayLooping(false),
	m_iFrameCounter(0),
	m_iUpdateCycles(0),
	m_iConsumedCycles(0),
	m_iSpeedSplitPoint(0),
	m_iFrameRate(0),
	m_iLastHighlight(0),
	m_iJumpToPattern(-1),
	m_iSkipToRow(-1),
	m_bDoHalt(false),
	m_iStepRows(0),
	m_iRowTickCount(0),
	m_iPlayMode(MODE_PLAY_START),
	m_iMachineType(NTSC),
	m_iTempoDecrement(0),
	m_iTempoRemainder(0),
	m_bUpdateRow(false),
	m_bWaveChanged(0),		// // //
	m_bInternalWaveChanged(0),
	m_iQueuedFrame(-1),
	m_iPlayTrack(0),
	m_iPlayFrame(0),
	m_iPlayRow(0),
	m_bDirty(false),
	m_iFramesPlayed(0),
	m_iRowsPlayed(0),
	m_pSequencePlayPos(NULL),
	m_iSequencePlayPos(0),
	m_iSequenceTimeout(0)
{
	memset(m_bFramePlayed, 0, sizeof(m_bFramePlayed));
	memset(m_iVibratoTable, 0, sizeof(m_iVibratoTable));

	// Create APU
	m_pAPU = new CAPU(this);		// // //

	// Create all kinds of channels
	CreateChannels();

	// Initialize emulation/mixer objects
	UseSurveyMix = false;
	DeviceMixOffset.resize(CHIP_LEVEL_COUNT);
	std::fill(DeviceMixOffset.begin(), DeviceMixOffset.end(), 0);
	SurveyMixLevels.resize(CHIP_LEVEL_COUNT);
	std::fill(SurveyMixLevels.begin(), SurveyMixLevels.end(), 0);
	UseExtOPLL = false;
	OPLLDefaultPatchSet = theApp.GetSettings()->Emulation.iVRC7Patch;

	OPLLHardwarePatchBytes.resize(19 * 8);
	std::fill(OPLLHardwarePatchBytes.begin(), OPLLHardwarePatchBytes.end(), 0);

	OPLLHardwarePatchNames.resize(19);
	std::fill(OPLLHardwarePatchNames.begin(), OPLLHardwarePatchNames.end(), "");
	OPLLHardwarePatchNames.at(0) = "(custom instrument)";		// patch 0 must always be named "(custom instrument)"
}

CSoundGen::~CSoundGen()
{
	// Delete APU
	SAFE_RELEASE(m_pAPU);

	// Remove channels
	for (int i = 0; i < CHANNELS; ++i) {
		SAFE_RELEASE(m_pChannels[i]);
		SAFE_RELEASE(m_pTrackerChannels[i]);
	}
}

//
// rewamp: the headless driver
//

bool CSoundGen::SetupAudio(int SampleRate)
{
	m_iSampleRate = SampleRate;
	if (!m_pAPU->SetupSound(SampleRate, 1, (m_iMachineType == NTSC) ? MACHINE_NTSC : MACHINE_PAL))
		return false;
	ApplyAudioSettings();
	return true;
}

// The emulation and mixer part of the editor's ResetAudioDevice().
void CSoundGen::ApplyAudioSettings()
{
	if (!m_pDocument || !m_iSampleRate)
		return;
	CSettings *pSettings = theApp.GetSettings();

	for (int i = 0; i < CHIP_LEVEL_COUNT; ++i)
		DeviceMixOffset[i] = m_pDocument->GetLevelOffset(i);

	UseSurveyMix = m_pDocument->GetSurveyMixCheck();

	OPLLDefaultPatchSet = pSettings->Emulation.iVRC7Patch;

	{
		UseExtOPLL = m_pDocument->GetExternalOPLLChipCheck();
		// initialize default patchset if it hasn't been already
		// ONLY IF a module is present
		if (!UseExtOPLL && m_pDocument->IsFileLoaded())
			m_pDocument->SetOPLLPatchSet(OPLLDefaultPatchSet);

		for (int i = 0; i < 19; ++i) {
			for (int j = 0; j < 8; ++j) OPLLHardwarePatchBytes.at((8 * i) + j) = m_pDocument->GetOPLLPatchByte((8 * i) + j);
			OPLLHardwarePatchNames.at(i) = m_pDocument->GetOPLLPatchName(i);
		}
	}

	{
		auto config = CAPUConfig(m_pAPU);

		// Update FamiTracker emulation
		config.SetupEmulation(
			pSettings->Emulation.bNamcoMixing,
			OPLLDefaultPatchSet,
			UseExtOPLL,
			OPLLHardwarePatchBytes,
			OPLLHardwarePatchNames
		);

		// Update blip-buffer filtering and hardware-based expansion mixing
		config.SetupMixer(
			pSettings->Sound.iBassFilter,
			pSettings->Sound.iTrebleFilter,
			pSettings->Sound.iTrebleDamping,
			pSettings->Sound.iMixVolume,
			UseSurveyMix,
			pSettings->Emulation.iFDSLowpass,
			pSettings->Emulation.iN163Lowpass,
			DeviceMixOffset
		);

		if (UseSurveyMix) {
			// Override expansion chip level mixing when using survey hardware levels
			for (int i = 0; i < CHIP_LEVEL_COUNT; i++)
				config.SetChipLevel(static_cast<chip_level_t>(i), static_cast<double>(SurveyMixLevels.at(i)) / 100.0, true);
		}
		else {
			config.SetChipLevel(CHIP_LEVEL_APU1, static_cast<double>(pSettings->ChipLevels.iLevelAPU1) / 10.0);
			config.SetChipLevel(CHIP_LEVEL_APU2, static_cast<double>(pSettings->ChipLevels.iLevelAPU2) / 10.0);
			config.SetChipLevel(CHIP_LEVEL_VRC6, static_cast<double>(pSettings->ChipLevels.iLevelVRC6) / 10.0);
			config.SetChipLevel(CHIP_LEVEL_VRC7, static_cast<double>(pSettings->ChipLevels.iLevelVRC7) / 10.0);
			config.SetChipLevel(CHIP_LEVEL_FDS , static_cast<double>(pSettings->ChipLevels.iLevelFDS) / 10.0);
			config.SetChipLevel(CHIP_LEVEL_MMC5, static_cast<double>(pSettings->ChipLevels.iLevelMMC5) / 10.0);
			config.SetChipLevel(CHIP_LEVEL_N163, static_cast<double>(pSettings->ChipLevels.iLevelN163) / 10.0);
			config.SetChipLevel(CHIP_LEVEL_S5B , static_cast<double>(pSettings->ChipLevels.iLevelS5B) / 10.0);
		}
	}
}

void CSoundGen::StartSong(int Track)
{
	BeginPlayer(MODE_PLAY_START, Track);
}

// The body of the editor's OnIdle(), one frame at a time.
bool CSoundGen::RenderFrame(std::vector<int16_t> &Out)
{
	if (!m_pDocument || !m_pDocument->IsFileLoaded() || !m_iSampleRate)
		return false;

	m_pOut = &Out;
	++m_iFrameCounter;

	// Read module framerate
	m_iFrameRate = m_pDocument->GetFrameRate();

	RunFrame();

	// Play queued notes
	PlayChannelNotes();

	// Update player
	UpdatePlayer();

	// Channel updates (instruments, effects etc)
	UpdateChannels();

	// Update APU registers
	UpdateAPU();

	if (m_bHaltRequest) {
		// Halt has been requested, abort playback here
		HaltPlayer();
	}
	m_pOut = nullptr;
	return m_bPlaying;
}

void CSoundGen::FlushBuffer(int16_t const * pBuffer, uint32_t Size)
{
	// Callback method from emulation: one APU frame of mono samples.
	if (m_pOut)
		m_pOut->insert(m_pOut->end(), pBuffer, pBuffer + Size);
	dnft_scope::end_frame(Size);	// rewamp: close the oscilloscopes' frame
}

bool CSoundGen::SetPlaybackSpeed(double Speed)
{
	if (!m_pDocument || !m_pAPU || Speed <= 0.0)
		return false;
	const bool Ntsc = m_pDocument->GetMachine() == NTSC;
	const int BaseFreq = Ntsc ? CAPU::BASE_FREQ_NTSC : CAPU::BASE_FREQ_PAL;
	int Rate = m_pDocument->GetEngineSpeed();
	if (Rate == 0)
		Rate = Ntsc ? CAPU::FRAME_RATE_NTSC : CAPU::FRAME_RATE_PAL;
	const double Effective = Rate * Speed;
	if (Effective < 8.5)
		return false;
	// Engine frames and APU frames stay the same length, so the APU still
	// closes one frame of samples per engine frame. At 1x this is exactly
	// LoadMachineSettings' value.
	m_iUpdateCycles = (Speed == 1.0) ? BaseFreq / Rate
	                                 : static_cast<int>(BaseFreq / Effective + 0.5);
	m_pAPU->SetFrameCycles(m_iUpdateCycles);
	m_dSpeed = Speed;
	return true;
}

void CSoundGen::SetMuteMask(uint64_t Mask)
{
	// The editor halts a channel when it is muted (the view's ToggleChannel),
	// then skips its rows: PlayerGetNote alone only stops NEW notes, the one
	// that was sounding would keep playing.
	const uint64_t Newly = Mask & ~m_iMuteMask;
	m_iMuteMask = Mask;
	if (!m_pDocument)
		return;
	const int Channels = m_pDocument->GetChannelCount();
	for (int i = 0; i < Channels && i < 64; ++i) {
		if ((Newly >> i) & 1) {
			stChanNote Halt;
			Halt.Note = HALT;
			QueueNote(i, Halt, NOTE_PRIO_1);
		}
	}
}

// The editor's CFamiTrackerView::PlayerGetNote: a muted channel plays a note
// halt, keeping the effects that act on the whole song.
bool CSoundGen::PlayerGetNote(int Track, int Frame, int Channel, int Row, stChanNote &NoteData)
{
	bool ValidCommand = false;

	m_pDocument->GetNoteData(Track, Frame, Channel, Row, &NoteData);

	if (Channel >= 64 || !((m_iMuteMask >> Channel) & 1)) {
		ValidCommand = true;
	}
	else {
		// These effects will pass even if the channel is muted
		const int PASS_EFFECTS[] = {EF_HALT, EF_JUMP, EF_SPEED, EF_SKIP, EF_GROOVE,
			EF_VRC7_PORT, EF_VRC7_WRITE,
			EF_N163_WAVE_BUFFER,
			EF_SUNSOFT_ENV_HI, EF_SUNSOFT_ENV_LO, EF_SUNSOFT_ENV_TYPE, EF_SUNSOFT_NOISE
		};		// // //
		int Columns = m_pDocument->GetEffColumns(Track, Channel) + 1;

		NoteData.Note		= HALT;
		NoteData.Octave		= 0;
		NoteData.Instrument = 0;

		for (int j = 0; j < Columns; ++j) {
			bool Clear = true;
			for (int k = 0; k < (int)(sizeof(PASS_EFFECTS) / sizeof(int)); ++k) {		// // //
				if (NoteData.EffNumber[j] == PASS_EFFECTS[k]) {
					ValidCommand = true;
					Clear = false;
				}
			}
			if (Clear)
				NoteData.EffNumber[j] = EF_NONE;
		}
	}

	return ValidCommand;
}

// Coming back to a frame already played = the song looped.
void CSoundGen::MarkFramePlayed()
{
	if (m_iPlayFrame >= 0 && m_iPlayFrame < MAX_FRAMES && m_bFramePlayed[m_iPlayFrame]) {
		++m_iLoopCount;
		// A new pass starts: forget the frames of the previous one, or every
		// frame of this pass would count as one more loop.
		memset(m_bFramePlayed, 0, sizeof(m_bFramePlayed));
	}
}

void CSoundGen::RemoveDocument()
{
	m_pDocument = NULL;
}

void CSoundGen::SelectChip(int Chip)
{
	// The editor's OnSetChip, called directly (no audio thread).
	{
		auto config = CAPUConfig(m_pAPU);
		config.SetExternalSound(Chip);
	}

	// Enable internal channels after reset
	m_pAPU->Write(0x4015, 0x0F);
	m_pAPU->Write(0x4017, 0x00);

	// MMC5
	if (Chip & SNDCHIP_MMC5)
		m_pAPU->Write(0x5015, 0x03);
}

void CSoundGen::LoadSettings()
{
	ApplyAudioSettings();
}

void CSoundGen::StopPlayer()
{
	HaltPlayer();
}

void CSoundGen::SilentAll()
{
	MakeSilent();
}

void CSoundGen::RegisterKeyState(int Channel, int Note)
{
	// rewamp: the editor shows key presses; nothing to do here.
}

void CSoundGen::SetHighlightRows(int Rows)		// // //
{
	m_iLastHighlight = Rows;
}

void CSoundGen::CreateChannels()
{
	// Only called once!

	// Clear all channels
	for (int i = 0; i < CHANNELS; ++i) {
		m_pChannels[i] = NULL;
		m_pTrackerChannels[i] = NULL;
	}

	// 2A03/2A07
	// // // Short header names
#ifdef _DUAL_CH		// // //
	CSquare1Chan *PU1 = new C2A03Square();
	AssignChannel(new CTrackerChannel(_T("Pulse 1"), _T("PU1"), SNDCHIP_NONE, CHANID_SQUARE1));
	AssignChannel(new CTrackerChannel(_T("Pulse 1 SFX"), _T("PU1*"), SNDCHIP_NONE, CHANID_SQUARE1));
#else
	AssignChannel(new CTrackerChannel(_T("Pulse 1"), _T("PU1"), SNDCHIP_NONE, CHANID_SQUARE1));
	AssignChannel(new CTrackerChannel(_T("Pulse 2"), _T("PU2"), SNDCHIP_NONE, CHANID_SQUARE2));
#endif
	AssignChannel(new CTrackerChannel(_T("Triangle"), _T("TRI"), SNDCHIP_NONE, CHANID_TRIANGLE));
	AssignChannel(new CTrackerChannel(_T("Noise"), _T("NOI"), SNDCHIP_NONE, CHANID_NOISE));
	AssignChannel(new CTrackerChannel(_T("DPCM"), _T("DMC"), SNDCHIP_NONE, CHANID_DPCM));

	// Konami VRC6
	AssignChannel(new CTrackerChannel(_T("VRC6 Pulse 1"), _T("V1"), SNDCHIP_VRC6, CHANID_VRC6_PULSE1));
	AssignChannel(new CTrackerChannel(_T("VRC6 Pulse 2"), _T("V2"), SNDCHIP_VRC6, CHANID_VRC6_PULSE2));
	AssignChannel(new CTrackerChannel(_T("Sawtooth"), _T("SAW"), SNDCHIP_VRC6, CHANID_VRC6_SAWTOOTH));

	// // // Nintendo MMC5
	AssignChannel(new CTrackerChannel(_T("MMC5 Pulse 1"), _T("PU3"), SNDCHIP_MMC5, CHANID_MMC5_SQUARE1));
	AssignChannel(new CTrackerChannel(_T("MMC5 Pulse 2"), _T("PU4"), SNDCHIP_MMC5, CHANID_MMC5_SQUARE2));
	AssignChannel(new CTrackerChannel(_T("MMC5 PCM"), _T("PCM"), SNDCHIP_MMC5, CHANID_MMC5_VOICE)); // null channel handler

	// Namco N163
	AssignChannel(new CTrackerChannel(_T("Namco 1"), _T("N1"), SNDCHIP_N163, CHANID_N163_CH1));
	AssignChannel(new CTrackerChannel(_T("Namco 2"), _T("N2"), SNDCHIP_N163, CHANID_N163_CH2));
	AssignChannel(new CTrackerChannel(_T("Namco 3"), _T("N3"), SNDCHIP_N163, CHANID_N163_CH3));
	AssignChannel(new CTrackerChannel(_T("Namco 4"), _T("N4"), SNDCHIP_N163, CHANID_N163_CH4));
	AssignChannel(new CTrackerChannel(_T("Namco 5"), _T("N5"), SNDCHIP_N163, CHANID_N163_CH5));
	AssignChannel(new CTrackerChannel(_T("Namco 6"), _T("N6"), SNDCHIP_N163, CHANID_N163_CH6));
	AssignChannel(new CTrackerChannel(_T("Namco 7"), _T("N7"), SNDCHIP_N163, CHANID_N163_CH7));
	AssignChannel(new CTrackerChannel(_T("Namco 8"), _T("N8"), SNDCHIP_N163, CHANID_N163_CH8));

	// Nintendo FDS
	AssignChannel(new CTrackerChannel(_T("FDS"), _T("FDS"), SNDCHIP_FDS, CHANID_FDS));

	// Konami VRC7
	AssignChannel(new CTrackerChannel(_T("FM Channel 1"), _T("FM1"), SNDCHIP_VRC7, CHANID_VRC7_CH1));
	AssignChannel(new CTrackerChannel(_T("FM Channel 2"), _T("FM2"), SNDCHIP_VRC7, CHANID_VRC7_CH2));
	AssignChannel(new CTrackerChannel(_T("FM Channel 3"), _T("FM3"), SNDCHIP_VRC7, CHANID_VRC7_CH3));
	AssignChannel(new CTrackerChannel(_T("FM Channel 4"), _T("FM4"), SNDCHIP_VRC7, CHANID_VRC7_CH4));
	AssignChannel(new CTrackerChannel(_T("FM Channel 5"), _T("FM5"), SNDCHIP_VRC7, CHANID_VRC7_CH5));
	AssignChannel(new CTrackerChannel(_T("FM Channel 6"), _T("FM6"), SNDCHIP_VRC7, CHANID_VRC7_CH6));

	// // // Sunsoft 5B
	AssignChannel(new CTrackerChannel(_T("5B Square 1"), _T("5B1"), SNDCHIP_S5B, CHANID_S5B_CH1));
	AssignChannel(new CTrackerChannel(_T("5B Square 2"), _T("5B2"), SNDCHIP_S5B, CHANID_S5B_CH2));
	AssignChannel(new CTrackerChannel(_T("5B Square 3"), _T("5B3"), SNDCHIP_S5B, CHANID_S5B_CH3));
}

void CSoundGen::RegisterChannels(int Chip, CFamiTrackerDoc *pDoc)
{
	// This method will add channels to the document object, depending on the expansion chip used.
	// Called from the document object (from the main thread)


	// This affects the sound channel interface so it must be synchronized
	pDoc->LockDocument();

	// Clear all registered channels
	pDoc->ResetChannels();

	// Register the channels in the document
	// Expansion & internal channels
	for (int i = 0; i < sizeof(m_pTrackerChannels) / sizeof(CTrackerChannel*); ++i) {
		int ID = m_pTrackerChannels[i]->GetID();		// // //
		if (m_pChannels[i] && ((m_pTrackerChannels[i]->GetChip() & Chip) || (i < 5))			// // //
						   && (i >= CHANID_FDS || i < CHANID_N163_CH1 + pDoc->GetNamcoChannels())) {
			pDoc->RegisterChannel(m_pTrackerChannels[i], ID, m_pTrackerChannels[i]->GetChip());
		}
	}

	pDoc->UnlockDocument();
}

CChannelHandler *CSoundGen::GetChannel(int Index) const
{
	return m_pChannels[Index];
}

void CSoundGen::DocumentPropertiesChanged(CFamiTrackerDoc *pDocument)
{
	if (pDocument != m_pDocument)
		return;
	ASSERT(pDocument != NULL);

	SetupVibratoTable(pDocument->GetVibratoStyle());		// // //

	machine_t Machine = pDocument->GetMachine();
	const double A440_NOTE = 45. - pDocument->GetTuningSemitone() - pDocument->GetTuningCent() / 100.;

	std::unique_ptr<CDetuneNTSC> pDetuneNTSC(new CDetuneNTSC(A440_NOTE));
	std::unique_ptr<CDetunePAL> pDetunePAL(new CDetunePAL(A440_NOTE));
	std::unique_ptr<CDetuneSaw> pDetuneSaw(new CDetuneSaw(A440_NOTE));
	std::unique_ptr<CDetuneVRC7> pDetuneVRC7(new CDetuneVRC7(A440_NOTE));
	std::unique_ptr<CDetuneFDS> pDetuneFDS(new CDetuneFDS(A440_NOTE));
	std::unique_ptr<CDetuneN163> pDetuneN163(new CDetuneN163(A440_NOTE));
	std::unique_ptr<CDetuneS5B> pDetuneS5B(new CDetuneS5B(A440_NOTE));

	for (int i = 0; i < NOTE_COUNT; ++i) {
		double Pitch;
		
		// 2A03 / MMC5 / VRC6
		Pitch = pDetuneNTSC->FrequencyToPeriod(pDetuneNTSC->NoteToFreq(i), 1, 0);
		m_iNoteLookupTableNTSC[i] = std::lround(Pitch - pDocument->GetDetuneOffset(0, i));		// // //

		// 2A07
		Pitch = pDetunePAL->FrequencyToPeriod(pDetunePAL->NoteToFreq(i), 1, 0);
		m_iNoteLookupTablePAL[i] = std::lround(Pitch - pDocument->GetDetuneOffset(1, i));		// // //

		// VRC6 Saw
		Pitch = pDetuneSaw->FrequencyToPeriod(pDetuneSaw->NoteToFreq(i), 1, 0);
		m_iNoteLookupTableSaw[i] = std::lround(Pitch - pDocument->GetDetuneOffset(2, i));		// // //

		// // // VRC7
		if (i < NOTE_RANGE) {
			Pitch = pDetuneVRC7->FrequencyToPeriod(pDetuneVRC7->NoteToFreq(i), 1, 0);
			m_iNoteLookupTableVRC7[i] = std::lround(Pitch + pDocument->GetDetuneOffset(3, i));		// // //
		}

		// FDS
#ifdef TRANSPOSE_FDS
		Pitch = pDetuneFDS->FrequencyToPeriod(pDetuneFDS->NoteToFreq(i), 1, 0);
#else
		Pitch = (NoteToFreq(i) * 65536.0) / (clock_ntsc / 4.0);
#endif
		m_iNoteLookupTableFDS[i] = std::lround(Pitch + pDocument->GetDetuneOffset(4, i));		// // //

		// N163
		Pitch = pDetuneN163->FrequencyToPeriod(pDetuneN163->NoteToFreq(i), 1, pDocument->GetNamcoChannels());
		m_iNoteLookupTableN163[i] = std::lround(Pitch + pDocument->GetDetuneOffset(5, i));		// // //

		if (m_iNoteLookupTableN163[i] > 0xFFFF)	// 0x3FFFF
			m_iNoteLookupTableN163[i] = 0xFFFF;	// 0x3FFFF

		// // // Sunsoft 5B
		Pitch = pDetuneS5B->FrequencyToPeriod(pDetuneS5B->NoteToFreq(i), 1, 0);
		m_iNoteLookupTableS5B[i] = std::lround(Pitch - pDocument->GetDetuneOffset(0, i));
	}

#ifdef WRITE_PERIOD_FILES

	// Write periods to a single file with assembly formatting
	CStdioFile period_file("..\\nsf driver\\periods.s", CStdioFile::modeWrite | CStdioFile::modeCreate);

	const auto DumpFunc = [&period_file](const unsigned int* Table) {
		for (int i = 0; i < NOTE_COUNT; ++i) {
			unsigned int Val = Table[i] & 0xFFFF;
			CString str;
			if (i < NOTE_COUNT - 1) {
				if (i % NOTE_RANGE < NOTE_RANGE - 1)
					str.Format("$%04X, ", Val);
				else
					str.Format("$%04X\n\t.word\t", Val);
			}
			else
				str.Format("$%04X\n", Val);
			period_file.WriteString(str);
		}
	};

	// One possible optimization is to store the PAL table as the difference from the NTSC table

	period_file.WriteString("; 2A03 NTSC\n");
	period_file.WriteString(".if .defined(NTSC_PERIOD_TABLE)\n");
	period_file.WriteString("ft_periods_ntsc: ;; Patch\n\t.word\t");
	DumpFunc(m_iNoteLookupTableNTSC);

	period_file.WriteString(".endif\n\n");
	period_file.WriteString("; 2A03 PAL\n");
	period_file.WriteString(".if .defined(PAL_PERIOD_TABLE)\n");
	period_file.WriteString("ft_periods_pal: ;; Patch\n\t.word\t");
	DumpFunc(m_iNoteLookupTablePAL);

	period_file.WriteString(".endif\n\n");
	period_file.WriteString("; VRC6 Sawtooth\n");
	period_file.WriteString(".if .defined(USE_VRC6)\n");
	period_file.WriteString("ft_periods_sawtooth: ;; Patch\n\t.word\t");
	DumpFunc(m_iNoteLookupTableSaw);

	period_file.WriteString(".endif\n\n");
	period_file.WriteString("; FDS\n");
	period_file.WriteString(".if .defined(USE_FDS)\n");
	period_file.WriteString("ft_periods_fds: ;; Patch\n\t.word\t");
	DumpFunc(m_iNoteLookupTableFDS);

	period_file.WriteString(".endif\n\n");
	period_file.WriteString("; N163\n");
	period_file.WriteString(".if .defined(USE_N163)\n");
	period_file.WriteString("ft_periods_n163: ;; Patch\n\t.word\t");
	DumpFunc(m_iNoteLookupTableN163);

	period_file.WriteString(".endif\n\n");
	period_file.WriteString("; VRC7\n");
	period_file.WriteString(".if .defined(USE_VRC7)\n");
	period_file.WriteString("; Fnum table, multiplied by 4 for higher resolution\n");
	period_file.WriteString(".define ft_vrc7_table ");

	for (int i = 0; i <= NOTE_RANGE; ++i) {		// // // include last item for linear pitch code optimization
		CString str;
		if (i == NOTE_RANGE)
			str.Format("$%04X\n\n", m_iNoteLookupTableVRC7[0] << 3);
		else
			str.Format("$%04X, ", m_iNoteLookupTableVRC7[i] << 2);
		period_file.WriteString(str);
	}

	period_file.WriteString("ft_note_table_vrc7_l: ;; Patch\n");
	period_file.WriteString("\t.lobytes ft_vrc7_table\n");
	period_file.WriteString("ft_note_table_vrc7_h:\n");
	period_file.WriteString("\t.hibytes ft_vrc7_table\n");
	period_file.WriteString(".endif\n");

	period_file.Close();

#endif

	// // // Setup note tables
	for (int i = 0; i < CHANNELS; ++i) {
		if (!m_pChannels[i]) continue;
		const unsigned int *Table = nullptr;
		switch (m_pTrackerChannels[i]->GetID()) {
		case CHANID_SQUARE1: case CHANID_SQUARE2: case CHANID_TRIANGLE:
			Table = Machine == PAL ? m_iNoteLookupTablePAL : m_iNoteLookupTableNTSC; break;
		case CHANID_VRC6_PULSE1: case CHANID_VRC6_PULSE2:
		case CHANID_MMC5_SQUARE1: case CHANID_MMC5_SQUARE2:
			Table = m_iNoteLookupTableNTSC; break;
		case CHANID_VRC6_SAWTOOTH:
			Table = m_iNoteLookupTableSaw; break;
		case CHANID_VRC7_CH1: case CHANID_VRC7_CH2: case CHANID_VRC7_CH3:
		case CHANID_VRC7_CH4: case CHANID_VRC7_CH5: case CHANID_VRC7_CH6:
			Table = m_iNoteLookupTableVRC7; break;
		case CHANID_FDS:
			Table = m_iNoteLookupTableFDS; break;
		case CHANID_N163_CH1: case CHANID_N163_CH2: case CHANID_N163_CH3: case CHANID_N163_CH4:
		case CHANID_N163_CH5: case CHANID_N163_CH6: case CHANID_N163_CH7: case CHANID_N163_CH8:
			Table = m_iNoteLookupTableN163; break;
		case CHANID_S5B_CH1: case CHANID_S5B_CH2: case CHANID_S5B_CH3:
			Table = m_iNoteLookupTableS5B; break;
		default: continue;
		}
		m_pChannels[i]->SetNoteTable(Table);
	}

	for (int i = 0; i < CHANNELS; ++i) {
		if (m_pChannels[i]) {
			m_pChannels[i]->SetVibratoStyle(pDocument->GetVibratoStyle());		// // //
			m_pChannels[i]->SetLinearPitch(pDocument->GetLinearPitch());
		}
		if (auto pChan = dynamic_cast<CChannelHandlerN163*>(m_pChannels[i]))
			pChan->SetChannelCount(pDocument->GetNamcoChannels());
	}

	m_iSpeedSplitPoint = pDocument->GetSpeedSplitPoint();

	CSettings* pSettings = theApp.GetSettings();

	// Set survey mix level object. Will be used by CCompiler for mixe chunk.
	SurveyMixLevels.at(CHIP_LEVEL_APU1) = static_cast<int16_t>(pSettings->ChipLevels.iSurveyMixAPU1);
	SurveyMixLevels.at(CHIP_LEVEL_APU2) = static_cast<int16_t>(pSettings->ChipLevels.iSurveyMixAPU2);
	SurveyMixLevels.at(CHIP_LEVEL_VRC6) = static_cast<int16_t>(pSettings->ChipLevels.iSurveyMixVRC6);
	SurveyMixLevels.at(CHIP_LEVEL_VRC7) = static_cast<int16_t>(pSettings->ChipLevels.iSurveyMixVRC7);
	SurveyMixLevels.at(CHIP_LEVEL_FDS) = static_cast<int16_t>(pSettings->ChipLevels.iSurveyMixFDS);
	SurveyMixLevels.at(CHIP_LEVEL_MMC5) = static_cast<int16_t>(pSettings->ChipLevels.iSurveyMixMMC5);
	SurveyMixLevels.at(CHIP_LEVEL_N163) = static_cast<int16_t>(pSettings->ChipLevels.iSurveyMixN163);
	SurveyMixLevels.at(CHIP_LEVEL_S5B) = static_cast<int16_t>(pSettings->ChipLevels.iSurveyMixS5B);

	bool refreshsettings = false;

	for (int i = 0; i < 8; i++)
		refreshsettings |= DeviceMixOffset[i] != pDocument->GetLevelOffset(i);

	refreshsettings |= UseSurveyMix != pDocument->GetSurveyMixCheck();

	int PatchNum = pSettings->Emulation.iVRC7Patch;

	refreshsettings |= OPLLDefaultPatchSet != PatchNum;

	if (UseExtOPLL)
		for (int i = 0; i < 19; i++) {
			for (int j = 0; j < 8; j++)
				refreshsettings |= OPLLHardwarePatchBytes.at((8 * i) + j) != pDocument->GetOPLLPatchByte((8 * i) + j);
			refreshsettings |= OPLLHardwarePatchNames.at(i) != pDocument->GetOPLLPatchName(i);
		}
	else
		for (int i = 0; i < 19; ++i) {
			for (int j = 0; j < 8; ++j)
				refreshsettings |= OPLLHardwarePatchBytes.at((8 * i) + j) != CAPU::OPLL_DEFAULT_PATCHES[OPLLDefaultPatchSet][(8 * i) + j];
			// Set OPLL patch names
			if (OPLLDefaultPatchSet <= 6)
				refreshsettings |= OPLLHardwarePatchNames.at(i) != CAPU::OPLL_PATCHNAME_VRC7[i];
			else if (OPLLDefaultPatchSet == 7)
				refreshsettings |= OPLLHardwarePatchNames.at(i) != CAPU::OPLL_PATCHNAME_YM2413[i];
			else if (OPLLDefaultPatchSet == 8)
				refreshsettings |= OPLLHardwarePatchNames.at(i) != CAPU::OPLL_PATCHNAME_YMF281B[i];
		}

	refreshsettings |= UseExtOPLL != pDocument->GetExternalOPLLChipCheck();

	if (refreshsettings) {
		// Player thread calls OnLoadSettings() which calls ResetAudioDevice()
		// Why are GetCurrentThreadId and GetCurrentThread used interchangably?
		LoadSettings();
	}
}

void CSoundGen::GenerateVibratoTable(vibrato_t Type)
{
	for (int i = 0; i < 16; ++i) {	// depth
		for (int j = 0; j < 16; ++j) {	// phase
			int value = 0;
			double angle = (double(j) / 16.0) * (3.1415 / 2.0);

			if (Type == VIBRATO_NEW)
				value = int(sin(angle) * NEW_VIBRATO_DEPTH[i] /*+ 0.5f*/);
			else {
				value = (int)((double(j * OLD_VIBRATO_DEPTH[i]) / 16.0) + 1);
			}

			m_iVibratoTable[i * 16 + j] = value;
		}
	}

#ifdef WRITE_VIBRATO_FILE
	CStdioFile a("..\\nsf driver\\vibrato.s", CFile::modeWrite | CFile::modeCreate);
	a.WriteString("; Vibrato table (256 bytes)\n"
				  "ft_vibrato_table: ;; Patch\n");
	for (int i = 0; i < 16; i++) {	// depth
		a.WriteString("\t.byte ");
		for (int j = 0; j < 16; j++) {	// phase
			CString b;
			b.Format("$%02X%s", m_iVibratoTable[i * 16 + j], j < 15 ? ", " : "");
			a.WriteString(b);
		}
		a.WriteString("\n");
	}
	a.Close();
#endif
}

void CSoundGen::SetupVibratoTable(vibrato_t Type)
{
	GenerateVibratoTable(Type);
}

int CSoundGen::ReadVibratoTable(int index) const
{
	return m_iVibratoTable[index];
}

int CSoundGen::ReadPeriodTable(int Index, int Table) const		// // //
{
	switch (Table) {
	case CDetuneTable::DETUNE_NTSC: return m_iNoteLookupTableNTSC[Index]; break;
	case CDetuneTable::DETUNE_PAL:  return m_iNoteLookupTablePAL[Index]; break;
	case CDetuneTable::DETUNE_SAW:  return m_iNoteLookupTableSaw[Index]; break;
	case CDetuneTable::DETUNE_VRC7: return m_iNoteLookupTableVRC7[Index]; break;
	case CDetuneTable::DETUNE_FDS:  return m_iNoteLookupTableFDS[Index]; break;
	case CDetuneTable::DETUNE_N163: return m_iNoteLookupTableN163[Index]; break;
	case CDetuneTable::DETUNE_S5B:  return m_iNoteLookupTableS5B[Index]; break;
	default:
		AfxDebugBreak(); return m_iNoteLookupTableNTSC[Index];
	}
}

void CSoundGen::ApplyGlobalTempoState(stFullState *pState)
{
	if (pState->Tempo != -1)
		m_iTempo = pState->Tempo;
	if (pState->GroovePos >= 0) {
		m_iGroovePosition = pState->GroovePos;
		if (pState->Speed >= 0)
			m_iGrooveIndex = pState->Speed;
		if (m_pDocument->GetGroove(m_iGrooveIndex) != NULL)
			m_iSpeed = m_pDocument->GetGroove(m_iGrooveIndex)->GetEntry(m_iGroovePosition);
	}
	else {
		if (pState->Speed >= 0)
			m_iSpeed = pState->Speed;
		m_iGrooveIndex = -1;
	}
}

void CSoundGen::ResetAPU()
{

	// Reset the APU
	m_pAPU->Reset();

	// Enable all channels
	WriteRegister(0x4015, 0x0F);
	WriteRegister(0x4017, 0x00);

	// FDS
	WriteRegister(0x4023, 0x02);
	WriteRegister(0x4023, 0x83);

	// N163
	WriteRegister(0xE7FF, 0x00);

	// MMC5
	WriteRegister(0x5015, 0x03);

	m_pAPU->ClearSample();		// // //
}

void CSoundGen::AddCyclesUnlessEndOfFrame(int Count)
{

	// Add APU cycles
	Count = std::min(Count, m_iUpdateCycles - m_iConsumedCycles);
	m_iConsumedCycles += Count;
	m_pAPU->AddCycles(Count);
}

uint8_t CSoundGen::GetReg(int Chip, int Reg) const
{
	return m_pAPU->GetReg(Chip, Reg);
}

CRegisterState *CSoundGen::GetRegState(unsigned Chip, unsigned Reg) const		// // //
{
	return m_pAPU->GetRegState(Chip, Reg);
}

double CSoundGen::GetChannelFrequency(unsigned Chip, int Channel) const		// // //
{
	return m_pAPU->GetFreq(Chip, Channel);
}

int CSoundGen::GetFDSModCounter() const
{
	return m_pAPU->GetFDSModCounter();
}

void CSoundGen::MakeSilent()
{

	m_pAPU->Reset();
	m_pAPU->ClearSample();		// // //

	for (int i = 0; i < CHANNELS; ++i) {
		if (m_pChannels[i])
			m_pChannels[i]->ResetChannel();
		if (m_pTrackerChannels[i])
			m_pTrackerChannels[i]->Reset();
	}
}

void CSoundGen::ResetState()
{
	// Called when a new module is loaded
	m_iPlayTrack = 0;
}

void CSoundGen::SetupSpeed()
{
	if (m_iTempo) {		// // //
		m_iTempoDecrement = (m_iTempo * 24) / m_iSpeed;
		m_iTempoRemainder = (m_iTempo * 24) % m_iSpeed;
	}
	else {
		m_iTempoDecrement = 1;
		m_iTempoRemainder = 0;
	}
}

float CSoundGen::GetTempo() const
{
	float Tempo = static_cast<float>(m_iTempo);		// // //
	if (!m_iTempo) Tempo = static_cast<float>(2.5 * m_iFrameRate);

	float Speed;
	if (m_iGrooveIndex != -1) {
		if (m_pDocument->GetGroove(m_iGrooveIndex) == NULL)
			Speed = DEFAULT_SPEED;
		else Speed = m_pDocument->GetGroove(m_iGrooveIndex)->GetAverage();
	}
	else Speed = static_cast<float>(m_iSpeed);

	return !m_iSpeed ? 0 : float(Tempo * 6) / Speed;
}

void CSoundGen::LoadMachineSettings()		// // //
{
	// Setup machine-type and speed
	//
	// Machine = NTSC or PAL
	//
	// Rate = frame rate (0 means machine default)
	//

	ASSERT(m_pAPU != NULL);

	m_iMachineType = m_pDocument->GetMachine();		// // // 050B

	int BaseFreq	= (m_iMachineType == NTSC) ? CAPU::BASE_FREQ_NTSC  : CAPU::BASE_FREQ_PAL;
	int DefaultRate = (m_iMachineType == NTSC) ? CAPU::FRAME_RATE_NTSC : CAPU::FRAME_RATE_PAL;

	// Choose a default rate if not predefined
	int Rate = m_pDocument->GetEngineSpeed();		// // //
	if (Rate == 0)
		Rate = DefaultRate;

	// Number of cycles between each APU update
	m_iUpdateCycles = BaseFreq / Rate;

	m_pAPU->ChangeMachineRate(m_iMachineType == NTSC ? MACHINE_NTSC : MACHINE_PAL, Rate);		// // //
	m_pAPU->Reset();
	if (m_dSpeed != 1.0)
		SetPlaybackSpeed(m_dSpeed);	// rewamp: keep the playback speed

#ifdef WRITE_VOLUME_FILE
	CFile file("vol.txt", CFile::modeWrite | CFile::modeCreate);

	for (int i = 0; i < 16; i++) {
		for (int j = /*(i / 2)*/0; j < 8; j++) {
			int a = (i*(j*2)) / 15;
			int b = (i*(j*2+1)) / 15;
			if (i > 0 && j > 0 && a == 0) a = 1;
			if (j > 0 && i > 0 && b == 0) b = 1;
			unsigned char c = (a<<4) | b;
			CString st;
			st.Format("$%02X, ", c);
			file.Write(st, st.GetLength());
		}
		file.Write("\n", 1);
	}

	file.Close();
#endif /* WRITE_VOLUME_FILE */
}

stDPCMState CSoundGen::GetDPCMState() const
{
	stDPCMState State;

	if (m_pAPU == NULL) {
		State.DeltaCntr = 0;
		State.SamplePos = 0;
	}
	else {
		State.DeltaCntr = m_pAPU->GetDeltaCounter();
		State.SamplePos = m_pAPU->GetSamplePos();
	}

	return State;
}

int CSoundGen::GetChannelVolume(int Channel) const
{
	if (!m_pChannels[Channel])
		return 0;
	return m_pChannels[Channel]->GetChannelVolume();
}

void CSoundGen::PlayNote(int Channel, stChanNote *NoteData, int EffColumns)
{
	if (!NoteData)
		return;

	// Update the individual channel
	m_pChannels[Channel]->PlayNote(NoteData, EffColumns);
}

void CSoundGen::SetSkipRow(int Row)
{
	m_iSkipToRow = Row;
}

void CSoundGen::SetJumpPattern(int Pattern)
{
	m_iJumpToPattern = Pattern;
}

void CSoundGen::EvaluateGlobalEffects(stChanNote *NoteData, int EffColumns)
{
	// Handle global effects (effects that affects all channels)
	for (int i = 0; i < EffColumns; ++i) {

		unsigned char EffNum   = NoteData->EffNumber[i];
		unsigned char EffParam = NoteData->EffParam[i];

		switch (EffNum) {
			// Fxx: Sets speed to xx
			case EF_SPEED:
				if (!EffParam)
					++EffParam;
				if (m_iTempo && EffParam >= m_iSpeedSplitPoint)		// // //
					m_iTempo = EffParam;
				else {		// // //
					m_iSpeed = EffParam;
					m_iGrooveIndex = -1;
				}
				SetupSpeed();
				break;

			// Oxx: Sets groove to xx
			// currently does not support starting at arbitrary index of a groove
			case EF_GROOVE:		// // //
				if (m_pDocument->GetGroove(EffParam % MAX_GROOVE) == NULL) break;
				m_iGrooveIndex = EffParam % MAX_GROOVE;
				m_iSpeed = m_pDocument->GetGroove(m_iGrooveIndex)->GetEntry(0);
				m_iGroovePosition = 1;
				SetupSpeed();
				break;

			// Bxx: Jump to pattern xx
			case EF_JUMP:
				SetJumpPattern(EffParam);
				break;

			// Dxx: Skip to next track and start at row xx
			case EF_SKIP:
				SetSkipRow(EffParam);
				break;

			// Cxx: Halt playback
			case EF_HALT:
				m_bDoHalt = true;		// // //
				break;

			default: continue;		// // //
		}

		NoteData->EffNumber[i] = EF_NONE;
		NoteData->EffParam[i] = 0;
	}
}

void CSoundGen::PlayChannelNotes()
{
	// Read notes
	for (int i = 0; i < CHANNELS; ++i) {		// // //
		int Index = m_pTrackerChannels[i]->GetID();
		int Channel = m_pDocument->GetChannelIndex(m_pTrackerChannels[Index]->GetID());
		if (Channel == -1) continue;


		// Check if new note data has been queued for playing
		if (m_pTrackerChannels[Index]->NewNoteData()) {
			stChanNote Note = m_pTrackerChannels[Index]->GetNote();
			PlayNote(Index, &Note, m_pDocument->GetEffColumns(m_iPlayTrack, Channel) + 1);
		}

		// Pitch wheel
		int Pitch = m_pTrackerChannels[Index]->GetPitch();
		m_pChannels[Index]->SetPitch(Pitch);

		// Update volume meters
		m_pTrackerChannels[Index]->SetVolumeMeter(m_pAPU->GetVol(m_pTrackerChannels[Index]->GetID()));
	}

	// Instrument sequence visualization
	// // //
}

void CSoundGen::UpdatePlayer()
{
	// Update player state

	if (m_bUpdateRow && !m_bHaltRequest)
		CheckControl();

	if (m_bPlaying) {
		if (m_iTempoAccum <= 0) {
			int TicksPerSec = m_pDocument->GetFrameRate();
			m_iTempoAccum += (m_iTempo ? 60 * TicksPerSec : m_iSpeed) - m_iTempoRemainder;		// // //
		}
		m_iTempoAccum -= m_iTempoDecrement;
	}
}

void CSoundGen::UpdateChannels()
{
	// Update channels
	for (int i = 0; i < CHANNELS; ++i) {
		if (m_pChannels[i] != NULL) {
			if (m_bHaltRequest)
				m_pChannels[i]->ResetChannel();
			else
				m_pChannels[i]->ProcessChannel();
		}
	}
}

void CSoundGen::UpdateAPU()
{
	// Write to APU registers
	// Copy wave changed flag
	m_bInternalWaveChanged = m_bWaveChanged;
	m_bWaveChanged = false;

	auto UpdateAPUImpl = [&]() {
		unsigned int PrevChip = SNDCHIP_NONE;		// // // 050B
		for (int i = 0; i < CHANNELS; ++i) {
			if (m_pChannels[i] != NULL) {
				m_pChannels[i]->RefreshChannel();
				m_pChannels[i]->FinishTick();		// // //
				unsigned int Chip = m_pTrackerChannels[i]->GetChip();
				if (m_pDocument->ExpansionEnabled(Chip)) {
					int Delay = (Chip == PrevChip) ? 150 : 250;

					AddCyclesUnlessEndOfFrame(Delay);
					m_pAPU->Process();

					PrevChip = Chip;
				}
			}
		}
#ifdef WRITE_VGM		// // //
		if (m_bPlaying)
			m_iRegisterStream.push(0x62);		// // //
#endif

		// Finish the audio frame
		if (m_iConsumedCycles > m_iUpdateCycles) {
			throw std::runtime_error("overflowed vblank!");
		}

		m_pAPU->AddCycles(m_iUpdateCycles - m_iConsumedCycles);
		m_pAPU->Process();
	};

	UpdateAPUImpl();	// rewamp: one thread, no APU lock

	m_iConsumedCycles = 0;

#ifdef LOGGING
	if (m_bPlaying)
		m_pAPU->Log();
#endif
}

void CSoundGen::WaveChanged()
{
	// Call when FDS or N163 wave is altered from the instrument editor
	m_bWaveChanged = true;
}

bool CSoundGen::HasWaveChanged() const
{
	return m_bInternalWaveChanged;
}

void CSoundGen::ReadPatternRow()
{
	const int Channels = m_pDocument->GetChannelCount();
	stChanNote NoteData;

	for (int i = 0; i < Channels; ++i) {
		if (PlayerGetNote(m_iPlayTrack, m_iPlayFrame, i, m_iPlayRow, NoteData))
			QueueNote(i, NoteData, NOTE_PRIO_1);
	}
	if (m_bDoHalt) {		// // //
		m_bHaltRequest = true;
	}
}

void CSoundGen::PlayerStepRow()
{
	const int PatternLen = m_pDocument->GetPatternLength(m_iPlayTrack);

	if (++m_iPlayRow >= PatternLen) {
		m_iPlayRow = 0;
		if (!m_bPlayLooping)
			PlayerStepFrame();
	}

	++m_iRowsPlayed;		// // //

	m_bDirty = true;
}

void CSoundGen::PlayerStepFrame()
{
	const int Frames = m_pDocument->GetFrameCount(m_iPlayTrack);

	m_bFramePlayed[m_iPlayFrame] = true;

	if (m_iQueuedFrame == -1) {
		if (++m_iPlayFrame >= Frames)
			m_iPlayFrame = 0;
	}
	else {
		m_iPlayFrame = m_iQueuedFrame;
		m_iQueuedFrame = -1;
	}

	MarkFramePlayed();	// rewamp: loop detection
	++m_iFramesPlayed;

	m_bDirty = true;
}

void CSoundGen::PlayerJumpTo(int Frame)
{
	const int Frames = m_pDocument->GetFrameCount(m_iPlayTrack);

	m_bFramePlayed[m_iPlayFrame] = true;

	m_iPlayFrame = Frame;

	if (m_iPlayFrame >= Frames)
		m_iPlayFrame = Frames - 1;

	m_iPlayRow = 0;

	MarkFramePlayed();	// rewamp: loop detection
	++m_iFramesPlayed;
	++m_iRowsPlayed;		// // //

	m_bDirty = true;
}

void CSoundGen::PlayerSkipTo(int Row)
{
	const int Frames = m_pDocument->GetFrameCount(m_iPlayTrack);
	const int Rows = m_pDocument->GetPatternLength(m_iPlayTrack);

	m_bFramePlayed[m_iPlayFrame] = true;

	if (++m_iPlayFrame >= Frames)
		m_iPlayFrame = 0;

	m_iPlayRow = Row;

	if (m_iPlayRow >= Rows)
		m_iPlayRow = Rows - 1;

	MarkFramePlayed();	// rewamp: loop detection
	++m_iFramesPlayed;
	++m_iRowsPlayed;		// // //

	m_bDirty = true;
}

void CSoundGen::ForceReloadInstrument(int Channel)		// // //
{
	if (m_pDocument == NULL)
		return;
	m_pChannels[m_pDocument->GetChannel(Channel)->GetID()]->ForceReloadInstrument();
}

int	CSoundGen::GetPlayerRow() const
{
	return m_iPlayRow;
}

int CSoundGen::GetPlayerFrame() const
{
	return m_iPlayFrame;
}

int CSoundGen::GetPlayerTrack() const
{
	return m_iPlayTrack;
}

int CSoundGen::GetPlayerTicks() const
{
	return m_iPlayTicks;
}

void CSoundGen::WriteRegister(uint16_t Reg, uint8_t Value)
{
#ifdef WRITE_VGM		// // //
	static int S5B_Port = 0; // TODO: elevate to full object status
	if (Reg >= 0x4000U && Reg <= 0x401FU) {
		m_iRegisterStream.push(0xB4);
		m_iRegisterStream.push(Reg & 0x1F);
		m_iRegisterStream.push(Value);
	}

	else if (Reg >= 0x4040U && Reg <= 0x407FU) {
		m_iRegisterStream.push(0xB4);
		m_iRegisterStream.push(Reg & 0x7F);
		m_iRegisterStream.push(Value);
	}
	else if (Reg >= 0x4080U && Reg <= 0x409EU) {
		m_iRegisterStream.push(0xB4);
		m_iRegisterStream.push((Reg & 0x1F) | 0x20);
		m_iRegisterStream.push(Value);
	}
	else if (Reg == 0x4023U) {
		m_iRegisterStream.push(0xB4);
		m_iRegisterStream.push(0x3F);
		m_iRegisterStream.push(Value);
	}

	else if (Reg == 0xC000)
		S5B_Port = Value;
	else if (Reg == 0xE000) {
		m_iRegisterStream.push(0xA0);
		m_iRegisterStream.push(S5B_Port);
		m_iRegisterStream.push(Value);
	}
#endif
}

CFTMComponentInterface *CSoundGen::GetDocumentInterface() const
{
	return static_cast<CFTMComponentInterface*>(m_pDocument);
}

void CSoundGen::SetSequencePlayPos(const CSequence *pSequence, int Pos)
{
	if (pSequence == m_pSequencePlayPos) {
		m_iSequencePlayPos = Pos;
		m_iSequenceTimeout = 5;
	}
}

int CSoundGen::GetSequencePlayPos(const CSequence *pSequence)
{
	if (m_pSequencePlayPos != pSequence)
		m_iSequencePlayPos = -1;

	if (m_iSequenceTimeout == 0)
		m_iSequencePlayPos = -1;
	else
		--m_iSequenceTimeout;

	int Ret = m_iSequencePlayPos;
	m_pSequencePlayPos = pSequence;
	return Ret;
}

void CSoundGen::ApplyGlobalState()		// // //
{
	int Frame = GetPlayerFrame();	// rewamp: no editor cursor
	int Row = GetPlayerRow();
	if (stFullState *State = m_pDocument->RetrieveSoundState(GetPlayerTrack(), Frame, Row, -1)) {
		ApplyGlobalTempoState(State);
		SetupSpeed();
		m_iLastHighlight = m_pDocument->GetHighlightAt(GetPlayerTrack(), Frame, Row).First;

		for (int i = 0; i < m_pDocument->GetChannelCount(); i++) {
			for (int j = 0; j < sizeof(m_pTrackerChannels) / sizeof(CTrackerChannel*); ++j)		// // // pick this out later
				if (m_pChannels[j] && m_pTrackerChannels[j]->GetID() == State->State[i].ChannelIndex) {
					m_pChannels[j]->ApplyChannelState(&State->State[i]); break;
				}
		}

		delete State;
	}
}

void CSoundGen::ResetTempo()
{
	ASSERT(m_pDocument != NULL);

	if (!m_pDocument)
		return;

	m_iSpeed = m_pDocument->GetSongSpeed(m_iPlayTrack);
	m_iTempo = m_pDocument->GetSongTempo(m_iPlayTrack);
	m_iLastHighlight = m_pDocument->GetHighlight().First;		// // //

	m_iTempoAccum = 0;

	if (theApp.GetSettings()->General.bRetrieveChanState) {		// !! !!
		// Calling on ApplyGlobalState() causes crackly audio on FDS
		// May have something to do with conflicting stFullState pointers? haven't investigated
		// So we do a reduced version here where we don't update the channel handlers.
		int Frame = GetPlayerFrame();	// rewamp: no editor cursor
		int Row = GetPlayerRow();
		if (stFullState *State = m_pDocument->RetrieveSoundState(GetPlayerTrack(), Frame, Row, -1)) {
			ApplyGlobalTempoState(State);
			// Set m_iSpeed to avoid division by zero in SetupSpeed()
			if (m_pDocument->GetSongGroove(m_iPlayTrack) && m_pDocument->GetGroove(m_iSpeed) == NULL)
				m_iSpeed = DEFAULT_SPEED;
			m_iLastHighlight = m_pDocument->GetHighlightAt(GetPlayerTrack(), Frame, Row).First;
			delete State;
		}
	}
	else {
		// Legacy behavior
		if (m_pDocument->GetSongGroove(m_iPlayTrack) && m_pDocument->GetGroove(m_iSpeed) != NULL) {		// // //
			m_iGrooveIndex = m_iSpeed;
			m_iGroovePosition = 0;
			if (m_pDocument->GetGroove(m_iGrooveIndex) != NULL)
				m_iSpeed = m_pDocument->GetGroove(m_iGrooveIndex)->GetEntry(m_iGroovePosition);
		}
		else {
			m_iGrooveIndex = -1;
			if (m_pDocument->GetSongGroove(m_iPlayTrack))
				m_iSpeed = DEFAULT_SPEED;
		}
	}
	SetupSpeed();

	m_bUpdateRow = false;
}

void CSoundGen::RunFrame()
{
	ASSERT(m_pDocument != NULL);


	if (IsPlaying()) {

		++m_iPlayTicks;


		++m_iRowTickCount;		// // // 050B
		m_iStepRows = 0;

		// Fetch next row
		if (m_iTempoAccum <= 0) {
			// Enable this to skip rows on high tempos
//			while (m_iTempoAccum <= 0)  {
			if (m_iGrooveIndex != -1 && m_pDocument->GetGroove(m_iGrooveIndex) != NULL) {		// // //
				m_iSpeed = m_pDocument->GetGroove(m_iGrooveIndex)->GetEntry(m_iGroovePosition);
				SetupSpeed();
				m_iGroovePosition++;
			}
				m_iStepRows++;
//			}
			m_bUpdateRow = true;
			ReadPatternRow();

			if (auto pMark = m_pDocument->GetBookmarkAt(m_iPlayTrack, m_iPlayFrame, m_iPlayRow))		// // //
				if (pMark->m_Highlight.First != -1)
					m_iLastHighlight = pMark->m_Highlight.First;

			// // // 050B
			m_fBPMCacheValue[m_iBPMCachePosition] = GetTempo();		// // // 050B
			m_iBPMCacheTicks[m_iBPMCachePosition] = m_iRowTickCount;
			m_iRowTickCount = 0;
			++m_iBPMCachePosition %= AVERAGE_BPM_SIZE;
		}
		else {
			m_bUpdateRow = false;
		}
	}
}

void CSoundGen::CheckControl()
{
	// This function takes care of jumping and skipping

	if (IsPlaying()) {
		if (m_bDoHalt) {		// // //
			++m_iRowsPlayed;
		}
		else if (m_bPlayLooping) {
			if (m_iJumpToPattern != -1 || m_iSkipToRow != -1)
				m_iPlayRow = 0;
			else
				while (m_iStepRows--)
					PlayerStepRow();
		}
		else {
			// Jump
			if (m_iJumpToPattern != -1)
				PlayerJumpTo(m_iJumpToPattern);
			// Skip
			else if (m_iSkipToRow != -1)
				PlayerSkipTo(m_iSkipToRow);
			// or just move on
			else
				while (m_iStepRows--)
					PlayerStepRow();
		}

		m_iJumpToPattern = -1;
		m_iSkipToRow = -1;
	}

	m_bDirty = false;	// rewamp: no view to tell
}

void CSoundGen::BeginPlayer(play_mode_t Mode, int Track)
{
	ASSERT(m_pDocument != NULL);

	if (!m_pDocument || !m_pDocument->IsFileLoaded())	// rewamp: no sound stream
		return;

	// rewamp: only "from the start of the song" exists without an editor.
	m_bPlayLooping = false;
	m_iPlayFrame = 0;
	m_iPlayRow = 0;
	m_iLoopCount = 0;

	m_bPlaying			= true;
	m_bHaltRequest      = false;
	m_bDoHalt			= false;		// // //
	m_iPlayTicks		= 0;
	m_iFramesPlayed		= 0;
	m_iRowsPlayed		= 0;		// // //
	m_iJumpToPattern	= -1;
	m_iSkipToRow		= -1;
	m_bUpdateRow		= true;
	m_iPlayMode			= Mode;
	m_bDirty			= true;
	m_iPlayTrack		= Track;

	memset(m_bFramePlayed, false, sizeof(bool) * MAX_FRAMES);

#ifdef WRITE_VGM		// // //
	std::queue<int>().swap(m_iRegisterStream);
#endif

	{		// // // 050B
		m_iRowTickCount = 0;

		float Tempo = GetTempo();
		for (auto &x : m_fBPMCacheValue)
			x = Tempo;
		for (auto &x : m_iBPMCacheTicks)
			x = 1;
	}

	ResetTempo();
	ResetAPU();

	MakeSilent();


	if (theApp.GetSettings()->General.bRetrieveChanState)		// // //
		ApplyGlobalState();

}

void CSoundGen::HaltPlayer()
{

	// Move player to non-playing state
	m_bPlaying = false;
	m_bHaltRequest = false;
	m_bDoHalt = false;		// // //

	MakeSilent();

	m_pAPU->ClearSample();		// // //
/*
	for (int i = 0; i < CHANNELS; ++i) {
		if (m_pChannels[i] != NULL) {
			m_pChannels[i]->ResetChannel();
		}
	}
*/


#ifdef WRITE_VGM		// // //
	CFile vgm("test.vgm", CFile::modeCreate | CFile::modeWrite | CFile::typeBinary);
	int c = 0;
	for (int i = 0; i < 0x100; ++i)
		vgm.Write(&c, 1);
	int Delay = 0;
	int DelayTotal = 0;
	const long long VGM_SAMPLE_RATE = 44100;

	while (!m_iRegisterStream.empty()) { // TODO: move this to a separate thread
		int Val = m_iRegisterStream.front();
		m_iRegisterStream.pop();
		if (Val == 0x62) {
			++Delay;
			++DelayTotal;
		}
		else {
			if (Delay) {
				int Samples = static_cast<int>(VGM_SAMPLE_RATE * Delay / m_iFrameRate);
				while (Samples > 0xFFFF) {
					Samples -= 0xFFFF;
					c = 0xFFFF61;
					vgm.Write(&c, 3);
				}
				if (Samples == static_cast<int>(VGM_SAMPLE_RATE / CAPU::FRAME_RATE_NTSC)) { // 735
					c = 0x62;
					vgm.Write(&c, 1);
				}
				else if (Samples == static_cast<int>(VGM_SAMPLE_RATE / CAPU::FRAME_RATE_PAL)) { // 882
					c = 0x63;
					vgm.Write(&c, 1);
				}
				else {
					c = 0x61 | (Samples << 8);
					vgm.Write(&c, 3);
				}
				Delay = 0;
			}
			vgm.Write(&Val, 1);
			Val = m_iRegisterStream.front();
			m_iRegisterStream.pop();
			vgm.Write(&Val, 1);
			Val = m_iRegisterStream.front();
			m_iRegisterStream.pop();
			vgm.Write(&Val, 1);
		}
	}
	c = 0x66;
	vgm.Write(&c, 1);

	vgm.Seek(0, CFile::begin);
	char Header[256] = {'V', 'g', 'm', ' '};
	*reinterpret_cast<int*>(Header + 0x04) = static_cast<int>(vgm.GetLength()) - 4;
	*reinterpret_cast<int*>(Header + 0x08) = 0x161;
	*reinterpret_cast<int*>(Header + 0x18) = static_cast<int>(VGM_SAMPLE_RATE * DelayTotal / m_iFrameRate);
	*reinterpret_cast<int*>(Header + 0x24) = m_iFrameRate;
	*reinterpret_cast<int*>(Header + 0x34) = 0xCC;
	*reinterpret_cast<int*>(Header + 0x84) = CAPU::BASE_FREQ_NTSC;
	if (m_pDocument) { // TODO: do this in BeginPlayer
		if (m_pDocument->ExpansionEnabled(SNDCHIP_FDS))
			*reinterpret_cast<int*>(Header + 0x84) |= 0x80000000;
		if (m_pDocument->ExpansionEnabled(SNDCHIP_S5B)) {
			*reinterpret_cast<int*>(Header + 0x74) = CAPU::BASE_FREQ_NTSC / 2;
			*reinterpret_cast<int*>(Header + 0x78) = 0x0110;
		}
	}

	vgm.Write(Header, 256);
	vgm.Close();
#endif
}

void CSoundGen::QueueNote(int Channel, stChanNote &NoteData, note_prio_t Priority) const
{
	if (m_pDocument == NULL)
		return;

	// Queue a note for play
	m_pDocument->GetChannel(Channel)->SetNote(NoteData, Priority);
}

void CSoundGen::AssignDocument(CFamiTrackerDoc *pDoc)
{

	// Ignore all but the first document (as new documents are used to import files)
	if (m_pDocument != NULL)
		return;

	// Assigns a document to this object
	m_pDocument = pDoc;

	// Setup all channels
	for (int i = 0; i < CHANNELS; ++i) {
		if (m_pChannels[i])
			m_pChannels[i]->InitChannel(m_pAPU, m_iVibratoTable, this);
	}
	DocumentPropertiesChanged(pDoc);		// // //
}

void CSoundGen::AssignChannel(CTrackerChannel *pTrackerChannel)		// // //
{
	static CChannelFactory F {}; // test
	chan_id_t ID = pTrackerChannel->GetID();

	CChannelHandler *pRenderer = F.Produce(ID);
	if (pRenderer)
		pRenderer->SetChannelID(ID);

	// rewamp: a member, not a function static — a static only allowed one
	// generator per process, and the player makes one per song.
	m_pTrackerChannels[m_iChannelPos] = pTrackerChannel;
	m_pChannels[m_iChannelPos++] = pRenderer;
}

