// rewamp: the headless application object (see FamiTracker.h).
#include "stdafx.h"
#include "FamiTracker.h"
#include "Settings.h"
#include "Instrument.h"
#include "TrackerChannel.h"
#include "ChannelMap.h"

CFamiTrackerApp theApp;

CSettings *CFamiTrackerApp::GetSettings() const
{
	return &CSettings::Instance();
}

CChannelMap *CFamiTrackerApp::GetChannelMap() const
{
	static CChannelMap map;
	return &map;
}

void CFamiTrackerApp::DisplayMessage(LPCTSTR lpszText, UINT, UINT)
{
	fprintf(stderr, "[dnft] %s\n", lpszText ? lpszText : "");
}

void CFamiTrackerApp::DisplayMessage(UINT nIDPrompt, UINT, UINT)
{
	fprintf(stderr, "[dnft] error %u\n", nIDPrompt);
}

// The instruments' NSF compilers name their chunks with these labels
// (ChunkRenderText.cpp, the NSF exporter, is not built).
#include "Chunk.h"
#include "ChunkRenderText.h"
const char CChunkRenderText::LABEL_WAVES[]    = "ft_waves_%i";
const char CChunkRenderText::LABEL_SEQ_2A03[] = "ft_seq_2a03_%i";
const char CChunkRenderText::LABEL_SEQ_VRC6[] = "ft_seq_vrc6_%i";
const char CChunkRenderText::LABEL_SEQ_FDS[]  = "ft_seq_fds_%i";
const char CChunkRenderText::LABEL_SEQ_N163[] = "ft_seq_n163_%i";
const char CChunkRenderText::LABEL_SEQ_S5B[]  = "ft_seq_s5b_%i";
