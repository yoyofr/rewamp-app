// rewamp: headless application object. The editor's CFamiTrackerApp (a
// CWinApp owning windows, MIDI, accelerators, the audio thread) reduced to
// what the playback core asks of `theApp`: the settings, the sound generator
// that is playing, and the channel map.
#pragma once

#include "stdafx.h"
#include "../resource.h"       // string ids of the messages below

class CSoundGen;
class CSettings;
class CChannelMap;

class CFamiTrackerApp {
public:
	CSettings   *GetSettings() const;
	CSoundGen   *GetSoundGenerator() const { return m_pSoundGenerator; }
	CSoundGen   *getSoundGenerator() const { return m_pSoundGenerator; }
	CChannelMap *GetChannelMap() const;
	bool         IsPlaying() const { return m_bPlaying; }
	void         StopPlayerAndWait() {}
	// Error reports of the module loader: logged (no message boxes here).
	void         DisplayMessage(LPCTSTR lpszText, UINT nType = 0, UINT nIDHelp = 0);
	void         DisplayMessage(UINT nIDPrompt, UINT nType = 0, UINT nIDHelp = 0);

	// Set by the player around a render (rewamp_plugin_dnft.cpp).
	CSoundGen *m_pSoundGenerator = nullptr;
	bool       m_bPlaying = false;
};

extern CFamiTrackerApp theApp;
