/* rewamp_dnft_rename.h — rewamp: Dn-FamiTracker vendors copies of libraries
 * that other engines of the same binary vendor too, at other versions:
 * nsfplay's sound devices (namespace xgm, also in libnsfplay), blargg's
 * Blip_Buffer (also in libgme) and Okazaki's emu2413 / emu2149 (also in
 * libkss, libvgm, nez). Same names, different code: without renaming, the
 * linker keeps one of each and the other engine runs the wrong one.
 * Included first by every Dn-FamiTracker translation unit (C and C++). */
#ifndef REWAMP_DNFT_RENAME_H
#define REWAMP_DNFT_RENAME_H

#define xgm dnft_xgm

#define Blip_Buffer          dnft_Blip_Buffer
#define Blip_Reader          dnft_Blip_Reader
#define Blip_Synth           dnft_Blip_Synth
#define Blip_Synth_          dnft_Blip_Synth_
#define Blip_Synth_Fast_     dnft_Blip_Synth_Fast_
#define Silent_Blip_Buffer   dnft_Silent_Blip_Buffer
#define blip_eq_t            dnft_blip_eq_t

#define OPLL_calc               dnft_OPLL_calc
#define OPLL_calcStereo         dnft_OPLL_calcStereo
#define OPLL_copyPatch          dnft_OPLL_copyPatch
#define OPLL_delete             dnft_OPLL_delete
#define OPLL_dumpToPatch        dnft_OPLL_dumpToPatch
#define OPLL_forceRefresh       dnft_OPLL_forceRefresh
#define OPLL_getchanvol         dnft_OPLL_getchanvol
#define OPLL_getDefaultPatch    dnft_OPLL_getDefaultPatch
#define OPLL_new                dnft_OPLL_new
#define OPLL_patchToDump        dnft_OPLL_patchToDump
#define OPLL_RateConv_delete    dnft_OPLL_RateConv_delete
#define OPLL_RateConv_getData   dnft_OPLL_RateConv_getData
#define OPLL_RateConv_new       dnft_OPLL_RateConv_new
#define OPLL_RateConv_putData   dnft_OPLL_RateConv_putData
#define OPLL_RateConv_reset     dnft_OPLL_RateConv_reset
#define OPLL_reset              dnft_OPLL_reset
#define OPLL_resetPatch         dnft_OPLL_resetPatch
#define OPLL_setChipType        dnft_OPLL_setChipType
#define OPLL_setMask            dnft_OPLL_setMask
#define OPLL_setPan             dnft_OPLL_setPan
#define OPLL_setPanFine         dnft_OPLL_setPanFine
#define OPLL_setPatch           dnft_OPLL_setPatch
#define OPLL_setQuality         dnft_OPLL_setQuality
#define OPLL_setRate            dnft_OPLL_setRate
#define OPLL_toggleMask         dnft_OPLL_toggleMask
#define opll_volumes            dnft_opll_volumes
#define OPLL_writeIO            dnft_OPLL_writeIO
#define OPLL_writeReg           dnft_OPLL_writeReg
#define PSG_calc                dnft_PSG_calc
#define PSG_delete              dnft_PSG_delete
#define PSG_new                 dnft_PSG_new
#define PSG_readIO              dnft_PSG_readIO
#define PSG_readReg             dnft_PSG_readReg
#define PSG_reset               dnft_PSG_reset
#define PSG_setClock            dnft_PSG_setClock
#define PSG_setClockDivider     dnft_PSG_setClockDivider
#define PSG_setMask             dnft_PSG_setMask
#define PSG_setQuality          dnft_PSG_setQuality
#define PSG_setRate             dnft_PSG_setRate
#define PSG_setVolumeMode       dnft_PSG_setVolumeMode
#define PSG_toggleMask          dnft_PSG_toggleMask
#define PSG_writeIO             dnft_PSG_writeIO
#define PSG_writeReg            dnft_PSG_writeReg
#define PSG_tick                dnft_PSG_tick

#endif
