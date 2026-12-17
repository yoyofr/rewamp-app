// rewamp: headless Settings — the editor's registry-backed CSettings reduced
// to a plain struct with Dn-FamiTracker's defaults (Settings.cpp). Only the
// playback core reads it; nothing is saved.
#pragma once
#include "stdafx.h"

enum EDIT_STYLES {		// // // renamed
	EDIT_STYLE_FT2 = 0,		// FT2
	EDIT_STYLE_MPT = 1,		// ModPlug
	EDIT_STYLE_IT = 2,		// IT
	EDIT_STYLE_FT2_JP = 3,	// FT2-JP106
};

enum module_error_level_t {		// // //
	MODULE_ERROR_NONE,		/*!< No error checking at all (warning) */
	MODULE_ERROR_DEFAULT,	/*!< Usual error checking */
	MODULE_ERROR_STRICT,	/*!< Extra validation for some values */
	MODULE_ERROR_MAX = MODULE_ERROR_STRICT,
};

enum WIN_STATES {
	STATE_NORMAL,
	STATE_MAXIMIZED
};

enum PATHS {
	PATH_FTM,
	PATH_FTI,
	PATH_DMC,
	PATH_WAV_IMPORT,
	PATH_COUNT,

	PATH_NSF = PATH_FTM,
	PATH_EXPORT = PATH_FTM
};

// // !! VRC7 hardware patches
enum VRC7_PATCH {
	PATCH_NUKE = 0,		// OPLL_VRC7_TONE
	PATCH_RW = 1,		// OPLL_VRC7_RW_TONE
	PATCH_FT36 = 2,		// OPLL_VRC7_FT36_TONE
	PATCH_FT35 = 3,		// OPLL_VRC7_FT35_TONE
	PATCH_MO = 4,		// OPLL_VRC7_MO_TONE
	PATCH_KT2 = 5,		// OPLL_VRC7_KT2_TONE
	PATCH_KT1 = 6,		// OPLL_VRC7_KT1_TONE
	PATCH_2413 = 7,		// OPLL_2413_TONE
	PATCH_281B = 8		// OPLL_281B_TONE
};


class CSettings {
public:
	static CSettings &Instance() { static CSettings s; return s; }
	void SetPath(CString, unsigned int) {}
	CString GetPath(unsigned int) const { return CString(); }
	void DefaultSettings() {}

	struct {
		bool bWrapCursor = true, bWrapFrames = true, bFreeCursorEdit = false, bWavePreview = true,
		     bKeyRepeat = true, bRowInHex = true, bFramePreview = true;
		int  iEditStyle = EDIT_STYLE_FT2;
		bool bNoDPCMReset = false, bNoStepMove = false;
		int  iPageStepSize = 4;
		bool bPullUpDelete = false, bBackups = false, bSingleInstance = false, bPreviewFullRow = false,
		     bDblClickSelect = false, bWrapPatternValue = false, bCutVolume = false, bFDSOldVolume = false,
		     bRetrieveChanState = true, bOverflowPaste = false, bShowSkippedRows = false,
		     bHexKeypad = false, bMultiFrameSel = false, bCheckVersion = false;
	} General;
	struct { int iLowRefreshRate = 0; int iMaxChannelView = 0; bool bPreciseRegPitch = true; } GUI;
	struct { int iErrorLevel = MODULE_ERROR_DEFAULT; } Version;
	struct {
		int iDevice = 0, iSampleRate = 44100, iBufferLength = 40, iBassFilter = 30,
		    iTrebleFilter = 12000, iTrebleDamping = 24, iMixVolume = 100;
	} Sound;
	struct { bool bAverageBPM = false, bRegisterState = false; } Display;
	bool FollowMode = true;
	bool MeterDecayRate = false;
	struct {
		int iLevelAPU1 = 0, iLevelAPU2 = 0, iLevelVRC6 = 0, iLevelVRC7 = 0, iLevelFDS = 0,
		    iLevelMMC5 = 0, iLevelN163 = 0, iLevelS5B = 0;
		int iSurveyMixAPU1 = 0, iSurveyMixAPU2 = -20, iSurveyMixVRC6 = 0, iSurveyMixVRC7 = 1340,
		    iSurveyMixFDS = 690, iSurveyMixMMC5 = 0, iSurveyMixN163 = 1540, iSurveyMixS5B = -250;
	} ChipLevels;
	struct {
		int  iFDSLowpass = 2000;
		bool bNamcoMixing = true;
		int  iN163Lowpass = 12000;
		int  iVRC7Patch = PATCH_NUKE;
	} Emulation;
};
