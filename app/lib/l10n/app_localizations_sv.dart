// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get navHome => 'Hem';

  @override
  String get navSearch => 'Sök';

  @override
  String get navLocal => 'Lokalt';

  @override
  String get settingsTabsOrderTitle => 'Flikarnas ordning';

  @override
  String get settingsTabsOrderSubtitle =>
      'Dra för att ordna. De fyra första visas i nedre fältet, resten under ”Mer”.';

  @override
  String get settingsTabsInBar => 'I fältet';

  @override
  String get settingsTabsInMore => 'Under ”Mer”';

  @override
  String get settingsLaunchTab => 'Flik vid start';

  @override
  String get settingsLaunchTabSubtitle => 'Vilken flik appen öppnas på';

  @override
  String get navLibrary => 'Bibliotek';

  @override
  String get noFileSelected => 'Ingen fil vald';

  @override
  String get openFile => 'Öppna fil';

  @override
  String get pickerLabelAudio => 'Ljud';

  @override
  String get formatNotSupported => 'Formatet stöds inte';

  @override
  String playbackFormatUnsupported(String file, String ext) {
    return 'Formatet stöds inte: $file (.$ext)';
  }

  @override
  String playbackFileMissing(String file) {
    return 'Finns inte på den här enheten: $file';
  }

  @override
  String playbackFileGone(String file) {
    return 'Filen finns inte längre på servern: $file';
  }

  @override
  String playbackTrackNotInArchive(String file) {
    return '$file finns inte i albumets arkiv — rippen listar filen men levererar den inte.';
  }

  @override
  String playbackSourceTimeout(String host) {
    return '$host svarade inte. Kontrollera anslutningen och försök igen.';
  }

  @override
  String get failedToLoadFile => 'Det gick inte att läsa in filen';

  @override
  String get libraryEmptyHint =>
      'Dina artister, album och spellistor\nvisas här.';

  @override
  String get libraryPlaylists => 'Spellistor';

  @override
  String get libraryArtists => 'Artister';

  @override
  String get libraryAlbums => 'Album';

  @override
  String get libraryTracks => 'Låtar';

  @override
  String get libraryFavorites => 'Favoriter';

  @override
  String get libraryFavoritesSubtitle =>
      'Automatisk spellista med dina favoritlåtar';

  @override
  String get libraryRecentlyAdded => 'Nyligen tillagt';

  @override
  String get libraryEmpty => 'Inget här ännu';

  @override
  String get libraryRemoved => 'Borttagen från biblioteket';

  @override
  String get searchHint => 'Sök…';

  @override
  String get searchTypePlaceholder => 'Skriv en titel, artist eller album…';

  @override
  String get searchNoResults => 'Inga resultat';

  @override
  String get searchDownloading => 'Laddar ner…';

  @override
  String searchError(String message) {
    return 'Fel: $message';
  }

  @override
  String get tabAll => 'Låtar';

  @override
  String get tabArtists => 'Artister';

  @override
  String get tabAlbums => 'Album';

  @override
  String get tabProductions => 'Produktioner';

  @override
  String get filterWithVideo => 'Med video';

  @override
  String get videoUnavailable => 'Videon är inte tillgänglig';

  @override
  String get noItems => 'Inga objekt';

  @override
  String get sortRelevance => 'Relevans';

  @override
  String get sortAZ => 'A–Z';

  @override
  String get recentlyPlayed => 'Nyligen spelat';

  @override
  String get noRecentTracks => 'Inga nyligen spelade låtar';

  @override
  String get playerSourceLocal => 'lokal';

  @override
  String get homePlayFiles => 'Spela filer';

  @override
  String get homePlayFolder => 'Spela en mapp';

  @override
  String get homeSectionsOrderTitle => 'Ordning på avsnitt';

  @override
  String get homeSectionsOrderSubtitle =>
      'Dra för att ordna startskärmen som du vill.';

  @override
  String get homeSectionsOrderReset => 'Standardordning';

  @override
  String get homeSectionsOrderSettings => 'Startskärmens avsnittsordning';

  @override
  String countTotal(int loaded, String total) {
    return '$loaded / $total resultat';
  }

  @override
  String countLoadingMore(int loaded) {
    return '$loaded inlästa…';
  }

  @override
  String countComplete(int loaded) {
    return '$loaded resultat';
  }

  @override
  String countScrollMore(int loaded) {
    return '$loaded inlästa — skrolla för fler';
  }

  @override
  String countNLoaded(int n) {
    return '$n inlästa';
  }

  @override
  String countFilesLoaded(int n) {
    return '$n fil(er)';
  }

  @override
  String get browseFilterByTitle => 'Filtrera efter titel…';

  @override
  String get browseNoSongs => 'Inga låtar tillgängliga';

  @override
  String get browseByFormat => 'Efter format';

  @override
  String get browseByFormatSubtitle => 'MOD, XM, S3M, IT…';

  @override
  String get browseFilterByFormat => 'Filtrera efter format…';

  @override
  String get browseByPlatform => 'Efter plattform';

  @override
  String get browseByPlatformSubtitle => 'NES, SNES, Mega Drive, PlayStation…';

  @override
  String get browsePlatformNameHint => 'Plattformsnamn…';

  @override
  String get browseByChip => 'Efter ljudchip';

  @override
  String get browseByChipSubtitle => 'YM2612, SPC700, APU…';

  @override
  String get browseChipHint => 't.ex. YM2612, SPC700…';

  @override
  String get browseOk => 'OK';

  @override
  String get browseByArtist => 'Efter artist';

  @override
  String get browseByArtistSubtitle => 'Bläddra bland kompositörerna';

  @override
  String get browseFilterByName => 'Filtrera efter namn…';

  @override
  String get browseNoArtistFound => 'Ingen artist hittades';

  @override
  String get browseNoArtistsAvailable => 'Inga artister tillgängliga';

  @override
  String get browseNoArtist => 'Inga artister';

  @override
  String get browseNoAlbum => 'Inga album';

  @override
  String get browseTopPacks => 'Top packs';

  @override
  String get browseTopPacksSubtitle => 'De högst rankade packen';

  @override
  String browseTopPacksLabel(String collection) {
    return 'Top packs — $collection';
  }

  @override
  String get browseLatestPacks => 'Senaste packen';

  @override
  String get browseLatestPacksSubtitle => 'De senaste tilläggen';

  @override
  String browseLatestPacksLabel(String collection) {
    return 'Senaste packen — $collection';
  }

  @override
  String get browseAllSongs => 'Alla låtar';

  @override
  String get browseAllSongsSubtitleAlpha => 'Bläddra i bokstavsordning';

  @override
  String get browseAlphabetical => 'I bokstavsordning';

  @override
  String browseAllLabel(String collection) {
    return 'Alla — $collection';
  }

  @override
  String get browseCollections => 'Samlingar';

  @override
  String browseFilesCount(String count) {
    return '$count filer';
  }

  @override
  String get browseIndexing => 'Indexering pågår';

  @override
  String browseFilterFacet(String name) {
    return 'Filtrera $name…';
  }

  @override
  String get browseAllYears => 'Alla år';

  @override
  String get browseAllYearsSubtitle => 'Alla låtar från partyt';

  @override
  String get browseNoCompo => 'Ingen compo indexerad för det här partyt.';

  @override
  String get browseOthers => 'Övriga';

  @override
  String browseCompoEntries(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bidrag — placering',
      one: '$n bidrag — placering',
    );
    return '$_temp0';
  }

  @override
  String get browsePlayPlaylist => 'Spela spellistan';

  @override
  String get browsePlayAllRanked => 'Spela alla (i placeringsordning)';

  @override
  String browsePlaylistTracksRanked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n låtar — placeringsordning',
      one: '$n låt — placeringsordning',
    );
    return '$_temp0';
  }

  @override
  String get browseByAlbums => 'Bläddra efter album';

  @override
  String get browsePlayAll => 'Spela alla';

  @override
  String get browseShuffle => 'Blanda';

  @override
  String get browseSearchInFolder => 'Sök i den här mappen…';

  @override
  String get browseFilterThisList => 'Filtrera listan…';

  @override
  String get browseSearchSubfolders => 'Sök i undermappar';

  @override
  String get browseEmptyFolder => 'Tom mapp';

  @override
  String browsePlaybackError(String message) {
    return 'Uppspelningen misslyckades: $message';
  }

  @override
  String browseTracksCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n låtar',
      one: '$n låt',
    );
    return '$_temp0';
  }

  @override
  String get browseViewMode => 'Visning';

  @override
  String get browseViewList => 'Lista';

  @override
  String get browseViewGrid => 'Rutnät';

  @override
  String get browseViewGridCompact => 'Kompakt rutnät';

  @override
  String get browseSearchAlbum => 'Sök efter ett album…';

  @override
  String get browseSearchArtist => 'Sök efter en artist…';

  @override
  String get browsePlayAlbum => 'Spela albumet';

  @override
  String get searchDownloadingAlbum => 'Laddar ner albumet…';

  @override
  String get searchCategoryChip => 'Chip';

  @override
  String get searchCategoryGroup => 'Grupper';

  @override
  String get artistRealName => 'Riktigt namn';

  @override
  String get artistAliases => 'Alias';

  @override
  String get artistBorn => 'Född';

  @override
  String get artistInterview => 'Intervju';

  @override
  String get audioOutput => 'Ljudutgång';

  @override
  String get audioOutputSystemDefault => 'Systemstandard';

  @override
  String get vizRangeAuto => 'Auto';

  @override
  String get contextNotes => 'Anteckningar';

  @override
  String get notePlacedBadge => 'Placerad i tävlingen';

  @override
  String groupMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count medlemmar',
      one: '$count medlem',
    );
    return '$_temp0';
  }

  @override
  String get groupViewSongs => 'Visa låtar';

  @override
  String artistModules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moduler',
      one: '$count modul',
    );
    return '$_temp0';
  }

  @override
  String get searchCategoryParty => 'Partyn';

  @override
  String get searchCategoryYear => 'År';

  @override
  String get searchCategoryOrigin => 'Ursprung';

  @override
  String get searchCategoryProduction => 'Produktion';

  @override
  String get searchCategoryProductionType => 'Prodtyper';

  @override
  String get searchCategoryPublisher => 'Utgivare';

  @override
  String get searchCategoryDeveloper => 'Utvecklare';

  @override
  String get searchCategoryArcadeBoard => 'Arkadkort';

  @override
  String get searchCategorySaga => 'Saga';

  @override
  String get searchCategoryGenre => 'Genre';

  @override
  String get searchViaArtist => 'via artist';

  @override
  String get searchViaAlbum => 'via ett album';

  @override
  String get searchViaSong => 'via en låt';

  @override
  String get searchSortPopular => 'Populärt';

  @override
  String get searchSortYear => 'År';

  @override
  String get searchSortRandom => 'Slumpmässigt';

  @override
  String get searchSortRating => 'Betyg';

  @override
  String statsTopPercent(int percent) {
    return 'Topp $percent %';
  }

  @override
  String ratingVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count röster',
      one: '$count röst',
    );
    return '$_temp0';
  }

  @override
  String get searchSortAsc => 'Stigande';

  @override
  String get searchSortDesc => 'Fallande';

  @override
  String get searchFilters => 'Filter';

  @override
  String get searchExactSearch => 'Exakt sökning';

  @override
  String get searchExactSearchSubtitle =>
      'Inaktiverar ungefärlig sökning (fuzzy)';

  @override
  String get searchTags => 'Taggar';

  @override
  String searchTagSearchHint(String category) {
    return 'Sök efter en tagg i « $category »…';
  }

  @override
  String get searchTagTypeToSearch => 'Skriv för att söka efter taggar.';

  @override
  String get searchTagsAndLogic => 'Flera taggar = logiskt OCH.';

  @override
  String get searchFilterYear => 'År';

  @override
  String get searchFilterAll => 'alla';

  @override
  String searchYearRange(int min, int max) {
    return '$min – $max';
  }

  @override
  String get searchYearFilterNote =>
      'Att filtrera på år utesluter odaterade låtar.';

  @override
  String get searchMinRating => 'Betyg ≥';

  @override
  String get searchPodium => 'Pallplats';

  @override
  String get searchPodiumAny => 'Valfri pallplats';

  @override
  String get searchPodiumUnavailable => 'Pallfiltret finns inte på servern än';

  @override
  String searchRatingValue(String value) {
    return '★ $value';
  }

  @override
  String get searchCancel => 'Avbryt';

  @override
  String get searchReset => 'Återställ';

  @override
  String get searchApply => 'Tillämpa';

  @override
  String get searchClearRecent => 'Rensa senaste sökningarna';

  @override
  String get searchBrowse => 'Bläddra';

  @override
  String get searchBrowseHint =>
      'Välj en facett (grupp, chip, år…) för att utforska katalogen, eller starta Radio/Överraskning ovan.';

  @override
  String get searchDidYouMean =>
      'Få resultat — vill du prova en ungefärlig sökning?';

  @override
  String get searchYes => 'Ja';

  @override
  String get featuredCommunityTitle => 'Nytt från communityn';

  @override
  String get searchPlaylistSourceAll => 'Alla';

  @override
  String get searchPlaylistSourceUser => 'Community';

  @override
  String get searchPlaylistSourceServer => 'Rewamp';

  @override
  String get searchFormat => 'Format';

  @override
  String get searchPlatform => 'Plattform';

  @override
  String get filterCollection => 'Samling';

  @override
  String get videoWatchDemo => 'Se demon';

  @override
  String get albumVideo => 'Video';

  @override
  String searchFacetSelected(String label, String value) {
    return '$label: $value';
  }

  @override
  String searchCollectionLabel(String name) {
    return 'Samling: $name';
  }

  @override
  String get searchCollectionAll => 'Alla';

  @override
  String get searchRadio => 'Radio';

  @override
  String get searchRadioTooltip => 'Slumpmässig kö utifrån de aktuella filtren';

  @override
  String get searchSurprise => 'Överraskning';

  @override
  String get searchSurpriseTooltip => 'En slumpmässig låt';

  @override
  String searchTabWithCount(String label, String count) {
    return '$label ($count)';
  }

  @override
  String get searchNoSongs => 'Inga låtar';

  @override
  String searchSongsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n låtar',
      one: '$n låt',
    );
    return '$_temp0';
  }

  @override
  String searchAlbumsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n album',
      one: '$n album',
    );
    return '$_temp0';
  }

  @override
  String searchAka(String name) {
    return 'aka $name';
  }

  @override
  String get searchChooseCollection => 'Välj samling';

  @override
  String get searchFilterCollections => 'Filtrera samlingar…';

  @override
  String get searchFilterPlaceholder => 'Filtrera…';

  @override
  String searchAllOf(String label) {
    return 'Alla ($label)';
  }

  @override
  String get searchNoMatch => 'Ingen träff';

  @override
  String get searchNoPlaylist => 'Inga spellistor';

  @override
  String get engineDescOpenmpt => 'Trackermoduler (MOD/XM/S3M/IT/…)';

  @override
  String get engineDescXmp =>
      'Moduler som libopenmpt inte läser (.musx, .liq, .fnk…)';

  @override
  String get engineDescVgm =>
      'VGM/S98/GYM/DRO — ljudchip, oscilloskop per kanal';

  @override
  String get engineDescGme =>
      'NES/GB/SNES/PC-Engine/AY/HES/KSS/SAP + RSN-arkiv';

  @override
  String get engineDescNsfplay => 'NES NSF/NSFe — röster per kanal';

  @override
  String get engineDescGbsplay => 'Game Boy GBS/GBR';

  @override
  String get engineDescCpc =>
      'Amstrad CPC — .dsk-disketter körda på en emulerad CPC 6128';

  @override
  String get engineDescZxSpectrum =>
      'ZX Spectrum — .tap-kassetter körda på en emulerad Spectrum 48K/128K';

  @override
  String get engineDescSidplayfp => 'Commodore 64 SID (reSIDfp-motor)';

  @override
  String get engineDescNez => 'PC-Engine HES + Sega SGC (SN76489/YM2413)';

  @override
  String get engineDescKss => 'MSX-chiptunes (KSS/MGS/BGM/MPK/MBM/OPX)';

  @override
  String get engineDescFurnace => 'Multichip-chiptunes .fur / DefleMask .dmf';

  @override
  String get engineDescDnft =>
      'FamiTracker .ftm / .0cc / .dnm — trackerns egen motor';

  @override
  String get engineDescZxtune =>
      'ZX Spectrum / AY (.ay/.vtx/.pt3/.stc/…) + .chp';

  @override
  String get engineDescUade =>
      'Amiga custom-chip-format via 68k-emulering (~320 filändelser)';

  @override
  String get engineDescHively => 'AHX / Hively Tracker (.ahx/.hvl/.thx)';

  @override
  String get engineDescAsap => 'Atari 8-bitars POKEY (.sap/.rmt/.cmc/.tmc/…)';

  @override
  String get engineDescAdplug => 'AdLib OPL2/OPL3 (.d00/.hsc/.cmf/.a2m/.rol/…)';

  @override
  String get engineDescMidi =>
      'Standard-MIDI + SoundFont (.mid/.midi/.kar/.rmi)';

  @override
  String get engineDescHighlyExp => 'PlayStation PSF/PSF2';

  @override
  String get engineDescGsf => 'Game Boy Advance .gsf/.minigsf';

  @override
  String get engineDescVio2sf => 'Nintendo DS .2sf/.mini2sf';

  @override
  String get engineDescNcsf =>
      'Nintendo DS .ncsf/.minincsf — SDAT/SSEQ-synt (16 röster)';

  @override
  String get engineDescV2m => 'V2M-synt (.v2m/.v2mz)';

  @override
  String get engineDescSndh =>
      'Atari ST .sndh — äkta 68000-emulering + YM2149 + STE-DAC · .ym (YM2–YM6, digidrums, SID)';

  @override
  String get engineDescLazyusf =>
      'Nintendo 64 .usf — R4300-emulering + RSP-ljud';

  @override
  String get engineDescWonderswan => 'WonderSwan .wsr — NEC V30MZ-emulering';

  @override
  String get engineDescQsf => 'Capcom QSound .qsf — Z80 + QSound-chip';

  @override
  String get engineDescHighlyTheoritical =>
      'Saturn .ssf / Dreamcast .dsf — 68000/ARM7 + SCSP';

  @override
  String get engineDescPt3 => 'ZX Spectrum .pt3 — äkta AY-3-8910/YM2149-synt';

  @override
  String get engineDescOrganya => 'Cave Story .org — Pixels egen motor';

  @override
  String get engineDescMinibae =>
      'Beatnik .rmf — Beatnik Audio Engine, webb- och spelmusik från slutet av 90-talet';

  @override
  String get engineDescNtgs =>
      'Apple IIGS (Ensoniq 5503) — NoiseTracker GS-moduler';

  @override
  String get engineDescRonKlaren => 'Amiga — Ron Klaren-moduler (.rk)';

  @override
  String get engineDescSamCop =>
      'SAM Coupé — Z80-program som styr SAA1099 (.cop)';

  @override
  String get engineDescPxtone => 'Pixels tracker — .ptcop/.pttune';

  @override
  String get engineDescSc68 =>
      'Atari ST (YM2149/STE) + Amiga (Paula) — äkta 68000 via emu68';

  @override
  String get engineDescPmd =>
      'PC-98 Professional Music Driver — OPNA-FM + SSG + PPZ8-samplingar';

  @override
  String get engineDescMdx =>
      'Sharp X68000 — .mdx (+ .pdx-samplingar), YM2151-FM';

  @override
  String get engineDescFmp =>
      'PC-98 FMP-drivrutin — OPNA + PPZ8 (.opi/.ovi/.ozi)';

  @override
  String get engineDescEup => 'FM Towns EUPHONY — YM2612-FM + PCM (.eup)';

  @override
  String get engineDescMac => 'Lossless .ape';

  @override
  String get engineDescVgmstream =>
      'Strömmade spelljudformat (700+, inkl. .rrds)';

  @override
  String get engineDescMiniaudio => 'PCM/MP3/FLAC/OGG — reservavkodare';

  @override
  String browseCountSongs(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$loaded / $total låtar',
      one: '$loaded / 1 låt',
    );
    return '$_temp0';
  }

  @override
  String browseCountAlbums(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$loaded / $total album',
      one: '$loaded / 1 album',
    );
    return '$_temp0';
  }

  @override
  String browseCountArtists(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$loaded / $total artister',
      one: '$loaded / 1 artist',
    );
    return '$_temp0';
  }

  @override
  String browseLoadedSongs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n låtar',
      one: '$n låt',
    );
    return '$_temp0';
  }

  @override
  String browseLoadedAlbums(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n album',
      one: '$n album',
    );
    return '$_temp0';
  }

  @override
  String browseLoadedArtists(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n artister',
      one: '$n artist',
    );
    return '$_temp0';
  }

  @override
  String browseGroupsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n grupper',
      one: '$n grupp',
    );
    return '$_temp0';
  }

  @override
  String get browseCountries => 'Länder';

  @override
  String browseCountriesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n länder',
      one: '$n land',
    );
    return '$_temp0';
  }

  @override
  String get browseFoldersCard => 'Mappar';

  @override
  String get featuredTitle => 'Utvalt i dag';

  @override
  String featuredPartyNow(String party) {
    return '$party pågår just nu — pallplatserna från tidigare upplagor';
  }

  @override
  String featuredPartyStartsIn(int days, String party) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          '$party börjar om $days dagar — pallplatserna från tidigare upplagor',
      one: '$party börjar i morgon — pallplatserna från tidigare upplagor',
    );
    return '$_temp0';
  }

  @override
  String featuredPartySeason(String series) {
    return '$series-säsong — pallplatserna från tidigare upplagor';
  }

  @override
  String featuredMonthReleased(String month, String year) {
    return 'Släppt i $month $year';
  }

  @override
  String featuredAnniversaryYearsAgo(int age, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: 'För $age år sedan: spelen från $year',
      one: 'För ett år sedan: spelen från $year',
    );
    return '$_temp0';
  }

  @override
  String featuredMonthDecade(String decade) {
    return '$decade-talet';
  }

  @override
  String featuredAnniversaryAge(int age, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: 'För $age år sedan: spelen från $year',
      one: 'För ett år sedan: spelen från $year',
    );
    return '$_temp0';
  }

  @override
  String featuredMonthHeader(String month) {
    return 'Släppta i $month';
  }

  @override
  String get featuredAnniversaryHeader => 'Årsdagar';

  @override
  String get featuredBirthdayHeader => 'Dagens födelsedagar';

  @override
  String get featuredBirthdayWeekHeader => 'Veckans födelsedagar';

  @override
  String featuredBirthdayWeekHeaderRange(
      String header, String start, String end) {
    return '$header ($start – $end)';
  }

  @override
  String featuredBirthdayWeekArtist(String artist) {
    return '$artist fyller år den här veckan';
  }

  @override
  String featuredGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spellistor',
      one: '$count spellista',
    );
    return '$_temp0';
  }

  @override
  String get commonRetry => 'Försök igen';

  @override
  String get netErrorOffline =>
      'Du är offline. Nedladdad musik spelas fortfarande; onlineinnehåll kommer tillbaka med anslutningen.';

  @override
  String get netErrorSlow =>
      'Servern svarar för långsamt – nätverket kan vara instabilt eller servern överbelastad. Det laddas om automatiskt när den svarar igen.';

  @override
  String get netErrorServer =>
      'Servern har problem just nu. Försök igen om en stund.';

  @override
  String get netErrorGeneric =>
      'Innehållet kunde inte läsas in. Försök igen om en stund.';

  @override
  String get netBannerOffline => 'Offline – nedladdad musik finns kvar';

  @override
  String get netBannerSlow => 'Servern svarar inte – nytt försök automatiskt';

  @override
  String get commonOptions => 'Alternativ';

  @override
  String get commonDownload => 'Ladda ner';

  @override
  String get commonDeleteDownload => 'Radera nedladdning';

  @override
  String get commonAddToPlaylist => 'Lägg till i spellista';

  @override
  String get commonPlayNext => 'Spela härnäst';

  @override
  String get commonAddToQueueEnd => 'Lägg till sist i kön';

  @override
  String get commonAddToFavorites => 'Lägg till i favoriter';

  @override
  String get commonRemoveFromFavorites => 'Ta bort från favoriter';

  @override
  String unitBytes(String value) {
    return '$value B';
  }

  @override
  String unitKilobytes(String value) {
    return '$value KB';
  }

  @override
  String unitMegabytes(String value) {
    return '$value MB';
  }

  @override
  String get subsongDeleteDownloadTitle => 'Radera den här nedladdningen?';

  @override
  String subsongDeleteDownloadBody(String path) {
    return 'Filen och dess lokala poster (historik, spår) raderas.\n\n$path';
  }

  @override
  String get subsongReadTracksFailed => 'Det gick inte att läsa spåren';

  @override
  String subsongTrackNumber(int number) {
    return 'Spår $number';
  }

  @override
  String get subsongDefaultTrack => 'Standardspår';

  @override
  String subsongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count delspår',
      one: '$count delspår',
    );
    return '$_temp0';
  }

  @override
  String get subsongPlayAll => 'Spela alla';

  @override
  String get albumDownloading => 'Laddar ner albumet…';

  @override
  String albumDownloadingProgress(int done, int total) {
    return 'Laddar ner albumet… ($done/$total)';
  }

  @override
  String get albumDownloadToSeeTracks =>
      'Ladda ner albumet för att se dess spår';

  @override
  String get albumNotDownloadedHint =>
      'Albumet är inte nedladdat — starta uppspelningen för att ladda ner det';

  @override
  String albumTrackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count låtar',
      one: '$count låt',
    );
    return '$_temp0';
  }

  @override
  String playChoiceSkippedShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count korta hoppade över',
      one: '$count kort hoppad över',
    );
    return '$_temp0';
  }

  @override
  String get albumLoadingInfo => 'Läser in detaljer…';

  @override
  String albumAka(String label) {
    return 'aka $label';
  }

  @override
  String get albumPlayAlbum => 'Spela albumet';

  @override
  String libraryItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objekt',
      one: '$count objekt',
    );
    return '$_temp0';
  }

  @override
  String get libraryDownloadFromSearchFirst =>
      'Spela låten från sökningen först för att ladda ner den';

  @override
  String get libraryAddedTrack => 'Låten lades till i biblioteket';

  @override
  String get libraryAddedAlbum => 'Albumet lades till i biblioteket';

  @override
  String get libraryAddedArtist => 'Artisten lades till i biblioteket';

  @override
  String get libraryRemovedTrack => 'Låten togs bort från biblioteket';

  @override
  String get libraryRemovedAlbum => 'Albumet togs bort från biblioteket';

  @override
  String get libraryRemovedArtist => 'Artisten togs bort från biblioteket';

  @override
  String get libraryImportBeforeAddTitle => 'Importera först?';

  @override
  String get libraryImportBeforeAddBody =>
      'Filen spelas från en tillfällig plats som systemet kan tömma. Importera den till ditt lokala bibliotek så att posten överlever?';

  @override
  String get libraryImportBeforeAddArchiveBody =>
      'Det här spåret kommer från ett arkiv som öppnats i en tillfällig cache. Hela arkivet importeras till ditt lokala bibliotek, inklusive tillhörande filer.';

  @override
  String get libraryAddNeedsCatalogueId =>
      'Kan inte lägga till spåret: dess katalog-id är okänt på den här enheten.';

  @override
  String songTilePlayFailed(String message) {
    return 'Uppspelningen misslyckades: $message';
  }

  @override
  String downloadFailed(String label) {
    return 'Nedladdningen misslyckades — $label';
  }

  @override
  String downloadInProgress(String label) {
    return 'Laddar ner — $label';
  }

  @override
  String get downloadsTitle => 'Hämtningar';

  @override
  String get downloadsEmpty => 'Inga väntande hämtningar';

  @override
  String get downloadsPause => 'Pausa';

  @override
  String get downloadsResume => 'Återuppta';

  @override
  String get downloadsCancel => 'Avbryt nedladdningen';

  @override
  String get downloadsClear => 'Ta bort alla';

  @override
  String get downloadsPausedBanner =>
      'Hämtningar pausade — den pågående filen slutförs först';

  @override
  String downloadInProgressPct(String label, int percent) {
    return 'Laddar ner — $label $percent %';
  }

  @override
  String get miniPlayerQueue => 'Spellista';

  @override
  String get miniPlayerHideQueue => 'Dölj spellistan';

  @override
  String get transportShuffle => 'Blanda';

  @override
  String get transportShuffleOn => 'Blandning på';

  @override
  String get transportLoopOff => 'Upprepning av';

  @override
  String get transportLoopQueue => 'Upprepa: kön';

  @override
  String get transportLoopTrack => 'Upprepa: aktuell låt';

  @override
  String get vizStereo => 'Stereo';

  @override
  String get vizSpectrum => 'Spektrum';

  @override
  String get vizVoices => 'Röster';

  @override
  String get vizNotes => 'Noter';

  @override
  String get vizPiano => 'Piano';

  @override
  String get vizPatterns => 'Patterns';

  @override
  String get patternScrollMode => 'Rullningsläge';

  @override
  String get patternSmoothScroll => 'Mjuk rullning';

  @override
  String get patternPinnedRow => 'Fäst aktiv rad';

  @override
  String get patternVolumeBars => 'Volymstaplar';

  @override
  String get patternColorScheme => 'Färgschema';

  @override
  String get patternSize => 'Storlek';

  @override
  String get patternColumns => 'Kolumner';

  @override
  String get patternColumnsAll => 'Fullständig';

  @override
  String get patternColumnsNoteInstr => 'Reducerad';

  @override
  String get patternColumnsNote => 'Minimal';

  @override
  String get vizClose => 'Stäng visualiseraren';

  @override
  String get vizFullscreen => 'Helskärm';

  @override
  String get vizExitFullscreen => 'Avsluta helskärm';

  @override
  String get vizPrevPreset => 'Föregående preset';

  @override
  String get vizNextPreset => 'Nästa preset';

  @override
  String get vizProjectmUnavailable => 'projectM är inte tillgängligt';

  @override
  String get voicesTitle => 'Röster';

  @override
  String get voicesSpeed => 'Hastighet';

  @override
  String get voicesSpeedNormal => 'Normal hastighet';

  @override
  String get voicesSpeedNative => 'Motorns tempo — tonhöjden oförändrad';

  @override
  String get voicesSpeedResampled => 'Omsamplat — tonhöjden ändras också';

  @override
  String get voicesNone => 'Inga röster för den här låten.';

  @override
  String get voicesLongPressSolo => 'långtryck = solo';

  @override
  String get voicesMuteAll => 'Tysta alla';

  @override
  String get voicesUnmuteAll => 'Slå på alla';

  @override
  String get voicesStereoOutput => 'Stereoutgång';

  @override
  String get voicesLeft => 'Vänster';

  @override
  String get voicesRight => 'Höger';

  @override
  String get enginesFormatsTitle => 'Spelbara format';

  @override
  String enginesFormatsSummary(int formats, int engines) {
    return '$formats spelbara format, fördelade på $engines uppspelningsmotorer.';
  }

  @override
  String enginesLicenseFormats(String license, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count format',
      one: '$count format',
    );
    return '$license · $_temp0';
  }

  @override
  String stilCoverOf(String title, String artist) {
    return 'Cover på $title av $artist';
  }

  @override
  String stilCover(String work) {
    return 'Cover på $work';
  }

  @override
  String get playerQueue => 'Kö';

  @override
  String get queueEdit => 'Redigera';

  @override
  String get queueEditDone => 'Klar';

  @override
  String get queueClear => 'Töm kön';

  @override
  String get queueAutoplayOn =>
      'Autouppspelning på: liknande spår följer efter kön';

  @override
  String get queueAutoplayOff => 'Autouppspelning av';

  @override
  String get queueAutoplayRow => 'Tillagd av autouppspelning';

  @override
  String get queueRadioRow => 'Tillagd av radion';

  @override
  String get queueClearConfirmTitle => 'Töm kön?';

  @override
  String get queueClearConfirmBody => 'Kön töms och uppspelningen stoppas.';

  @override
  String get queueClearConfirm => 'Töm';

  @override
  String get queueRemoveSelected => 'Ta bort markerade';

  @override
  String get queueRemoveTrack => 'Ta bort från kön';

  @override
  String get queueReorder => 'Ändra ordning';

  @override
  String get playerArtwork => 'Omslag';

  @override
  String get playerVisualizer => 'Visualiserare';

  @override
  String get playerVoices => 'Röster';

  @override
  String get playerTrackInfo => 'Låtinfo';

  @override
  String get playerShowQueue => 'Spellista';

  @override
  String get playerHideQueue => 'Dölj spellistan';

  @override
  String get playerNoTrackInfo => 'Ingen information tillgänglig.';

  @override
  String get playerViewSubsongs => 'Visa delspår';

  @override
  String get playerViewAlbum => 'Visa album';

  @override
  String get playerViewArtist => 'Visa artist';

  @override
  String get playerAddToPlaylist => 'Lägg till i spellista';

  @override
  String get playerEngineSettings => 'Motorinställningar';

  @override
  String get queueAddToPlaylist => 'Lägg till kön i en spellista';

  @override
  String get playerMoreOptions => 'Fler alternativ';

  @override
  String get playerClose => 'Stäng';

  @override
  String get playerCancel => 'Avbryt';

  @override
  String get playerDelete => 'Radera';

  @override
  String get playerAddFavorite => 'Lägg till i favoriter';

  @override
  String get playerRemoveFavorite => 'Ta bort från favoriter';

  @override
  String get playerAddToLibrary => 'Lägg till i biblioteket';

  @override
  String get playerRemoveFromLibrary => 'Ta bort från biblioteket';

  @override
  String get playerAddedToLibrary => 'Låten lades till i biblioteket';

  @override
  String get playerRemovedFromLibrary => 'Låten togs bort från biblioteket';

  @override
  String get playerDeleteDownload => 'Radera nedladdning';

  @override
  String get playerRedownload => 'Ladda ner filen igen';

  @override
  String get playerRedownloadUnavailable =>
      'Kan inte ladda ner den här filen igen';

  @override
  String get playerDeleteDownloadTitle => 'Radera nedladdningen?';

  @override
  String playerDeleteDownloadBody(String path) {
    return 'Filen och dess lokala poster (historik, spår) raderas.\n\n$path';
  }

  @override
  String get homeYourTrends => 'Dina trender';

  @override
  String get homeYourAllTimeTop => 'Din topplista genom tiderna';

  @override
  String get homeTrending => 'Trendar nu';

  @override
  String get homeFeaturedPlaylists => 'Utvalda spellistor';

  @override
  String get homeAllTimeTop => 'Topplista genom tiderna';

  @override
  String get homePeriod7d => '7 d';

  @override
  String get homePeriod30d => '30 d';

  @override
  String get homePeriod90d => '90 d';

  @override
  String homePlaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n uppspelningar',
      one: '$n uppspelning',
    );
    return '$_temp0';
  }

  @override
  String homeTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n låtar',
      one: '$n låt',
    );
    return '$_temp0';
  }

  @override
  String get homePlaylistUnreadable => 'Tom eller oläslig spellista';

  @override
  String get homeExtractingArchive => 'Packar upp arkivet…';

  @override
  String get homeArchiveEmpty => 'Inga spelbara filer i arkivet';

  @override
  String get homeNothingPlayable => 'Inget spelbart i urvalet';

  @override
  String get homeAlbumLoadFailed => 'Det gick inte att läsa in albumet';

  @override
  String get homeSongLoadFailed => 'Det gick inte att läsa in låten';

  @override
  String get navStats => 'Statistik';

  @override
  String get navSettings => 'Inställningar';

  @override
  String get playlistMoveUp => 'Flytta till överordnad mapp';

  @override
  String playlistFolderPlaylistCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n spellistor',
      one: '$n spellista',
    );
    return '$_temp0';
  }

  @override
  String playlistFolderSubfolderCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n undermappar',
      one: '$n undermapp',
    );
    return '$_temp0';
  }

  @override
  String get playlistDeleteFolderContentsHeader =>
      'Den här mappen och allt innehåll tas bort permanent:';

  @override
  String get playlistDeleteFolderEmptyBody => 'Den här mappen tas bort.';

  @override
  String get playlistFolderRoot => 'Rot';

  @override
  String get playlistMoveToFolder => 'Flytta till mapp';

  @override
  String playlistDeleteTitle(String name) {
    return 'Ta bort \"$name\"?';
  }

  @override
  String get playlistDeleteBody => 'Den här spellistan tas bort permanent.';

  @override
  String get playlistRenameFolderTitle => 'Byt namn på mapp';

  @override
  String get playlistClearFavorites => 'Ta bort alla favoriter';

  @override
  String get playlistClearFavoritesTitle => 'Ta bort alla favoriter?';

  @override
  String get playlistClearFavoritesBody =>
      'Du förlorar alla dina favoritlåtar. Detta kan inte ångras.';

  @override
  String get playlistRemoveFromLibrary => 'Ta bort från biblioteket';

  @override
  String get playlistServerReadOnly => 'Serverspellista · skrivskyddad';

  @override
  String get navAbout => 'Om';

  @override
  String get navMore => 'Mer';

  @override
  String get shellAlbumQueuedAtEnd => 'Albumet lades till sist i kön';

  @override
  String get shellAlbumQueuedNext => 'Albumet spelas härnäst';

  @override
  String get shellAddingToQueue => 'Lägger till i kön…';

  @override
  String get shellAddingNext => 'Lägger till som nästa…';

  @override
  String shellDownloadFailed(String error) {
    return 'Nedladdningen misslyckades: $error';
  }

  @override
  String shellTracksQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spår lades till i kön',
      one: '$count spår lades till i kön',
    );
    return '$_temp0';
  }

  @override
  String shellTrackQueuedAtEnd(String title) {
    return '\"$title\" lades till sist i kön';
  }

  @override
  String shellTrackQueuedNext(String title) {
    return '\"$title\" spelas härnäst';
  }

  @override
  String shellDownloadFailedSkipping(String title) {
    return 'Nedladdningen misslyckades: $title — hoppar till nästa låt';
  }

  @override
  String get shellNetworkUnavailable =>
      'Uppspelningen stoppades: nätverket verkar vara otillgängligt.';

  @override
  String get statsTitle => 'Statistik';

  @override
  String statsPeriodDays(int n) {
    return '$n dagar';
  }

  @override
  String get statsPeriodThisYear => 'I år';

  @override
  String get statsPeriodAll => 'Alla tider';

  @override
  String get statsByMonthOrYear => 'Efter månad / år…';

  @override
  String get statsByYear => 'Efter år';

  @override
  String get statsByMonth => 'Efter månad';

  @override
  String get statsPlaysLabel => 'Uppspelningar';

  @override
  String get statsTracksLabel => 'Låtar';

  @override
  String get statsArtistsLabel => 'Artister';

  @override
  String get statsAlbumsLabel => 'Album';

  @override
  String get statsListenTime => 'Lyssningstid';

  @override
  String get statsByCollection => 'Per samling';

  @override
  String get statsByFormat => 'Per format';

  @override
  String get statsByEngine => 'Per motor';

  @override
  String get statsPlaylistsLabel => 'Spellistor';

  @override
  String get statsLocalFilesSection => 'Nedladdade filer';

  @override
  String get statsFilesLabel => 'Filer';

  @override
  String get statsSpaceLabel => 'Diskutrymme';

  @override
  String get statsNoPlaysInPeriod =>
      'Inga uppspelningar under den här perioden';

  @override
  String get statsNoPlays => 'Inga uppspelningar';

  @override
  String get statsTopTracks => 'Topplåtar';

  @override
  String get statsTopAlbums => 'Toppalbum';

  @override
  String get statsTopArtists => 'Toppartister';

  @override
  String statsTopTracksIn(String period) {
    return 'Topplåtar — $period';
  }

  @override
  String statsTopAlbumsIn(String period) {
    return 'Toppalbum — $period';
  }

  @override
  String statsTopArtistsIn(String period) {
    return 'Toppartister — $period';
  }

  @override
  String get statsSeeAll => 'Visa alla';

  @override
  String statsPlays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n uppspelningar',
      one: '$n uppspelning',
    );
    return '$_temp0';
  }

  @override
  String statsTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n låtar',
      one: '$n låt',
    );
    return '$_temp0';
  }

  @override
  String statsChartMax(int n) {
    return 'max $n';
  }

  @override
  String get commonCancel => 'Avbryt';

  @override
  String get commonCreate => 'Skapa';

  @override
  String get commonOk => 'OK';

  @override
  String get commonDelete => 'Radera';

  @override
  String get commonRename => 'Byt namn';

  @override
  String get commonSort => 'Sortera';

  @override
  String get commonPlayAll => 'Spela alla';

  @override
  String get sortName => 'Namn';

  @override
  String get sortTitle => 'Titel';

  @override
  String get sortArtist => 'Artist';

  @override
  String get sortAlbum => 'Album';

  @override
  String get sortDateAdded => 'Tillagd';

  @override
  String get sortDateModified => 'Ändringsdatum';

  @override
  String get commonClear => 'Rensa';

  @override
  String get sortRecentlyModified => 'Nyligen ändrade';

  @override
  String get sortCreationDate => 'Skapandedatum';

  @override
  String get playlistNameHint => 'Namn';

  @override
  String get playlistNew => 'Ny spellista';

  @override
  String get playlistNewFolder => 'Ny mapp';

  @override
  String get playlistNewTooltip => 'Ny spellista / mapp';

  @override
  String get playlistAddTo => 'Lägg till i spellista';

  @override
  String playlistAddToN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Lägg till i $n spellistor',
      one: 'Lägg till i $n spellista',
    );
    return '$_temp0';
  }

  @override
  String get playlistSelectOne => 'Välj en spellista';

  @override
  String get playlistFilterHint => 'Filtrera spellistor…';

  @override
  String get playlistSearchHint => 'Sök efter en spellista…';

  @override
  String get playlistNoMatch => 'Ingen spellista matchar';

  @override
  String get playlistNoneCreateHint => 'Ingen spellista — skapa en med +';

  @override
  String playlistTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n låtar',
      one: '$n låt',
      zero: 'Inga låtar',
    );
    return '$_temp0';
  }

  @override
  String get playlistDuplicatesTitle => 'Finns redan';

  @override
  String playlistDuplicatesBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n objekt finns redan i de valda spellistorna.',
      one: '$n objekt finns redan i de valda spellistorna.',
    );
    return '$_temp0';
  }

  @override
  String get playlistSkipDuplicates => 'Hoppa över dubbletter';

  @override
  String get playlistAddAgain => 'Lägg till igen';

  @override
  String playlistTracksAdded(int n, int m) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n låtar tillagda',
      one: '$n låt tillagd',
    );
    String _temp1 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m spellistor',
      one: '$n spellista',
    );
    return '$_temp0 i $_temp1';
  }

  @override
  String playlistAddFailed(String error) {
    return 'Det gick inte att lägga till: $error';
  }

  @override
  String get playlistRenameTitle => 'Byt namn på spellistan';

  @override
  String playlistDeleteFolderTitle(String name) {
    return 'Radera mappen ”$name”?';
  }

  @override
  String get playlistDeleteFolderBody => 'Innehållet flyttas upp en nivå.';

  @override
  String get playlistEmpty => 'Tom spellista';

  @override
  String get trackOptionsAddToLibrary => 'Lägg till i biblioteket';

  @override
  String get trackOptionsRemoveFromLibrary => 'Ta bort från biblioteket';

  @override
  String get trackOptionsAddedToLibrary => 'Låten lades till i biblioteket';

  @override
  String get trackOptionsRemovedFromLibrary =>
      'Låten togs bort från biblioteket';

  @override
  String get trackOptionsViewAlbum => 'Visa album';

  @override
  String get trackOptionsViewArtist => 'Visa artist';

  @override
  String get trackOptionsPlayNow => 'Spela nu';

  @override
  String get trackOptionsPlayNext => 'Spela härnäst';

  @override
  String get trackOptionsAddToQueueEnd => 'Lägg till sist i kön';

  @override
  String get trackOptionsPlayLast => 'Spela sist';

  @override
  String get trackOptionsDeleteDownload => 'Radera nedladdning';

  @override
  String get trackOptionsDeleteDownloadTitle => 'Radera den här nedladdningen?';

  @override
  String trackOptionsDeleteDownloadBody(String path) {
    return 'Filen och dess lokala poster (historik, spår) raderas.\n\n$path';
  }

  @override
  String get trackOptionsDownloadDeleted => 'Nedladdningen raderades';

  @override
  String get trackOptionsAddToFavorites => 'Lägg till i favoriter';

  @override
  String get trackOptionsRemoveFromFavorites => 'Ta bort från favoriter';

  @override
  String get trackOptionsAlbumAddedToFavorites =>
      'Albumet lades till i favoriter';

  @override
  String get trackOptionsAlbumRemovedFromFavorites =>
      'Albumet togs bort från favoriter';

  @override
  String get trackOptionsAlbumNotDownloaded =>
      'Albumet är inte nedladdat — inget att radera';

  @override
  String get trackOptionsDeleteAlbumTitle => 'Radera det nedladdade albumet?';

  @override
  String trackOptionsDeleteAlbumBody(String dir) {
    return 'Mappen och alla dess lokala poster (spår, historik) raderas.\n\n$dir';
  }

  @override
  String get trackOptionsAlbumDeleted =>
      'Albumet raderades från den lokala lagringen';

  @override
  String get trackOptionsRedownloadAlbum => 'Ladda ner albumet igen';

  @override
  String get trackOptionsRedownloadAlbumSubtitle =>
      'Skriver om filer OCH lokala poster';

  @override
  String get trackOptionsDeleteAlbumFiles => 'Radera albumets filer';

  @override
  String get trackOptionsDeleteAlbumFilesSubtitle =>
      'Nedladdad mapp + lokala poster (historik)';

  @override
  String get settingsTitle => 'Inställningar';

  @override
  String get settingsGeneral => 'Allmänt';

  @override
  String get settingsGeneralSubtitle => 'Tema';

  @override
  String get settingsVisualisation => 'Visualisering';

  @override
  String get settingsVisualisationSubtitle =>
      'Oscilloskop, omslag i bakgrunden';

  @override
  String get settingsPlayback => 'Uppspelning';

  @override
  String get settingsPlaybackSubtitle => 'Loopar, uttoning, tystnad';

  @override
  String get settingsEngines => 'Motorer';

  @override
  String get settingsEnginesSubtitle => 'libopenmpt, NSF, GBS, MIDI';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsDataSubtitle => 'ID, historik, återställning';

  @override
  String get settingsBackupExport => 'Exportera en säkerhetskopia';

  @override
  String get settingsBackupExportSubtitle =>
      'Spara ditt bibliotek, spellistor och inställningar till en fil';

  @override
  String get settingsBackupImport => 'Importera en säkerhetskopia';

  @override
  String get settingsBackupImportSubtitle =>
      'Återställ dina data från en säkerhetskopia';

  @override
  String get settingsBackupExportFailed =>
      'Export av säkerhetskopia misslyckades';

  @override
  String get settingsBackupImportConfirmTitle => 'Importera säkerhetskopia?';

  @override
  String get settingsBackupImportConfirmBody =>
      'Detta ersätter ditt bibliotek, dina spellistor och inställningar på den här enheten. Nedladdade filer behålls.';

  @override
  String get settingsBackupImportConfirm => 'Importera';

  @override
  String get settingsBackupImportedTitle => 'Säkerhetskopia importerad';

  @override
  String get settingsBackupImportedBody =>
      'Dina data har återställts. Starta om appen för att tillämpa allt.';

  @override
  String get settingsBackupTooNew =>
      'Den här säkerhetskopian skapades av en nyare version av appen';

  @override
  String get settingsBackupInvalid => 'Ingen giltig Rewamp-säkerhetskopia';

  @override
  String get settingsBackupImportFailed =>
      'Import av säkerhetskopia misslyckades';

  @override
  String get settingsAbout => 'Om';

  @override
  String get settingsAboutSubtitle => 'Medverkande och licenser';

  @override
  String get settingsCreditsSubtitle => 'Bibliotek, data och komponenter';

  @override
  String get settingsSupport => 'Kontakt och support';

  @override
  String get settingsSupportSubtitle => 'Kontakta oss, webbplats';

  @override
  String get settingsSupportEmail => 'Skicka e-post';

  @override
  String get settingsSupportEmailSubtitle => 'Fråga, bugg eller förslag';

  @override
  String get settingsSupportEmailSubject => 'Rewamp — support';

  @override
  String get settingsSupportEmailIntro =>
      'Beskriv din fråga, bugg eller ditt förslag ovan. Informationen nedan hjälper oss att hjälpa dig.';

  @override
  String get settingsSupportWebsite => 'Webbplats';

  @override
  String get settingsDonation => 'Stöd Rewamp';

  @override
  String get settingsDonationSubtitle => 'En dricks, om du vill';

  @override
  String get settingsDonationBlurb =>
      'Rewamp är gratis och reklamfritt — ett passionsprojekt tillägnat att bevara demoscene- och retrokulturen. Donationer hjälper till att finansiera appens utveckling och täcka kostnaderna för databasens hosting. Inget krav: om appen ger dig glädje är en liten gest alltid uppskattad.';

  @override
  String get settingsDonationFloppy => 'En diskett';

  @override
  String get settingsDonationCartridge => 'En kassett';

  @override
  String get settingsDonationBox => 'Ett spel i box';

  @override
  String get settingsDonationCustom => 'Välj ett belopp';

  @override
  String get settingsCancel => 'Avbryt';

  @override
  String get settingsOk => 'OK';

  @override
  String get settingsDelete => 'Radera';

  @override
  String get settingsReset => 'Återställ';

  @override
  String get settingsRenew => 'Förnya';

  @override
  String get settingsOff => 'Av';

  @override
  String get settingsOn => 'På';

  @override
  String get settingsAuto => 'Auto';

  @override
  String get settingsInfinite => 'Oändlig';

  @override
  String get settingsDefault => 'Standard';

  @override
  String get settingsCoreNoScope => 'inget oscilloskop';

  @override
  String get settingsNone => 'Ingen';

  @override
  String get settingsLevelLow => 'Låg';

  @override
  String get settingsLevelHigh => 'Hög';

  @override
  String get settingsStereo => 'Stereo';

  @override
  String get settingsSurround => 'Surround';

  @override
  String settingsValuePercent(int value) {
    return '$value %';
  }

  @override
  String settingsValueSeconds(int value) {
    return '$value s';
  }

  @override
  String settingsValueSecondsFrac(String value) {
    return '$value s';
  }

  @override
  String settingsValueHz(int value) {
    return '$value Hz';
  }

  @override
  String settingsValueDb(int value) {
    return '$value dB';
  }

  @override
  String settingsValueTimes(String value) {
    return '×$value';
  }

  @override
  String settingsSizeMb(String value) {
    return '$value MB';
  }

  @override
  String settingsSizeKb(String value) {
    return '$value kB';
  }

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeLight => 'Ljust';

  @override
  String get settingsThemeDark => 'Mörkt';

  @override
  String get settingsArtworkTintTitle => 'Tona spelaren efter omslaget';

  @override
  String get settingsArtworkTintSubtitle =>
      'Spelaren tar omslagets dominerande färg';

  @override
  String get settingsGlassEffectTitle => 'Liquid glass-effekt';

  @override
  String get settingsGlassEffectSubtitle =>
      'Lins och oskärpa på de nedre fälten — stäng av på långsamma enheter';

  @override
  String get settingsSkipIntroTitle => 'Hoppa över startintrot';

  @override
  String get settingsSkipIntroSubtitle =>
      'Öppna appen direkt, utan animationen';

  @override
  String get settingsResetSection => 'Återställ det här avsnittet';

  @override
  String get settingsResetEngine => 'Återställ den här motorn';

  @override
  String get settingsResetChoices => 'Återställ de här valen';

  @override
  String get settingsResetToDefault => 'Standardvärde';

  @override
  String get settingsStartInVizTitle => 'Starta i visualiseringsläge';

  @override
  String get settingsStartInVizSubtitle =>
      'Spelaren öppnas med oscilloskopen i stället för omslaget';

  @override
  String get settingsVoiceGridTitle => 'Rutnät för röstoscilloskopet';

  @override
  String get settingsVoiceGridSubtitle =>
      'Visa kanterna som skiljer rösterna åt';

  @override
  String get settingsKeepAwakeTitle => 'Håll skärmen tänd';

  @override
  String get settingsKeepAwakeSubtitle =>
      'När en visualisering visas släcks eller låses inte skärmen';

  @override
  String get settingsVoiceNamesTitle => 'Röstnamn';

  @override
  String get settingsVoiceNamesSubtitle => 'Visa varje rösts namn i dess ram';

  @override
  String get settingsLineThickness => 'Linjetjocklek';

  @override
  String get settingsScopeVoiceColor => 'Röstoscilloskop';

  @override
  String get settingsStereoColors => 'Stereo: färger';

  @override
  String get settingsStereoMono => 'Mono';

  @override
  String get settingsStereoBi => 'Bi';

  @override
  String get settingsStereoMonoColor => 'Stereo (mono)';

  @override
  String get settingsStereoLeftColor => 'Stereo vänster';

  @override
  String get settingsStereoRightColor => 'Stereo höger';

  @override
  String get settingsNotePalette => 'Färgpalett';

  @override
  String get settingsNoteBoxStyle => 'Blockstil';

  @override
  String get settingsNoteStyleFlat => 'Flat';

  @override
  String get settingsNoteStyleBox => 'Box';

  @override
  String get settingsVizAll => 'Alla visualiseringar';

  @override
  String get settingsVizScopes => 'Oscilloskop (stereo och per röst)';

  @override
  String get settingsVizFrameRate => 'Bildfrekvens';

  @override
  String get settingsVizFrameRateScreen => 'Skärm';

  @override
  String settingsValueFps(int value) {
    return '$value fps';
  }

  @override
  String get settingsCrtSpeed => 'Intensitet / hastighet';

  @override
  String get settingsArtworkOpacity => 'Opacitet för omslaget i bakgrunden';

  @override
  String get settingsProjectMTitle => 'projectM-inställningar';

  @override
  String get settingsProjectMSubtitle => 'Presets, övergångar, kvalitet, mesh…';

  @override
  String get settingsNotifyTrackTitle => 'Aviseringar vid spårbyte';

  @override
  String get settingsNotifyTrackSubtitle =>
      'Systemavisering med det nya spårets titel';

  @override
  String get settingsSilenceDetection => 'Tystnadsdetektering';

  @override
  String get settingsCrossfade => 'Övertoning';

  @override
  String get localActionPlay => 'Spela upp filer eller en mapp';

  @override
  String get localActionImport => 'Importera filer eller en mapp';

  @override
  String localOpsImporting(String name) {
    return 'Importerar $name…';
  }

  @override
  String get localOpsImportingSelection => 'Importerar valda filer…';

  @override
  String localOpsDeleting(String name) {
    return 'Tar bort $name…';
  }

  @override
  String get localOpsPhaseCopying => 'kopierar';

  @override
  String get localOpsPhaseExtracting => 'packar upp';

  @override
  String get localOpsPhaseRegistering => 'lägger till i biblioteket';

  @override
  String get localOpsPhaseDeleting => 'tar bort filer';

  @override
  String localOpsScanning(String name) {
    return 'Söker igenom $name…';
  }

  @override
  String get localOpsPhaseScanning => 'listar filer';

  @override
  String get linkedRootsSection => 'Länkade mappar';

  @override
  String get linkedRootAppFolder => 'Rewamp-mapp (appen Filer)';

  @override
  String get linkedRootAppFolderHint =>
      'Lägg dina filer i appen Filer › På min iPhone › Rewamp, eller kopiera dem från en dator med Finder. De spelas därifrån, ingenting kopieras.';

  @override
  String get linkedRootsLink => 'Länka en mapp…';

  @override
  String get linkedRootsLinkSubtitle => 'Spelas där den ligger, inget kopieras';

  @override
  String linkedRootsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filer',
      one: '$count fil',
      zero: 'Inga filer listade än',
    );
    return '$_temp0';
  }

  @override
  String get linkedRootUnavailable => 'Inte tillgänglig just nu';

  @override
  String get linkedRootRescan => 'Uppdatera';

  @override
  String get linkedRootRename => 'Byt namn';

  @override
  String get linkedRootUnlink => 'Ta bort länk';

  @override
  String get linkedRootUnlinkConfirmTitle =>
      'Ta bort länken till den här mappen?';

  @override
  String get linkedRootUnlinkConfirmBody =>
      'Inget raderas från disken. Dess favoriter och spellisteposter finns kvar, nedtonade tills den länkas igen.';

  @override
  String get linkedRootEmpty => 'Inga spelbara filer i den här mappen.';

  @override
  String get linkedRootSearchHint => 'Sök i den här mappen';

  @override
  String linkedRootSearchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count träffar',
      one: '$count träff',
      zero: 'Inga träffar',
    );
    return '$_temp0';
  }

  @override
  String get localImportFiles => 'Importera filer';

  @override
  String get storageLocalImports => 'Lokala importer';

  @override
  String get settingsVgmJapaneseTags => 'Japanska taggar (GD3)';

  @override
  String get settingsVgmJapaneseTagsHelp =>
      'Föredrar de japanska fälten (titel, spel, artist) i VGM-taggar när de finns.';

  @override
  String get settingsVgmLoopFade => 'Uttoning av loopande spår';

  @override
  String get settingsVgmLoopFadeHelp =>
      'VGM-formatet har ingen uttoning: ett loopande spår spelar loopen två gånger och tonar sedan ut under denna tid. Av = tvärt stopp. Spår utan loop slutar som de är.';

  @override
  String get localImportFolder => 'Importera en mapp';

  @override
  String get localLibraryTitle => 'På den här enheten';

  @override
  String get libraryOnAnotherDevice => 'På en annan enhet';

  @override
  String get libraryHideElsewhere =>
      'Dölj det som inte finns på den här enheten';

  @override
  String get localLibraryEmpty =>
      'Inga lokala importer ännu. Använd ”Importera filer” eller ”Importera en mapp” från startsidan.';

  @override
  String queueLimitReached(int count) {
    return 'Kön begränsad till de första $count spåren';
  }

  @override
  String localDeleteTrackConfirm(String name) {
    return 'Ta bort ”$name”? Filen och dess tillhörande filer (omslag…) tas bort.';
  }

  @override
  String localDeleteFolderConfirm(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ta bort mappen ”$name” och dess $count spår?',
      one: 'Ta bort mappen ”$name” och dess $count spår?',
    );
    return '$_temp0';
  }

  @override
  String localImportDone(int count) {
    return '$count spår importerade till biblioteket';
  }

  @override
  String localImportDoneAlbums(int tracks, int albums) {
    return '$tracks spår importerade — $albums album';
  }

  @override
  String localImportFailed(String error) {
    return 'Importen misslyckades: $error';
  }

  @override
  String get settingsCrossfadeHelp =>
      'Tonar över slutet av varje spår i början av nästa. Vid 0 är uppspelningen fortfarande utan avbrott.';

  @override
  String get settingsMinSubsongSection => 'För korta delspår';

  @override
  String get settingsMinSubsongTitle => 'Minsta längd';

  @override
  String get settingsMinSubsongHelp =>
      'Kortare delspår hamnar utanför listan och kön – en spelfil innehåller ofta fler ljudeffekter än musik. Vid 0 utesluts ingenting; en okänd längd räknas aldrig som kort.';

  @override
  String get localNewFolder => 'Ny mapp';

  @override
  String get localFolderName => 'Mappnamn';

  @override
  String get localRename => 'Byt namn';

  @override
  String get localMoveTo => 'Flytta till…';

  @override
  String get localMove => 'Flytta';

  @override
  String get localMoveNothing => 'Inget flyttades';

  @override
  String get localNameInvalid => 'Ogiltigt namn';

  @override
  String get localNameTaken => 'Namnet är redan upptaget';

  @override
  String get localMoveIntoItself => 'En mapp kan inte flyttas in i sig själv';

  @override
  String get localManageFailed => 'Åtgärden misslyckades';

  @override
  String subsongSkippedShort(int seconds) {
    return 'Köas inte: under $seconds s (Inställningar → Uppspelning)';
  }

  @override
  String get settingsAutoplaySection => 'Autouppspelning';

  @override
  String get settingsAutoplayTitle => 'Fortsätt spela efter kön';

  @override
  String get settingsAutoplaySubtitle =>
      'När kön närmar sig slutet läggs liknande spår till. Knappen ∞ i kön är samma inställning.';

  @override
  String get settingsAutoplaySize => 'Spår som läggs till varje gång';

  @override
  String get settingsAutoplayMode => 'Hur spår väljs';

  @override
  String get settingsAutoplayModeAuto => 'Automatiskt';

  @override
  String get settingsAutoplayModeAutoHint =>
      'Samma artister först, sedan deras grupper, sedan samma samling.';

  @override
  String get settingsAutoplayModeArtist => 'Samma artister';

  @override
  String get settingsAutoplayModeArtistHint =>
      'Bara spår av artisterna som just spelades.';

  @override
  String get settingsAutoplayModeGroup => 'Samma grupper';

  @override
  String get settingsAutoplayModeGroupHint =>
      'Spår av grupperna som dessa artister tillhör.';

  @override
  String get settingsAutoplayModeCollection => 'Samma samling';

  @override
  String get settingsAutoplayModeCollectionHint =>
      'Slumpade spår från samma samling, samma plattform först.';

  @override
  String get settingsAutoplayModeRecent => 'Nyligen lyssnat';

  @override
  String get settingsAutoplayModeRecentHint =>
      'Väljs bland det du lyssnat på nyligen, inte bara från kön.';

  @override
  String get settingsQueuePrefetchSection => 'Nedladdningar i kön';

  @override
  String get settingsQueuePrefetchTitle => 'Ladda ner hela kön';

  @override
  String get settingsQueuePrefetchSubtitle =>
      'En fil i taget; nästa saknade spår startar så snart det förra är klart. Av: bara nästa spår.';

  @override
  String get settingsCdRipDeclickSection => 'CD-rippar';

  @override
  String get settingsCdRipDeclickTitle => 'Ta bort klick i början av spåret';

  @override
  String get settingsCdRipDeclickSubtitle =>
      'Dåliga CD-rippar (mp3, ape, ogg, flac…) börjar ofta med några korrupta sampel. De lagas tills 200 ms riktig musik har spelats; sedan kliver filtret åt sidan.';

  @override
  String get settingsSilenceSkipTitle => 'Hoppa till nästa låt vid tystnad';

  @override
  String get settingsSilenceSkipSubtitle =>
      'Går vidare automatiskt när utsignalen förblir tyst';

  @override
  String get settingsSilenceDelay => 'Fördröjning vid tystnad';

  @override
  String get settingsDefaultDuration => 'Standardlängd';

  @override
  String get settingsDefaultDurationHelp =>
      'Används när en låt inte anger någon känd längd (ingen tagg, inga metadata från servern) — hindrar den från att spela eller loopa i all evighet. Gäller aldrig Amiga-låtar (UADE), som har sin egen databas med låtlängder.';

  @override
  String get settingsForcedLoopHeader => 'Framtvingad loop / uttoning';

  @override
  String get settingsForcedLoopHelp =>
      'Vissa format loopar ett bestämt avsnitt (VGM, trackermoduler…); andra gör det inte. \"Oändlig\" ignorerar låtens naturliga slut.';

  @override
  String get settingsForceLoopCount => 'Tvinga fram antalet loopar';

  @override
  String get settingsLoopCount => 'Antal loopar';

  @override
  String get settingsForceFadeout => 'Tvinga fram en uttoning';

  @override
  String get settingsFadeoutDuration => 'Uttoningens längd';

  @override
  String get settingsResetEnginesTitle => 'Återställa motorinställningarna?';

  @override
  String get settingsResetEnginesBody =>
      'Alla motorinställningar återgår till sina standardvärden.';

  @override
  String get settingsResetDefaultsTitle => 'Återställ till standardvärdena';

  @override
  String get settingsResetDefaultsSubtitle => 'Alla motorer';

  @override
  String get settingsDefaultDecoders => 'Standardavkodare';

  @override
  String get settingsDefaultDecodersSubtitle =>
      'Format som flera motorer kan spela';

  @override
  String get settingsDecodersHelp =>
      'Vissa format kan spelas av flera motorer. Välj vilken som ska användas som standard — alla andra format dirigeras automatiskt.';

  @override
  String get settingsDecoderAmigaTrackers => 'Amiga-moduler (mod, med, okt…)';

  @override
  String get settingsEngineOpenmptSubtitle => 'Trackers — MOD, XM, S3M, IT…';

  @override
  String get settingsEngineXmpSubtitle =>
      'Moduler som libopenmpt inte läser — .musx, .liq, .fnk…';

  @override
  String get settingsEngineGmeSubtitle =>
      'SPC, VGM(gme), KSS, AY… — EQ, stereo';

  @override
  String get settingsEngineNsfSubtitle =>
      'NES / NSF — kvalitet, filter, alternativ per chip';

  @override
  String get settingsEngineGbsSubtitle => 'Game Boy / GBS — högpassfilter';

  @override
  String get settingsEngineMidiSubtitle => 'MIDI — SoundFont som används';

  @override
  String get settingsEngineGsfSubtitle =>
      'GBA / GSF — interpolation, lågpass, eko';

  @override
  String get settingsEngineUadeSubtitle =>
      'Amiga — panorering, hörlurar, förstärkning, LED';

  @override
  String get settingsEngineSidSubtitle =>
      'C64 / SID — klocka, modell, ReSIDfp-filter';

  @override
  String get settingsEngineAdplugSubtitle =>
      'AdLib OPL — harmoniskt läge i stereo/surround';

  @override
  String get settingsEngineHeSubtitle => 'PSF / PS1-PS2 — SPU, reverb';

  @override
  String get settingsEngineVgmSubtitle =>
      'VGM / S98 / DRO — YM2612-, OPL3-, QSound-kärnor…';

  @override
  String get settingsMasterVolume => 'Huvudvolym';

  @override
  String get settingsAmplification => 'Förstärkning';

  @override
  String get settingsAmigaFilter => 'Amiga-filter';

  @override
  String get settingsInterpolation => 'Interpolation';

  @override
  String get settingsPolyphony => 'Polyfoni';

  @override
  String get settingsReverb => 'Reverb';

  @override
  String get settingsChorus => 'Chorus';

  @override
  String get playbackMt32NoRoms =>
      'Den här MIDI-filen är skriven för en Roland MT-32. Utan dess ROM spelas den med SoundFonten, med instrumenten översatta till General MIDI — importera ROM-filerna i Inställningar › Motorer › Munt.';

  @override
  String get settingsMidiMt32ToGm => 'Anpassa MT-32-filer';

  @override
  String get settingsMidiMt32ToGmSubtitle =>
      'En MIDI skriven för Roland MT-32 numrerar sina program efter MT-32:ans egen lista: översatta till närmaste General MIDI-instrument låter de rimliga i stället för slumpmässiga.';

  @override
  String get settingsInterpNone => 'Ingen';

  @override
  String get settingsInterpLinear => 'Linjär';

  @override
  String get settingsInterpCubic => 'Kubisk';

  @override
  String get settingsInterpSinc => 'Sinc (bäst)';

  @override
  String get settingsStereoSeparation => 'Stereoseparation';

  @override
  String get settingsGmeSilenceSubtitle =>
      'Avslutar spåret när motorn upptäcker en lång tystnad';

  @override
  String get settingsStereoDepth => 'Stereodjup';

  @override
  String get settingsEqualizer => 'Equalizer';

  @override
  String get settingsGmeEqSubtitle =>
      'AY, GBS, HES, KSS, NSF, NSFe, SAP, VGM — ingen effekt på SPC';

  @override
  String get settingsBass => 'Bas';

  @override
  String get settingsTreble => 'Diskant';

  @override
  String get settingsAppliedLive =>
      'Tillämpas omedelbart, även under uppspelning.';

  @override
  String get settingsAppliedNextTrack => 'Tillämpas på nästa låt som läses in.';

  @override
  String get settingsSidEmulation => 'Emulering';

  @override
  String get settingsSidResidfp => 'ReSIDfp (exakt)';

  @override
  String get settingsSidLite => 'SIDLite (snabb)';

  @override
  String get settingsSidSampling => 'Sampling';

  @override
  String get settingsSidSamplingInterp => 'Interpolation (snabb)';

  @override
  String get settingsSidSamplingResample => 'Resample (bäst)';

  @override
  String get settingsSidClock => 'Klocka';

  @override
  String get settingsSidModel => 'SID-modell';

  @override
  String get settingsSidFilter => 'SID-filter';

  @override
  String get settingsSidForceSecond => 'Tvinga fram en andra SID';

  @override
  String get settingsSidSecondSubtitle => '2SID-låtar i stereo';

  @override
  String get settingsSidSecondAddr => 'Adress för andra SID';

  @override
  String get settingsSidForceThird => 'Tvinga fram en tredje SID';

  @override
  String get settingsSidThirdAddr => 'Adress för tredje SID';

  @override
  String get settingsSidAutoFilter => 'Automatiskt filterområde för 6581';

  @override
  String get settingsSidAutoFilterSubtitle =>
      'Värdet som rekommenderas för låtens upphovsperson (sidplayfp-tabeller)';

  @override
  String get settingsSid6581Range => 'Filterområde 6581';

  @override
  String get settingsSid6581Curve => 'Filterkurva 6581';

  @override
  String get settingsSid8580Curve => 'Filterkurva 8580';

  @override
  String get settingsSidNote =>
      'SID-filter och kurvor tillämpas direkt; emulering/sampling/klocka/modell/andra-tredje SID träder i kraft vid nästa låt.';

  @override
  String get settingsAudioOutput => 'Ljudutgång';

  @override
  String get settingsAdplugNote =>
      'Surround: två lätt ostämda OPL-chip. Tillämpas på nästa låt.';

  @override
  String get settingsHeSpuMain => 'Huvudröster (SPU)';

  @override
  String get settingsHeSpuReverb => 'Reverb (SPU)';

  @override
  String get settingsNsfQuality => 'Kvalitet (nsfplay)';

  @override
  String get settingsNsfFade => 'Uttoning i slutet';

  @override
  String get settingsNsfFadeHelp =>
      'Uttoning i slutet av ett spår när filen inte anger någon (en .m3u eller NSFe kan ange sin egen). Den räknas in i spårets längd. Av = tvärt stopp.';

  @override
  String get settingsGmeFadeHelp =>
      'Uttoning i slutet av ett spår, när filen inte anger någon (en NSFe, en .m3u eller en SPC-tagg kan ange en egen). Den kommer efter spårets längd; en fil utan längd spelar 2:30. Av = tvärt stopp. Gäller från nästa spår som läses in.';

  @override
  String get settingsNezFadeHelp =>
      'Uttoning i slutet av ett spår. HES- och SGC-filer har ingen längd: ett spår varar katalogens längd, annars Uppspelning → Standardlängd, uttoning inräknad. Av = tvärt stopp. Gäller från nästa spår som läses in.';

  @override
  String get settingsEngineNezSubtitle => 'HES, SGC — uttoning i slutet';

  @override
  String get settingsLowpassFilter => 'Lågpassfilter';

  @override
  String get settingsHighpassFilter => 'Högpassfilter';

  @override
  String get settingsRegion => 'Region';

  @override
  String get settingsNsfRegionNtscForced => 'NTSC tvingad';

  @override
  String get settingsNsfRegionPalForced => 'PAL tvingad';

  @override
  String get settingsNsfRegionDendyForced => 'Dendy tvingad';

  @override
  String get settingsNsfForceIrq => 'Tvinga fram IRQ';

  @override
  String get settingsNsfApu1Title => '2A03 — pulser (APU1)';

  @override
  String get settingsNsfApu2Title => '2A03 — triangel / brus / DPCM (APU2)';

  @override
  String get settingsNsfUnmuteOnReset => 'Slå på ljudet vid reset';

  @override
  String get settingsNsfPhaseRefresh => 'Uppdatera fasen';

  @override
  String get settingsNsfPhaseRefreshSubtitle =>
      'Nollställ fasen när perioden skrivs';

  @override
  String get settingsNsfNonlinearMixer => 'Icke-linjär mixning';

  @override
  String get settingsNsfApu1NonlinearSubtitle =>
      '2A03:ans verkliga mixning (annars linjär)';

  @override
  String get settingsNsfDutySwap => 'Byt plats på duty cycles';

  @override
  String get settingsNsfDutySwapSubtitle => 'Ordningen på 25 % / 50 % duty';

  @override
  String get settingsNsfNegateSweep => 'Negativ sweep vid init';

  @override
  String get settingsNsfEnable4011 => 'Register \$4011 aktiverat';

  @override
  String get settingsNsfEnable4011Subtitle =>
      'Direkt DAC-utgång (originalets klick)';

  @override
  String get settingsNsfPeriodicNoise => 'Periodiskt brus';

  @override
  String get settingsNsfPeriodicNoiseSubtitle => 'Brusgeneratorns korta läge';

  @override
  String get settingsNsfDpcmAntiClick => 'DPCM-antiklick';

  @override
  String get settingsNsfRandomizeNoise => 'Slumpa bruset vid init';

  @override
  String get settingsNsfTriangleMute => 'Tysta triangeln';

  @override
  String get settingsNsfTriangleMuteSubtitle =>
      'Tystar triangeln vid ultraljudsperioder';

  @override
  String get settingsNsfRandomizeTri => 'Slumpa triangeln vid init';

  @override
  String get settingsNsfDpcmReverse => 'Omvänd DPCM';

  @override
  String get settingsNsfN163Serial => 'Seriell multiplexering';

  @override
  String get settingsNsfN163SerialSubtitle =>
      'N163:ans verkliga surr i låtar med flera röster';

  @override
  String get settingsNsfN163PhaseReadOnly => 'Skrivskyddad fas';

  @override
  String get settingsNsfN163LimitWavelength => 'Begränsa våglängden';

  @override
  String get settingsNsfFdsCutoff => 'Lågpassbrytpunkt';

  @override
  String get settingsNsfFds4085Reset => 'Reset av \$4085';

  @override
  String get settingsNsfFdsWriteProtect => 'Skrivskydd';

  @override
  String get settingsNsfVrc7Patch => 'Patchuppsättning';

  @override
  String get settingsNsfVrc7Opll => 'OPLL-läge';

  @override
  String get settingsNsfVrc7OpllSubtitle =>
      'Emulera en YM2413 i stället för VRC7';

  @override
  String get settingsGbsHpFilter => 'Högpassfilter (gbsplay)';

  @override
  String get settingsEnginePsgplaySubtitle =>
      'Atari ST / SNDH — kanalmixning för YM2149';

  @override
  String get settingsPsgMix => 'PSG-kanalmixning';

  @override
  String get settingsPsgMixEmpiric => 'Empirisk (Atari ST)';

  @override
  String get settingsPsgMixLinear => 'Linjär';

  @override
  String get settingsPsgMixStereo => 'Stereo';

  @override
  String get settingsPsgMixEmpiricHint =>
      'De tre kanalerna mixade som på en riktig Atari ST (uppmätta nivåer): ett kornigt ljud, i mono.';

  @override
  String get settingsPsgMixLinearHint =>
      'En enkel summa av de tre kanalerna: ett renare ljud, i mono.';

  @override
  String get settingsPsgMixStereoHint =>
      'Linjär mixning, varje kanal placerad mellan vänster och höger.';

  @override
  String settingsPsgPanVoice(String voice) {
    return 'Kanal $voice';
  }

  @override
  String get settingsPsgPanCentre => 'Mitten';

  @override
  String settingsPsgPanLeft(int percent) {
    return 'Vänster $percent %';
  }

  @override
  String settingsPsgPanRight(int percent) {
    return 'Höger $percent %';
  }

  @override
  String get settingsGbsFilterDmg => 'DMG (klassisk GB)';

  @override
  String get settingsGbsFilterCgb => 'CGB (GB Color)';

  @override
  String get settingsEcho => 'Eko';

  @override
  String get settingsUadePostfx => 'Efterbehandling';

  @override
  String get settingsUadePostfxSubtitle =>
      'Aktiverar effektkedjan (krävs för allt nedan)';

  @override
  String get settingsUadePan => 'Panorering (stereoseparation)';

  @override
  String get settingsUadePanValue => 'Panoreringsmängd';

  @override
  String get settingsUadeHeadphones => 'Hörlurar';

  @override
  String get settingsUadeLed => 'LED (Paula-filter)';

  @override
  String get settingsUadeLedAuto => 'Auto (per låt)';

  @override
  String get settingsUadeLedOn => 'Tvingad PÅ';

  @override
  String get settingsUadeLedOff => 'Tvingad AV';

  @override
  String get settingsUadeFilterType => 'Filtertyp';

  @override
  String get settingsUadeGain => 'Förstärkning';

  @override
  String get settingsUadeGainValue => 'Förstärkningsmängd';

  @override
  String get settingsSoundfontLoading => 'Läser in katalogen…';

  @override
  String settingsSoundfontCatalogueError(String error) {
    return 'Katalogen är inte tillgänglig ($error)';
  }

  @override
  String settingsSoundfontDownloadFailed(String error) {
    return 'Nedladdningen misslyckades: $error';
  }

  @override
  String get settingsSoundfontImport => 'Importera en SoundFont…';

  @override
  String get settingsSoundfontImportSubtitle =>
      'Välj en .sf2-fil på den här enheten';

  @override
  String get settingsSoundfontImported => 'Importerad';

  @override
  String get settingsSoundfontInvalid => 'Filen är inte en SoundFont (.sf2)';

  @override
  String settingsSoundfontImportFailed(String error) {
    return 'Importen misslyckades — $error';
  }

  @override
  String get settingsSoundfontDelete => 'Radera filen';

  @override
  String get settingsCreditsHeader => 'Medverkande & licenser';

  @override
  String get settingsRightsNotice =>
      'Rewamp är en spelare: den lagrar inga filer och distribuerar ingen musik. Låtarna kommer från bevarandearkiv på nätet och förblir rättighetsinnehavarnas egendom. Det är ditt ansvar att se till att lyssnandet, nedladdningen och lagringen följer gällande rättigheter och lagen i ditt land.';

  @override
  String settingsFormatsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count format stöds',
      one: '$count format stöds',
    );
    return '$_temp0';
  }

  @override
  String settingsFormatsEngines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fördelade på $count uppspelningsmotorer — se detaljerna',
      one: 'Hanteras av $count uppspelningsmotor — se detaljerna',
    );
    return '$_temp0';
  }

  @override
  String get settingsUadeDataTitle => 'Amiga-låtlängder & metadata';

  @override
  String get settingsUadeDataSubtitle =>
      'audacious-uade songdb av Matti Tiainen (mvtiaine), CC BY-NC-SA 4.0.';

  @override
  String get settingsGb64Title => 'C64/SID-data & omslagsbilder';

  @override
  String get settingsGb64Subtitle =>
      'GameBase64 (gb64.com) — metadata och bilder för C64-spel.';

  @override
  String get settingsFt2FontTitle => 'FastTracker 2-typsnitt';

  @override
  String get settingsFt2FontSubtitle =>
      'Patternvisualiserarens FastTracker II-stil använder FT2-bitmapptypsnittet från ft2-clone av 8bitbubsy (16-bits.org).';

  @override
  String settingsLinkCopied(String url) {
    return '$url kopierad';
  }

  @override
  String get settingsOpenLink => 'Öppna länken';

  @override
  String get settingsEnginesHeader => 'Uppspelningsmotorer';

  @override
  String get settingsComponentsHeader => 'Övriga komponenter';

  @override
  String get settingsResetAll => 'Återställ alla inställningar';

  @override
  String get settingsResetAllSubtitle =>
      'Allmänt, Visualisering, Uppspelning, Motorer — inte biblioteket';

  @override
  String get settingsResetAllTitle => 'Återställa alla inställningar?';

  @override
  String get settingsResetAllBody =>
      'Allmänt, Visualisering, Uppspelning och alla motorer återgår till sina standardvärden. Ditt bibliotek och din historik rörs inte.';

  @override
  String get settingsRenewUserId => 'Förnya det anonyma ID:t';

  @override
  String get settingsRenewUserIdTitle => 'Förnya det anonyma ID:t?';

  @override
  String get settingsRenewUserIdBody =>
      'Ett nytt anonymt ID skapas för serverstatistiken.\n\nDet gamla används inte längre. Din lokala historik och dina favoriter påverkas inte.';

  @override
  String get settingsRenewUserIdFailed =>
      'Misslyckades — servern kunde inte nås';

  @override
  String settingsNewUserId(String id) {
    return 'Nytt ID: $id';
  }

  @override
  String settingsUserIdValue(String id) {
    return 'ID: $id';
  }

  @override
  String get settingsNoUserId => 'Inget ID registrerat';

  @override
  String get settingsCleanDb => 'Rensa den lokala databasen';

  @override
  String get settingsCleanDbSubtitle =>
      'Tar bort poster vars fil inte längre finns (raderade nedladdningar, gamla fel)';

  @override
  String settingsOrphansRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count föräldralösa poster togs bort',
      one: '$count föräldralös post togs bort',
    );
    return '$_temp0';
  }

  @override
  String get settingsDbClean =>
      'Den lokala databasen är ren — inget att ta bort';

  @override
  String get settingsClearCache => 'Töm cachen (omslag & metadata)';

  @override
  String get settingsClearCacheSubtitle =>
      'Tar bort cachade omslag och hämtade metadata (STIL, låtlängder) — laddas ner igen vid nästa uppspelning';

  @override
  String settingsCacheCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cachen tömdes ($count omslag)',
      one: 'Cachen tömdes ($count omslag)',
    );
    return '$_temp0';
  }

  @override
  String get storageTitle => 'Lagring';

  @override
  String get storageSubtitle => 'Vad appen sparar på disk, med borttagning';

  @override
  String get storageDownloads => 'Nedladdningar';

  @override
  String get storageArtworkCache => 'Omslagscache';

  @override
  String get storageSoundfonts => 'SoundFonts';

  @override
  String get storagePresets => 'Presets för visualiseringen';

  @override
  String get storageOpenedFiles => 'Öppnade filer';

  @override
  String get storageOpenedEmpty =>
      'Filer som öppnas utifrån (dela, ”Öppna med”, väljaren på mobilen) kopieras hit.';

  @override
  String get storageInUse => 'i en spellista eller biblioteket';

  @override
  String get storageDeleteAll => 'Ta bort alla';

  @override
  String get storageClear => 'Rensa';

  @override
  String get storageDeleteSelection => 'Ta bort markerade';

  @override
  String get storageSelectAll => 'Markera alla';

  @override
  String get storageFilterHint => 'Filtrera på namn';

  @override
  String get storageNoMatch => 'Ingen fil matchar filtret.';

  @override
  String storageSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count markerade',
      one: '$count markerad',
    );
    return '$_temp0';
  }

  @override
  String storageDeleteSelectionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ta bort $count filer?',
      one: 'Ta bort $count fil?',
    );
    return '$_temp0';
  }

  @override
  String storageDeleteSelectionInUseBody(int count, int inUse) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ta bort $count filer? $inUse används av en spellista eller biblioteket — de posterna förlorar sin fil.',
    );
    return '$_temp0';
  }

  @override
  String get storageDownloadsClearBody =>
      'Ta bort alla nedladdade filer och deras biblioteksrader? Favoriter och spellistor behåller sina poster, men filerna måste laddas ner igen.';

  @override
  String get storageSoundfontsClearBody =>
      'Ta bort alla SoundFonts, även importerade? Katalogens laddas ner igen vid behov; importerade går förlorade.';

  @override
  String get storagePresetsClearBody =>
      'Ta bort nedladdade preset-paket och importerade presets? Medföljande behålls; paket laddas ner igen, importerade går förlorade.';

  @override
  String get storageOpenedDeleteAllTitle => 'Ta bort öppnade filer';

  @override
  String get storageInUseDeleteTitle => 'Filen används';

  @override
  String get storageInUseDeleteBody =>
      'En spellista eller biblioteket pekar fortfarande på denna fil. Om den tas bort blir posterna utan sin fil.';

  @override
  String storageCategoryStat(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filer — $size',
      one: '$count fil — $size',
    );
    return '$_temp0';
  }

  @override
  String storageDownloadsSubtitle(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filer — $size · hanteras via album och spår',
      one: '$count fil — $size · hanteras via album och spår',
    );
    return '$_temp0';
  }

  @override
  String storageOpenedDeleteAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ta bort $count filer? Filer som används av en spellista eller biblioteket behålls.',
      one:
          'Ta bort $count fil? Filer som används av en spellista eller biblioteket behålls.',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetStats => 'Återställ statistiken';

  @override
  String get settingsResetStatsSubtitle =>
      'Tar bort lyssningshistoriken och uppspelningsräknarna';

  @override
  String get settingsClearStatsTitle => 'Återställa statistiken?';

  @override
  String get settingsClearStatsBody =>
      'Detta raderar permanent:\n• hela lyssningshistoriken\n• uppspelningsräknarna\n\nDina favoriter och ditt bibliotek påverkas inte.';

  @override
  String get settingsStatsCleared => 'Statistiken raderades';

  @override
  String get settingsResetDatabase => 'Återställ databasen';

  @override
  String get settingsResetDatabaseSubtitle =>
      'Raderar allt: historik, favoriter, spellistor, cache';

  @override
  String get settingsResetDbTitle => 'Återställa databasen?';

  @override
  String get settingsCleanLocalTitle => 'Rensa ospelbara lokala poster';

  @override
  String get cleanStageScan => 'Söker igenom poster…';

  @override
  String get cleanStageSync => 'Synkroniserar med ditt konto…';

  @override
  String get cleanStagePurge => 'Tar bort från ditt konto…';

  @override
  String get cleanStageDelete => 'Tar bort lokalt…';

  @override
  String get settingsCleanLocalBody =>
      'Biblioteksposter som pekar på en fil som inte längre finns på den här enheten. De tas även bort från ditt konto och därmed från dina andra enheter.';

  @override
  String settingsCleanLocalDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poster borttagna',
      one: '$count post borttagen',
      zero: 'Inget att rensa',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetDbBody =>
      'Detta raderar permanent:\n• hela lyssningshistoriken\n• alla räknare\n• alla favoriter\n• alla spellistor\n• alla cachade metadata\n\nDina ljudfiler raderas inte.';

  @override
  String get settingsDbReset => 'Databasen återställdes';

  @override
  String get settingsDeleteDownloads => 'Radera nedladdningarna';

  @override
  String get settingsDeleteDownloadsSubtitle =>
      'Raderar alla filer i online-mappen (låtar, omslag)';

  @override
  String get settingsCleanAll => 'Rensa lokal databas och cache';

  @override
  String get settingsCleanAllSubtitle =>
      'Tar bort poster vars fil är borta, biblioteksposter som pekar på filer på en annan enhet, och tömmer cachen för omslag och metadata';

  @override
  String get settingsCleanAllConfirmBody =>
      'Biblioteksposter som pekar på filer på en annan enhet tas även bort från ditt konto, alltså från dina andra enheter. Omslag och metadata hämtas igen vid nästa uppspelning.';

  @override
  String get settingsDataAdvanced => 'Avancerat';

  @override
  String get settingsDataAdvancedSubtitle =>
      'Varje rensningssteg för sig, cachen och återställningarna';

  @override
  String get settingsDataGroupDb => 'Databas';

  @override
  String get settingsDataGroupCache => 'Cache';

  @override
  String get settingsDataGroupReset => 'Återställ';

  @override
  String get settingsDeleteDownloadsTitle => 'Radera nedladdningarna?';

  @override
  String get settingsDeleteDownloadsBody =>
      'Detta raderar permanent alla nedladdade filer (låtar, album, omslag) från online-mappen.\n\nPosterna i databasen finns kvar men pekar på filer som inte längre finns.';

  @override
  String get settingsDownloadsDeleted => 'Nedladdningarna raderades';

  @override
  String get settingsColor => 'Färg';

  @override
  String get settingsPmPresets => 'Presets';

  @override
  String get settingsPmRandomNext => 'Slumpmässigt nästa preset';

  @override
  String get settingsPmRandomNextSubtitle => 'Av: spela presets i ordning';

  @override
  String get settingsPmLockPreset => 'Lås preset';

  @override
  String get settingsPmLockPresetSubtitle => 'Ingen automatisk växling';

  @override
  String get settingsPmPresetDuration => 'Tid mellan presets';

  @override
  String get settingsPmTransitions => 'Övergångar';

  @override
  String get settingsPmBlend => 'Övergång med övertoning';

  @override
  String get settingsPmBlendSubtitle => 'Av: byt preset direkt';

  @override
  String get settingsPmTransitionStyle => 'Övergångsstil';

  @override
  String get settingsPmTransitionStyleSubtitle =>
      'Mönstret som övertoningen använder';

  @override
  String get settingsPmTransitionRandom => 'Slumpmässig';

  @override
  String get settingsPmHardcut => 'Hardcut';

  @override
  String get settingsPmShowPresetName => 'Visa presetens namn när den byts';

  @override
  String get settingsPmHardcutSubtitle => 'Beat-synkat presetbyte';

  @override
  String get settingsPmHardcutTime => 'Hardcut: minsta tid';

  @override
  String get settingsPmHardcutSensitivity => 'Hardcut: känslighet';

  @override
  String get settingsPmRendering => 'Rendering';

  @override
  String get settingsPmQuality => 'Kvalitet';

  @override
  String get settingsPmQualitySubtitle =>
      'Renderingsupplösning (Max = ursprunglig upplösning)';

  @override
  String get settingsPmBeatSensitivity => 'Beat-känslighet';

  @override
  String get settingsPmAspectRatio => 'Respektera bildförhållandet';

  @override
  String get settingsPmAspectRatioSubtitle => 'För de shaders som stöder det';

  @override
  String get settingsPmPermissive => 'Tillåtande läge';

  @override
  String get settingsPmPermissiveSubtitle =>
      'Läs in .milk-filer som har skriptfel';

  @override
  String get accountTitle => 'Konto';

  @override
  String get accountSubtitle => 'Spara och synka ditt bibliotek';

  @override
  String get accountAnonymous => 'Anonymt konto';

  @override
  String get accountAnonymousExplain =>
      'Dina favoriter och din historik sparas på servern, men bara den här enheten når dem. Lägg till en e-postadress för att hitta dem igen någon annanstans.';

  @override
  String get accountEmailAttached =>
      'Adressen bekräftad — kontot kan återställas';

  @override
  String get accountEmailPending => 'Adressen är inte bekräftad än';

  @override
  String get accountInsecureStorage =>
      'Enhetens säkra lagring är inte tillgänglig: kontots identifierare sparas okrypterad.';

  @override
  String get accountSaveCta => 'Spara mitt konto';

  @override
  String get accountStatSongs => 'Favoritlåtar';

  @override
  String get accountStatAlbums => 'Favoritalbum';

  @override
  String get accountStatPlays => 'Uppspelningar';

  @override
  String get accountCreatedLabel => 'Skapat';

  @override
  String get accountSignOut => 'Logga ut';

  @override
  String get accountRevoke => 'Logga ut överallt';

  @override
  String get accountRevokeSubtitle => 'Loggar ut alla andra enheter';

  @override
  String get accountRevokeBody =>
      'Alla andra enheter loggas ut. Den här förblir inloggad.';

  @override
  String get accountRevokeDone => 'Andra enheter utloggade';

  @override
  String get accountDelete => 'Radera mitt konto';

  @override
  String get accountDeleteSubtitle =>
      'Raderar kontot och dess data på servern. Går inte att ångra.';

  @override
  String accountDeleteBody(int items, int lists) {
    return '$items favoriter och $lists spellistor raderas från servern. Detta går inte att ångra.';
  }

  @override
  String get accountDeleteKeepsLocal =>
      'Dina nedladdningar och den här enhetens bibliotek påverkas inte.';

  @override
  String get accountDeleteDone => 'Kontot raderat';

  @override
  String get accountSignOutSubtitle =>
      'Enheten börjar om med ett nytt, tomt konto';

  @override
  String get accountSignOutTitle => 'Logga ut?';

  @override
  String accountSignOutBody(String email) {
    return 'Du kan komma tillbaka till kontot med en kod som skickas till $email.';
  }

  @override
  String get accountSignedOut => 'Utloggad';

  @override
  String get accountNoSignOut => 'Utloggning är inte tillgänglig';

  @override
  String get accountNoSignOutSubtitle =>
      'Utan e-postadress skulle kontot gå förlorat för alltid.';

  @override
  String get accountDetach => 'Koppla bort adressen';

  @override
  String get accountDetachSubtitle =>
      'Kontot blir anonymt igen, inga data raderas';

  @override
  String get accountDetachBody =>
      'Utan adress går kontot inte längre att hitta från en annan enhet.';

  @override
  String get accountDetachDone => 'Adressen bortkopplad';

  @override
  String get accountOffline => 'Kontot är inte tillgängligt offline';

  @override
  String get accountEmailTitle => 'E-postadress';

  @override
  String get accountEmailExplain =>
      'Vi skickar en 6-siffrig kod för att bekräfta adressen. Den används bara för att återställa ditt konto.';

  @override
  String get accountEmailLabel => 'E-postadress';

  @override
  String get accountCodeTitle => 'Bekräftelsekod';

  @override
  String accountCodeExplain(String email) {
    return 'Kod skickad till $email. Den gäller i 10 minuter.';
  }

  @override
  String get accountCodeLabel => '6-siffrig kod';

  @override
  String get accountSendCode => 'Skicka koden';

  @override
  String get accountVerify => 'Bekräfta';

  @override
  String get accountResend => 'Skicka koden igen';

  @override
  String accountResendIn(int n) {
    return 'Skicka igen om $n s';
  }

  @override
  String get accountCheckSpam =>
      'Mejlet kan ta en minut — kolla även skräpposten.';

  @override
  String get accountErrorInvalidEmail => 'Ogiltig adress';

  @override
  String get accountErrorTooMany =>
      'För många förfrågningar, försök igen om några minuter';

  @override
  String get accountErrorInvalidCode => 'Fel eller utgången kod';

  @override
  String get accountErrorCodeLength => 'Koden har 6 siffror';

  @override
  String get albumOfflinePartial =>
      'Offline – visar det som redan finns på den här enheten';

  @override
  String get accountErrorNetwork => 'Anslutningen misslyckades, försök igen';

  @override
  String get accountMergeTitle => 'Slå ihop det här biblioteket?';

  @override
  String accountMergeBody(String email) {
    return 'Enhetens favoriter och historik läggs till i kontot $email. Det går inte att ångra.';
  }

  @override
  String get accountMergeConfirm => 'Slå ihop';

  @override
  String get accountCarryLocal => 'Behåll den här enhetens favoriter';

  @override
  String accountCarryLocalOn(int n) {
    return 'De $n favoriterna och spellistorna på den här enheten läggs till i kontot.';
  }

  @override
  String get accountCarryLocalOff =>
      'De raderas från enheten och ersätts av kontots. Nedladdade filer behålls.';

  @override
  String get accountDropLocalTitle => 'Radera den här enhetens data?';

  @override
  String get accountCreatedOk => 'Kontot sparat, ditt bibliotek är tryggt';

  @override
  String get accountMergedOk => 'Inloggad — dina lokala favoriter lades till';

  @override
  String get accountSignedInOk => 'Inloggad';

  @override
  String get playlistEntryMissing => 'Filen saknas på den här enheten';

  @override
  String get playlistEntryMissingRestorable => 'Filen saknas — kan hämtas igen';

  @override
  String playlistMissingCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n saknas',
      one: '$n saknas',
    );
    return '$_temp0';
  }

  @override
  String get playlistBackupToAccount => 'Spara till mitt konto';

  @override
  String get playlistBackupSubtitle =>
      'Behåller spellistan även efter en ominstallation';

  @override
  String get playlistBackupUpdate => 'Uppdatera säkerhetskopian';

  @override
  String get playlistBackupUpdateSubtitle =>
      'Ersätter kontots kopia med den här versionen';

  @override
  String get playlistBackupStop => 'Sluta spara';

  @override
  String get playlistBackupStopped => 'Säkerhetskopian borttagen';

  @override
  String get playlistBackupDone => 'Spellistan sparad';

  @override
  String get playlistBackupFailed => 'Kunde inte spara';

  @override
  String get playlistBackupNoAccount => 'Inget konto på den här enheten';

  @override
  String get playlistSyncTooltip => 'Synka med mitt konto';

  @override
  String get playlistSyncRunning => 'Synkar…';

  @override
  String get playlistSyncDone => 'Spellistor synkade';

  @override
  String get playlistSyncPartial => 'Vissa spellistor kunde inte sparas';

  @override
  String get playlistFetchMissing => 'Hämta låtarna som saknas';

  @override
  String get playlistFetchDone => 'Saknade låtar hämtade';

  @override
  String get playlistFetchPartial => 'Vissa låtar kunde inte hämtas';

  @override
  String get playlistEntryFetchFailed => 'Den här låten kunde inte hämtas';

  @override
  String get accountStatPlaylists => 'Spellistor';

  @override
  String get accountSyncNow => 'Synka nu';

  @override
  String get accountSyncAuto => 'Sker av sig själv i bakgrunden';

  @override
  String get accountSyncAnonymous =>
      'Säkerhetskopierat till servern. Lägg till en e-postadress för att synka en annan enhet.';

  @override
  String get accountSyncPending => 'Ändringar väntar på att skickas';

  @override
  String accountSyncLast(String when) {
    return 'Senaste synkning: $when';
  }

  @override
  String get accountSyncDone => 'Synkningen klar';

  @override
  String get accountSyncFailed => 'Synkningen misslyckades, försöker igen';

  @override
  String get podiumFirst => '1:a';

  @override
  String get podiumSecond => '2:a';

  @override
  String get podiumThird => '3:e';

  @override
  String podiumMusicOf(String production, String place, String compo) {
    return 'musik från $production, $place — $compo';
  }

  @override
  String podiumContains(String place, String compo) {
    return 'innehåller $place i $compo';
  }

  @override
  String get podiumBrowserTitle => 'Podier';

  @override
  String get podiumHubBias =>
      'Varje låt räknas en gång, för sin bästa placering.';

  @override
  String get podiumRecentWinners => 'Nya vinnare';

  @override
  String get podiumRecentWinnersSubtitle =>
      'Guld från de två senaste åren, nyaste compon först';

  @override
  String get podiumViaSelf => 'Musikcompon';

  @override
  String get podiumViaSelfSubtitle => 'Låten tävlade själv';

  @override
  String get podiumViaProduction => 'Demosoundtrack';

  @override
  String get podiumViaProductionSubtitle =>
      'Demon eller spelet den ljudsätter placerade sig';

  @override
  String get podiumByKind => 'Efter typ av compo';

  @override
  String get podiumByEra => 'Efter era';

  @override
  String get podiumByParty => 'Efter party';

  @override
  String get podiumByPartySubtitle => 'Partyserier rankade efter medaljer';

  @override
  String get podiumTopArtists => 'Mest belönade artister';

  @override
  String get podiumAll => 'Alla podier';

  @override
  String get podiumAllSubtitle => 'Nyaste compon först, sedan efter placering';

  @override
  String get podiumChipVia => 'Slag';

  @override
  String get podiumChipKind => 'Typ av compo';

  @override
  String get podiumChipSeries => 'Party';

  @override
  String get podiumChipEra => 'Era';

  @override
  String get compoKindTracked => 'Tracked';

  @override
  String get compoKindChip => 'Chip';

  @override
  String get compoKindStreaming => 'Streaming';

  @override
  String get compoKindExecutable => 'Körbar';

  @override
  String get compoKindOldskool => 'Oldskool';

  @override
  String get compoKindCombined => 'Kombinerad';

  @override
  String get compoKindSoundtrack => 'Soundtrack';

  @override
  String get compoKindTrackedHint => 'Trackermoduler: MOD, XM, IT…';

  @override
  String get compoKindChipHint => 'Chipmusik: SID, AY, NES, Game Boy…';

  @override
  String get compoKindStreamingHint => 'Strömmat ljud: MP3, OGG, WAV…';

  @override
  String get compoKindExecutableHint =>
      'Musik skapad av ett pyttelitet program';

  @override
  String get compoKindOldskoolHint =>
      'Gammal hårdvara eller tracked, ingen streaming';

  @override
  String get compoKindCombinedHint => 'Compo utan formatbegränsning';

  @override
  String get compoKindSoundtrackHint =>
      'Musik från en placerad demo eller ett spel';

  @override
  String podiumDecadeLabel(String decade) {
    return '$decade-talet';
  }

  @override
  String get podiumSortPodium => 'Nyaste compon först';

  @override
  String get competitionEmpty => 'Den här tävlingen har inga bidrag';

  @override
  String get competitionEntryNoMusic =>
      'Ingen musik i katalogen för det här bidraget';

  @override
  String competitionEntryTunes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n låtar',
      one: '$n låt',
    );
    return '$_temp0';
  }

  @override
  String get onboardingSkip => 'Hoppa över';

  @override
  String get onboardingNext => 'Nästa';

  @override
  String get onboardingStart => 'Kom igång';

  @override
  String get onboardingWelcomeTitle => 'Välkommen till Rewamp';

  @override
  String get onboardingWelcomeBody =>
      'En spelare för chiptunes, trackermoduler och spelmusik – Amiga, Atari, C64, konsoler, arkad och PC. Lyssna från de stora onlinearkiven eller öppna dina egna filer.';

  @override
  String onboardingVersion(String version, String build) {
    return 'Version $version (build $build)';
  }

  @override
  String get onboardingExploreTitle => 'Utforska';

  @override
  String get onboardingExploreBody =>
      'Bläddra och sök bland tiotusentals chiptunes och trackermoduler från de stora nätarkiven — efter artist, album, plattform eller party. Tryck för att lyssna, ladda ner för att behålla.';

  @override
  String get onboardingLibraryTitle => 'Ditt bibliotek';

  @override
  String get onboardingLibraryBody =>
      'Spara det du gillar, bygg spellistor och ordna dem i mappar. Nedladdat spelas offline, och biblioteket följer med mellan enheter när du loggat in.';

  @override
  String get onboardingPlayerTitle => 'Spelaren';

  @override
  String get onboardingPlayerBody =>
      'Svep för att byta spår och öppna visualiseringarna: oscilloskop, kanaler, rullande noter, trackerrutnät. Filer med flera låtar visar sina delspår och varje stämma kan tystas för sig.';

  @override
  String get onboardingReplayTitle => 'Introduktion';

  @override
  String get onboardingReplaySubtitle => 'Se introduktionen och rundturen igen';

  @override
  String get settingsPatternTitle => 'Patterns';

  @override
  String get settingsPatternSubtitle =>
      'Trackerrutnät: färger, kolumner, rullning';

  @override
  String get patternOpaqueBg => 'Ogenomskinlig bakgrund';

  @override
  String get patternOpaqueBgSubtitle => 'Döljer omslaget bakom rutnätet';

  @override
  String get commonSave => 'Spara';

  @override
  String get commonImport => 'Importera';

  @override
  String get accountDisplayName => 'Offentligt namn';

  @override
  String get accountDisplayNameNotSet =>
      'Inte angivet — krävs för att publicera en spellista';

  @override
  String get accountDisplayNameHint => 'Namnet du vill krediteras under.';

  @override
  String get accountDisplayNameChangeWarning =>
      'Att ändra det skickar alla dina publicerade spellistor tillbaka till granskning.';

  @override
  String get accountDisplayNameTaken => 'Namnet är upptaget. Välj ett annat.';

  @override
  String get accountDisplayNameLength => 'Mellan 2 och 40 tecken.';

  @override
  String get accountDisplayNameSaved => 'Offentligt namn sparat';

  @override
  String accountDisplayNameBackInReview(int n) {
    return 'Spellistor som skickats tillbaka till granskning: $n';
  }

  @override
  String get playlistPublish => 'Gör offentlig';

  @override
  String get playlistPublishSubtitle => 'Begär publicering (granskas först)';

  @override
  String get playlistPublishTitle => 'Publicera den här spellistan?';

  @override
  String get playlistPublishBody =>
      'Efter godkännande syns den för alla, krediterad till ditt offentliga namn. Omslaget kommer från låtarna.';

  @override
  String get playlistPublishCta => 'Begär';

  @override
  String get playlistPublishSubmitted => 'Skickad till granskning';

  @override
  String get playlistPublishPending => 'Väntar på godkännande';

  @override
  String get playlistPublishApproved => 'Offentlig';

  @override
  String playlistPublishRejected(String reason) {
    return 'Nekad: $reason';
  }

  @override
  String get playlistPublishRejectedShort => 'Nekad';

  @override
  String get playlistPublishNeedName => 'Välj namnet du vill krediteras under';

  @override
  String get playlistPublishNeedTracks =>
      'Det krävs minst 5 låtar för att publicera';

  @override
  String get playlistPublishHasLocal =>
      'Filer från din enhet kan inte publiceras — andra kan inte spela dem';

  @override
  String get playlistPublishTooManyPending =>
      'Du har redan 3 spellistor som väntar på godkännande';

  @override
  String get playlistPublishRefused =>
      'Publiceringen nekades: kontrollera låtarna och de väntande begärandena';

  @override
  String get playlistPublishFailed => 'Publiceringen misslyckades';

  @override
  String get playlistPublishWithdrawn => 'Spellistan är privat igen';

  @override
  String get playlistUnpublish => 'Gör privat';

  @override
  String get playlistUnpublishSubtitle =>
      'Tar bort den från de offentliga spellistorna';

  @override
  String get playlistRenamePublishedTitle =>
      'Byta namn på en publicerad spellista?';

  @override
  String get playlistRenamePublishedBody =>
      'Det är namnet som granskas: byter du det skickas spellistan tillbaka till granskning och avpubliceras under tiden. Att lägga till eller ordna om låtar gör det inte.';

  @override
  String playlistByAuthor(String author) {
    return 'av $author';
  }

  @override
  String get settingsSpectrumMode => 'Spektrumläge';

  @override
  String get settingsSpectrumModeStandard => 'Standard';

  @override
  String get settingsSpectrumModeColored => 'Färgad';

  @override
  String get settingsSpectrumModeBeam => 'Stråle';

  @override
  String get settingsSpectrumModeLine => 'Linje';

  @override
  String get settingsSpectrumModeRing => 'Ring';

  @override
  String get settingsPianoMode => 'Pianots utseende';

  @override
  String get settingsPianoModeRoll => 'Klaviaturer';

  @override
  String get settingsPianoModeFalling => 'Fallande noter';

  @override
  String get settingsPianoColor => 'Färger';

  @override
  String get settingsPianoColorVoice => 'Per stämma';

  @override
  String get settingsPianoColorInstrument => 'Per instrument';

  @override
  String get settingsPianoGlow => 'Glöd på anslagna tangenter';

  @override
  String get settingsPianoLighting => 'Ljus och skuggor på tangenterna';

  @override
  String get settingsPianoVoiceNames => 'Stämmornas namn';

  @override
  String get featuredAdditionsHeader => 'Nytt i katalogen';

  @override
  String get featuredAdditionsCard => 'Nyss tillagd';

  @override
  String get featuredAdditionsPlaylist => 'De nyss tillagda låtarna';

  @override
  String get releaseNotesTitle => 'Nyheter';

  @override
  String get releaseNotesDataReset =>
      'Lokala data nollställdes för den här versionen. Bibliotek och spellistor byggs upp från kontot; nedladdningar får göras om.';

  @override
  String get releaseNotesDismiss => 'Fortsätt';

  @override
  String get pmManagePresets => 'Hantera presets';

  @override
  String get pmPickTooltip => 'Välj en preset';

  @override
  String get pmPickFilter => 'Filtrera presets';

  @override
  String get pmSourceTooltip => 'Presetkälla';

  @override
  String get pmAddToPlaylistTooltip => 'Lägg till preset i en spellista';

  @override
  String pmSlowPresetDropped(String name) {
    return '”$name” är för tungt för den här enheten och har lagts åt sidan.';
  }

  @override
  String get pmSlowDeviceTitle => 'Den här enheten är för långsam';

  @override
  String get pmSlowDeviceOff =>
      'Visualiseringen stängdes av: enheten klarar inte Milkdrop-presets.';

  @override
  String settingsPmSlowPresets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count presets åsidosatta',
      one: '$count preset åsidosatt',
    );
    return '$_temp0';
  }

  @override
  String get settingsPmSlowPresetsSubtitle =>
      'För långsamma på den här enheten. De hoppas över.';

  @override
  String get settingsPmSlowPresetsRestore => 'Återställ';

  @override
  String get pmSourceBundled => 'Inbyggda presets';

  @override
  String get pmSourceImports => 'Mina importer';

  @override
  String get pmSourceAll => 'Alla presets';

  @override
  String pmPresetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count presets',
      one: '$count preset',
    );
    return '$_temp0';
  }

  @override
  String get pmNewPlaylist => 'Ny spellista…';

  @override
  String get pmPlaylistName => 'Spellistans namn';

  @override
  String get pmAddedToPlaylist => 'Tillagd i spellistan';

  @override
  String get pmAlreadyInPlaylist => 'Finns redan i spellistan';

  @override
  String get pmTabPacks => 'Packs';

  @override
  String get pmTabBrowse => 'Bläddra';

  @override
  String get pmTabPlaylists => 'Spellistor';

  @override
  String get pmTabPopular => 'Populärt';

  @override
  String get pmTabSetAside => 'Åsidosatta';

  @override
  String get pmSetAsideEmpty =>
      'Inget åsidosatt. Här hamnar presets som får enheten under 6 fps.';

  @override
  String get pmSetAsideRestoreAll => 'Återställ alla';

  @override
  String get pmInstall => 'Installera';

  @override
  String get pmInstallQueued => 'Installation köad';

  @override
  String get pmUninstall => 'Avinstallera';

  @override
  String get pmUninstalled => 'Pack borttaget';

  @override
  String get pmUse => 'Använd';

  @override
  String get pmDefaultPackBanner => 'Rekommenderat startpack';

  @override
  String pmLicense(String license) {
    return 'Licens: $license';
  }

  @override
  String get pmPacksOffline => 'Servern kan inte nås';

  @override
  String get pmSearchPresets => 'Sök presets…';

  @override
  String get pmPlayNow => 'Spela nu';

  @override
  String get pmDownloadAction => 'Ladda ner';

  @override
  String get pmDownloaded => 'Preset nedladdad';

  @override
  String get pmDownloadFailed => 'Nedladdningen misslyckades';

  @override
  String pmPreviewing(String name) {
    return 'Spelar: $name';
  }

  @override
  String get pmLocalSection => 'Mina spellistor';

  @override
  String get pmCuratedSection => 'Rewamp-spellistor';

  @override
  String get pmImportPlaylist => 'Ladda ner och använd';

  @override
  String get pmPlaylistImported => 'Spellistan är klar';

  @override
  String get pmImportFiles => 'Importera filer…';

  @override
  String pmImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count presets importerade',
      one: '$count preset importerad',
      zero: 'Ingen preset importerad',
    );
    return '$_temp0';
  }

  @override
  String get pmPresetsImported => 'Presets tillagda i projectM-biblioteket';

  @override
  String get pmNoPlaylists => 'Inga preset-spellistor ännu';

  @override
  String get pmSourceApplied => 'Presetkälla tillämpad';

  @override
  String get pmPlaylistEmpty => 'Den här spellistan är tom';

  @override
  String get pmDays7 => '7 dagar';

  @override
  String get pmDays30 => '30 dagar';

  @override
  String get pmDays365 => '1 år';

  @override
  String pmUsesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spelningar',
      one: '$count spelning',
    );
    return '$_temp0';
  }

  @override
  String get pmInstallFailed => 'Installationen misslyckades';

  @override
  String get pmSingleDownloads => 'Enskilda nedladdningar';

  @override
  String pmAvailableIn(String pack) {
    return 'Finns i $pack';
  }

  @override
  String get pmCleanUp => 'Rensa';

  @override
  String pmCleanedUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count presets borttagna',
      one: '$count preset borttagen',
      zero: 'Inget att rensa',
    );
    return '$_temp0';
  }

  @override
  String get pmLockAction => 'Lås denna preset';

  @override
  String get pmUnlockAction => 'Lås upp preset';

  @override
  String get pmOrderRandom => 'Blanda presets';

  @override
  String get pmOrderSequential => 'Presets i ordning';

  @override
  String get pmUpdateAvailable => 'Uppdatering tillgänglig';

  @override
  String get pmUpdate => 'Uppdatera';

  @override
  String get pmSelectAll => 'Markera alla';

  @override
  String get pmSelectNone => 'Avmarkera alla';

  @override
  String pmSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count markerade',
      one: '$count markerad',
      zero: 'Inget markerat',
    );
    return '$_temp0';
  }

  @override
  String get pmUnusedTextures => 'Oanvända texturer';

  @override
  String pmTexturesFreed(String size) {
    return '$size frigjort';
  }

  @override
  String pmTexturesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count texturer',
      one: '$count textur',
    );
    return '$_temp0';
  }

  @override
  String get browseCharts => 'Topplistor';

  @override
  String get chartsGlobal => 'Globalt';

  @override
  String get chartsByCollection => 'Per samling';

  @override
  String get chartsTopSongs => 'Topplåtar';

  @override
  String get chartsTopAlbums => 'Toppalbum';

  @override
  String get chartsRewampSection => 'Top rewamp';

  @override
  String get chartsPublishedSection => 'Publicerade listor';

  @override
  String chartsUpdated(String date) {
    return 'Uppdaterad $date';
  }

  @override
  String get chartsSource => 'Källa';

  @override
  String get settingsMidiSynth => 'MIDI-synt';

  @override
  String get settingsMidiSynthAuto => 'Automatiskt (MT-32 när filen begär det)';

  @override
  String get settingsMidiSynthSoundfont => 'SoundFont (FluidLite)';

  @override
  String get settingsMidiSynthMt32 => 'Roland MT-32 (emulering)';

  @override
  String get settingsMt32Section => 'Roland MT-32-emulering';

  @override
  String get settingsMt32RomsTitle => 'MT-32-ROM:ar';

  @override
  String get settingsMt32RomsMissing =>
      'Ingen användbar ROM-uppsättning — importera control- och PCM-ROM från en MT-32 eller CM-32L';

  @override
  String settingsMt32RomsActive(String set) {
    return 'Aktiv uppsättning: $set';
  }

  @override
  String get settingsMt32Import => 'Importera ROM-filer…';

  @override
  String get settingsMt32ImportSubtitle =>
      'Control- + PCM-ROM (.rom/.bin), MAME-halvor accepteras. ROM:ar följer inte med appen.';

  @override
  String settingsMt32ImportRejected(String name) {
    return '$name är ingen känd MT-32-/CM-32L-ROM';
  }

  @override
  String settingsMt32ImportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ROM-filer importerade',
      one: '$count ROM-fil importerad',
    );
    return '$_temp0';
  }

  @override
  String get settingsMt32Model => 'Modell';

  @override
  String get settingsMt32ModelAuto => 'Automatiskt (CM-32L om tillgänglig)';

  @override
  String get settingsMt32Reverb => 'Reverb';

  @override
  String get engineDescMt32 =>
      'Roland MT-32-/CM-32L-emulering för MIDI (.mid/.midi/.kar/.rmi)';

  @override
  String get miniWindowEnter => 'Minispelare';

  @override
  String get miniWindowExit => 'Tillbaka till huvudfönstret';

  @override
  String get miniWindowIdle => 'Inget spelas';

  @override
  String get settingsAlwaysOnTopTitle => 'Alltid överst';

  @override
  String get settingsAlwaysOnTopSubtitle =>
      'Håller fönstret ovanpå alla andra — både huvudfönstret och minispelaren';

  @override
  String get windowAlwaysOnTopOn => 'Alltid överst: på';

  @override
  String get miniWindowCoverFill => 'Zooma omslaget så att det fyller ytan';

  @override
  String get miniWindowCoverFit => 'Visa hela omslaget';

  @override
  String get libraryFileMissing => 'Filen saknas';

  @override
  String get settingsPlayStartSection => 'Starta uppspelning';

  @override
  String get settingsPlayStartInApp => 'Tryck på ett spår i appen';

  @override
  String get settingsPlayStartInAppHint =>
      'Ett långt tryck (högerklick) erbjuder alltid valet.';

  @override
  String get settingsPlayStartExternal => 'Fil öppnad från systemet';

  @override
  String get settingsPlayStartExternalHint =>
      'Dubbelklick, ”Öppna med”, släpp på appens ikon.';

  @override
  String get settingsPlayStartAsk => 'Fråga';

  @override
  String get settingsLaunchWindow => 'Vid start';

  @override
  String get settingsLaunchWindowNormal => 'Vanligt fönster';

  @override
  String get settingsLaunchWindowMini => 'Minispelare';

  @override
  String get settingsLaunchWindowLast => 'Som vid stängning';

  @override
  String get miniWindowQuit => 'Avsluta Rewamp';

  @override
  String get miniWindowCompact => 'Kompakt minispelare';

  @override
  String get settingsMidiSynthOpl3 => 'OPL3 FM (AdLib / Sound Blaster)';

  @override
  String get settingsMidiSynthOpn2 => 'OPN2 FM (Mega Drive / Genesis)';

  @override
  String get settingsEngineAdlmidiSubtitle =>
      'MIDI och DOS-spelmusik på ett emulerat OPL3-chip';

  @override
  String get settingsEngineOpnmidiSubtitle =>
      'MIDI på ett emulerat OPN2- / OPNA-chip (Mega Drive, PC-98)';

  @override
  String get settingsAdlBank => 'Instrumentbank';

  @override
  String get settingsAdlEmulator => 'Emulator';

  @override
  String get settingsAdlChips => 'Emulerade chip';

  @override
  String get settingsAdlVolumeModel => 'Volymmodell';

  @override
  String get settingsAdlVolumeGeneric => 'Generisk';

  @override
  String get settingsAdlSoftPan => 'Mjuk panorering';

  @override
  String get engineDescAdlmidi =>
      'MIDI, XMI, DMX MUS, HMI/HMP på ett emulerat OPL3-chip (AdLib / Sound Blaster)';

  @override
  String get engineDescOpnmidi =>
      'MIDI på ett emulerat OPN2- (Mega Drive) eller OPNA-chip (PC-98)';

  @override
  String get fmBanksBuiltIn => 'Inbyggda';

  @override
  String get fmBanksImported => 'Importerade';

  @override
  String get fmBanksFilterHint => 'Filtrera efter namn';

  @override
  String get fmBanksNoMatch => 'Ingen bank matchar';

  @override
  String get fmBanksImportedEmpty =>
      'Inga importerade banker ännu. Släpp en .wopl- eller .wopn-fil på fönstret, öppna den med Rewamp eller importera den här.';

  @override
  String fmBankImported(String name, String engine) {
    return 'Banken ”$name” importerad och vald för $engine';
  }

  @override
  String fmBankImportInvalid(String name) {
    return '”$name” är ingen WOPL- eller WOPN-bank';
  }

  @override
  String fmBankDeleteConfirm(String name) {
    return 'Ta bort banken ”$name”?';
  }

  @override
  String get fmBanksImportTile => 'Importera banker…';

  @override
  String fmBanksImportSubtitle(String ext) {
    return '$ext-filer (från Wohlstands bankredigerare eller samlingar). Filhuvudet avgör; importerade banker tar du bort i banklistan.';
  }

  @override
  String get fmEmuAccuracyVeryHigh => 'Mycket exakt';

  @override
  String get fmEmuAccuracyGood => 'Exakt';

  @override
  String get fmEmuAccuracyApproximate => 'Ungefärlig';

  @override
  String get fmEmuCpuLight => 'Snabb';

  @override
  String get fmEmuCpuMedium => 'Måttlig CPU-last';

  @override
  String get fmEmuCpuHeavy => 'CPU-krävande';

  @override
  String settingsDefaultFor(String format) {
    return 'Standardspelare för $format';
  }

  @override
  String get settingsDefaultForActive => 'Den här motorn spelar formatet';

  @override
  String settingsDefaultForSet(String section) {
    return 'Tryck för att spela formatet med den här motorn – alla val finns också under ”$section”';
  }

  @override
  String get settingsDecoderDosMidi => 'MIDI från DOS-spel (XMI, MUS, HMI…)';

  @override
  String get playWithTitle => 'Spela med…';

  @override
  String playWithAuto(String engine) {
    return 'Automatiskt ($engine)';
  }

  @override
  String get playWithPlayingNow => 'Spelas nu';

  @override
  String get playWithRemember => 'Kom ihåg valet';

  @override
  String get playWithRememberOn => 'Varje gång filen (eller albumet) spelas';

  @override
  String get playWithRememberOff => 'Bara för den här uppspelningen';

  @override
  String get playWithScopeFile => 'Den här filen';

  @override
  String get playWithScopeAlbum => 'Hela albumet';

  @override
  String get playWithApply => 'Spela';

  @override
  String playWithCurrent(String engine) {
    return 'Motor: $engine';
  }

  @override
  String get settingsForgetPlayWith => 'Glöm valen för ”Spela med…”';

  @override
  String settingsForgetPlayWithSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sparade val',
      one: '$count sparat val',
      zero: 'Inga sparade val',
    );
    return '$_temp0';
  }

  @override
  String get settingsForgetPlayWithBody =>
      'Allt som har sparats för en fil eller ett album (motor, bank, SoundFont, modell) glöms: de spelas igen med standardvärdena.';

  @override
  String get playWithBank => 'Instrumentbank';

  @override
  String playWithBankDefault(String name) {
    return 'Inställningarnas bank ($name)';
  }

  @override
  String get fmBankInUseTitle => 'Banken används';

  @override
  String fmBankInUseIntro(String name) {
    return '”$name” är vald för:';
  }

  @override
  String fmBankInUseFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filer',
      one: '$count fil',
    );
    return '$_temp0';
  }

  @override
  String fmBankInUseAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count album',
      one: '$count album',
    );
    return '$_temp0';
  }

  @override
  String get fmBankInUseOutro =>
      'De spelas igen med bankinställningen för motorn. Ta bort ändå?';

  @override
  String playWithSoundfontDefault(String name) {
    return 'Inställningarnas SoundFont ($name)';
  }

  @override
  String playWithMt32Default(String model) {
    return 'Inställning: $model';
  }

  @override
  String get playWithOptionSetting => 'Inställning';

  @override
  String get soundfontInUseTitle => 'SoundFonten används';

  @override
  String get soundfontInUseOutro =>
      'De spelas igen med SoundFonten från inställningarna. Ta bort ändå?';

  @override
  String get playWithTitleAlbum => 'Spela albumet med…';

  @override
  String get playWithSave => 'Spara';

  @override
  String get shortcutsTitle => 'Tangentbordskortkommandon';

  @override
  String get shortcutsSubtitle =>
      'Tangenter för uppspelning, visualisering och fönster';

  @override
  String get shortcutsHint =>
      'Enskilda tangenter ignoreras när ett textfält har fokus. Visualiseringstangenterna fungerar bara när visualiseringen visas.';

  @override
  String get shortcutsGroupTransport => 'Uppspelning';

  @override
  String get shortcutsGroupVisualizer => 'Visualisering';

  @override
  String get shortcutsGroupWindow => 'Fönster och navigering';

  @override
  String get shortcutsKeySpace => 'Blanksteg';

  @override
  String get shortcutsKeyEscape => 'Esc';

  @override
  String get shortcutPlayPause => 'Spela / pausa';

  @override
  String get shortcutPrevTrack => 'Föregående spår';

  @override
  String get shortcutNextTrack => 'Nästa spår';

  @override
  String get shortcutSeekBack10 => '10 sekunder bakåt';

  @override
  String get shortcutSeekForward10 => '10 sekunder framåt';

  @override
  String get shortcutSeekBack60 => '1 minut bakåt';

  @override
  String get shortcutSeekForward60 => '1 minut framåt';

  @override
  String get shortcutSeekPercent => 'Hoppa till 0 %…90 % av spåret';

  @override
  String get shortcutRepeat => 'Upprepningsläge';

  @override
  String get shortcutShuffle => 'Slumpa';

  @override
  String get shortcutFavorite => 'Favorit';

  @override
  String get shortcutSpeedDown => 'Långsammare';

  @override
  String get shortcutSpeedUp => 'Snabbare';

  @override
  String get shortcutSpeedReset => 'Normal hastighet';

  @override
  String get shortcutVizNext => 'Nästa visualisering';

  @override
  String get shortcutVizPrev => 'Föregående visualisering';

  @override
  String get shortcutVizControls => 'Visa visualiseringens kontroller';

  @override
  String get shortcutPmNext => 'projectM: nästa preset';

  @override
  String get shortcutPmPrev => 'projectM: föregående preset';

  @override
  String get shortcutPmLock => 'projectM: lås presetet';

  @override
  String get shortcutPmRandom => 'projectM: slumpad ordning';

  @override
  String get shortcutPmPicker => 'projectM: presetlista';

  @override
  String get shortcutMiniWindow => 'Minispelare';

  @override
  String get shortcutMiniViz => 'Minispelare med visualisering';

  @override
  String get shortcutAlwaysOnTop => 'Alltid överst';

  @override
  String get shortcutPlayer => 'Öppna / stäng spelaren';

  @override
  String get shortcutEscape => 'Stäng den översta panelen';

  @override
  String get shortcutQueue => 'Köpanel';

  @override
  String get shortcutSearch => 'Sök';

  @override
  String get shortcutTabs => 'Flikar, i sidofältets ordning';

  @override
  String get shortcutOpenFiles => 'Öppna filer…';

  @override
  String get shortcutLinkFolder => 'Länka en mapp…';

  @override
  String get shortcutInfo => 'Spårinformation';

  @override
  String get shortcutSettings => 'Inställningar';

  @override
  String get shortcutFullscreen => 'Helskärm';

  @override
  String get shortcutHelp => 'Den här listan';

  @override
  String get navHelp => 'Hjälp';

  @override
  String get helpTitle => 'Hjälp';

  @override
  String get helpDocsTitle => 'Onlinedokumentation';

  @override
  String get helpDocsSubtitle =>
      'Steg-för-steg-guider med skärmbilder på rewamp.app (på engelska)';

  @override
  String get sleepTimerTitle => 'Insomningstimer';

  @override
  String get sleepTimerExplain =>
      'Uppspelningen pausas efter vald tid och tonas ut under de sista 30 sekunderna.';

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuter',
      one: '$count minut',
    );
    return '$_temp0';
  }

  @override
  String sleepTimerRemainingMinutes(int count) {
    return '$count min';
  }

  @override
  String sleepTimerRemainingSeconds(int count) {
    return '$count s';
  }

  @override
  String sleepTimerActiveRemaining(String time) {
    return 'Återstår: $time';
  }

  @override
  String get sleepTimerOff => 'Stäng av';

  @override
  String get sleepTimerEnded =>
      'Insomningstimern är slut — uppspelningen pausad';

  @override
  String get sleepTimerNothingToPlay =>
      'Inga nyligen spelade låtar att börja med';

  @override
  String get releaseNotesV15Famitracker =>
      'FamiTracker-moduler (.ftm, .0cc, .dnm) spelas nu med Dn-FamiTrackers egen motor — ljudet som kompositören hörde — med spår, stämmor, mönster och inbyggd hastighet. Furnace finns kvar under ”Spela med…”.';

  @override
  String get releaseNotesV15Radio =>
      'Spellistor: knapparna Radio och Överraskning i varje lista, och på spellisteskärmen för att spela ur alla på en gång.';

  @override
  String get releaseNotesV15Fades =>
      'Inställningar → Motorer: välj hur länge NSF-musik i Game Music Emu tonas ut, och HES/SGC-musik i NEZplug tonas nu ut i stället för att tvärstanna.';

  @override
  String get releaseNotesV15Notes =>
      'Visualiseringar: en ton som slås an igen på samma tonhöjd visas nu som en ny ton i notvy, piano och mönstervy (NES och dess expansionschip).';

  @override
  String get releaseNotesV15Playlists =>
      'M3U-spellistor: de öppnas direkt från filbläddraren; album, artist och kompositör från deras huvud visas, och en spellista med ett enda GBS-spår spelar rätt spår.';

  @override
  String get releaseNotesV15Intro =>
      'Inställningar → Allmänt: ett nytt alternativ hoppar över startintrot.';

  @override
  String get releaseNotesV15Fixes =>
      'Åtgärdat: favoriter som ångrade sig själva efter en synkronisering, Square 2-oscilloskopet för GBA-musik (GSF) som även visade Wave-kanalen, SID-filtret som kom tillbaka efter tillbakaspolning, bokstäver med accent i AdLib-titlar och -upphovspersoner, och den saknade artisten i spelaren för chipmusikfiler som anger en.';

  @override
  String get releaseNotesV15EngineFixes =>
      'Även åtgärdat: GBA-oscilloskopen följer ljudet, NES-samplingar (DPCM) kapas inte längre i oscilloskopet för VGM-filer, och Furnace-låtar spelas inte längre för långsamt eller med fel tonhöjdsglidningar när Furnace-trackern är installerad på samma dator.';

  @override
  String get releaseNotesV15Platforms =>
      'Android: toner och oscilloskop i takt med ljudet och mjuka igen med Dolby Atmos; i länkade mappar visar NSF- och GBS-filer alla sina spår, .vgz-filer öppnas och låtar från arkiv stannar i spellistor efter att cachen tömts. Android och Linux: PSF-samlingar vars bibliotek har andra versaler och gemener spelas nu.';

  @override
  String get settingsRenderBackend => 'Renderingsmotor';

  @override
  String get settingsRenderBackendAuto => 'Automatiskt';

  @override
  String get settingsRenderBackendAutoHint =>
      'Impeller på Mac med Apple Silicon, Skia på Intel-Mac';

  @override
  String get settingsRenderBackendImpellerHint =>
      'Modern rendering, full glaseffekt. Kan förvränga text på vissa Intel-Mac.';

  @override
  String get settingsRenderBackendSkiaHint =>
      'Klassisk rendering, säkrare på Intel-Mac. Förenklad glaseffekt.';

  @override
  String settingsRenderBackendActive(String name) {
    return 'Aktiv: $name';
  }

  @override
  String get settingsRenderBackendRestart => 'Gäller från nästa start';

  @override
  String get carPlayNext => 'Nästa spår';

  @override
  String get carPlayPrevious => 'Föregående spår';

  @override
  String get settingsCarPlayCreditTitle => 'CarPlay & Siri';

  @override
  String get settingsCarPlayCreditSubtitle =>
      'Ursprungligt bidrag: Heine Kastbjerg (bstrr)';

  @override
  String get liveTitle => 'Live';

  @override
  String livePill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count online',
      one: '$count online',
    );
    return '$_temp0';
  }

  @override
  String liveSubOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personer på Rewamp just nu',
      one: '$count person på Rewamp just nu',
    );
    return '$_temp0';
  }

  @override
  String liveSubListening(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lyssnar',
      one: '$count lyssnar',
    );
    return '$_temp0';
  }

  @override
  String get liveBucketNow => 'Spelas nu';

  @override
  String get liveBucketHour => 'Den här timmen';

  @override
  String get liveBucketToday => 'Tidigare i dag';

  @override
  String liveNListening(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lyssnar',
      one: '$count lyssnar',
    );
    return '$_temp0';
  }

  @override
  String liveNPlays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppspelningar',
      one: '$count uppspelning',
    );
    return '$_temp0';
  }

  @override
  String get liveEmpty => 'Inget att visa än.';

  @override
  String get livePrivacy => 'Anonymt: bara spår, aldrig vem som lyssnar.';

  @override
  String get liveUnavailable => 'Inte tillgängligt än.';

  @override
  String get settingsShareListeningTitle => 'Visa mina uppspelningar i Live';

  @override
  String get settingsShareListeningSubtitle =>
      'Dina uppspelningar räknas fortfarande i din statistik och topplistorna; de listas bara aldrig i Live.';

  @override
  String get settingsLiveShowSelfTitle =>
      'Se även mina egna uppspelningar i Live';

  @override
  String get settingsLiveShowSelfSubtitle =>
      'Live utelämnar normalt det du själv lyssnar på. Detta ändrar bara vad du ser, inte vad andra ser.';

  @override
  String get shortcutVizInfo => 'Visa spårets och presetens namn';

  @override
  String get handoffTitle => 'Fortsätt där du slutade';

  @override
  String get handoffResume => 'Återuppta här';

  @override
  String get handoffDismiss => 'Avfärda';

  @override
  String get handoffGone => 'De här spåren är inte längre tillgängliga.';

  @override
  String get statsRhythm => 'Lyssningsrytm';

  @override
  String get statsFavHour => 'Favorittimme';

  @override
  String get statsFavDay => 'Favoritdag';

  @override
  String get statsRecordDay => 'Rekorddag';

  @override
  String get statsStreakCurrent => 'Nuvarande svit';

  @override
  String get statsStreakLongest => 'Längsta svit';

  @override
  String statsDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar',
      one: '$count dag',
    );
    return '$_temp0';
  }

  @override
  String get statsDiscovery => 'Upptäckter';

  @override
  String get statsNewTracks => 'Nya spår';

  @override
  String get statsNewArtists => 'Nya artister';

  @override
  String get statsNewAlbums => 'Nya album';

  @override
  String get statsDiscoveryShare => 'Uppspelningar av nya spår';

  @override
  String get statsByPlatform => 'Per plattform';

  @override
  String get statsVsPrevious => 'jämfört med föregående period';

  @override
  String get statsHabits => 'Så lyssnar du';

  @override
  String get statsAvgPlay => 'Genomsnittlig uppspelning';

  @override
  String get statsCompleted => 'Spelade till slutet';

  @override
  String get statsOnRepeat => 'På repeat';

  @override
  String get statsTop10Share => 'Andel för dina 10 främsta artister';

  @override
  String get statsByEra => 'Per epok';

  @override
  String get statsByDevice => 'Per enhet';

  @override
  String get statsPodiumPlays => 'Uppspelningar av prisbelönta spår';

  @override
  String get liveOnlyYou => 'det är du';

  @override
  String get liveIncludingYou => 'inklusive dig';

  @override
  String get vizLayoutSolo => 'Visa bara den här visualiseringen';

  @override
  String get vizLayoutShowAll => 'Visa alla visualiseringar';

  @override
  String get settingsVizLayoutReset => 'Återställ visualiseringarnas layout';

  @override
  String get settingsVizLayoutHint =>
      'Kombinera flera visualiseringar: dra en visualiseringsknapp till vyn. Håll en visualisering nedtryckt för att flytta den och dra den ut ur vyn för att ta bort den.';

  @override
  String get quizTitle => 'Blindtest';

  @override
  String get quizPlay => 'Spela';

  @override
  String get quizStart => 'Starta';

  @override
  String get quizNext => 'Nästa';

  @override
  String get quizSeeResult => 'Se resultatet';

  @override
  String quizRules(int count, int seconds) {
    return '$count klipp. Du har $seconds s per klipp: ju snabbare du svarar, desto fler poäng. Tangenterna 1 till 4 svarar, Enter går vidare.';
  }

  @override
  String quizIntroShort(int count, int seconds) {
    return '$count klipp på $seconds s, fyra svar vardera. Ju snabbare du svarar, desto fler poäng.';
  }

  @override
  String get quizSeriesGames => 'Retrospel';

  @override
  String get quizSeriesScene => 'Demoscen och trackers';

  @override
  String get quizSeriesMicro8 => '8-bitarsdatorer';

  @override
  String get quizSeriesMicro16 => '16-bitarsdatorer';

  @override
  String get quizSeriesHintGames => 'Konsoler och arkad: gissa spelet';

  @override
  String get quizSeriesHintScene =>
      'Prisbelönta låtar från demopartyn: gissa låten, kompositören eller demot';

  @override
  String get quizSeriesHintMicro8 =>
      'C64, Atari XL, ZX Spectrum: gissa låten eller kompositören';

  @override
  String get quizSeriesHintMicro16 =>
      'Atari ST och Amiga: gissa spelet, låten eller kompositören';

  @override
  String get quizNoStats =>
      'Spela en daglig serie för att starta din statistik.';

  @override
  String quizStGood(int correct, int total) {
    return 'rätta svar ($correct / $total)';
  }

  @override
  String get quizStPoints => 'poäng';

  @override
  String get quizStDone => 'spelade dagliga serier';

  @override
  String quizStStreak(int best) {
    return 'dagar i rad (bästa: $best)';
  }

  @override
  String get quizStPerfect => 'perfekta omgångar';

  @override
  String quizNGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count omgångar',
      one: '$count omgång',
    );
    return '$_temp0';
  }

  @override
  String get quizPreparing => 'Förbereder klippen…';

  @override
  String get quizReady => 'Klippen är klara. Tiden startar med det första.';

  @override
  String quizPrepStep(int done, int total, String mb) {
    return '$done / $total · $mb MB';
  }

  @override
  String get quizJudgeFail => 'Servern svarade inte.';

  @override
  String get quizRetry => 'Försök igen';

  @override
  String get quizRankedNote => 'Den här omgången räknas på topplistan.';

  @override
  String get quizUnranked =>
      'Inte rankad: den här serien bedömdes inte av servern.';

  @override
  String get quizToday => 'I dag';

  @override
  String get quizBackToday => 'I dag';

  @override
  String quizNum(int number) {
    return '#$number';
  }

  @override
  String get quizPrevDay => 'Föregående dag';

  @override
  String get quizNextDay => 'Nästa dag';

  @override
  String quizDayDone(int done, int total) {
    return '$done / $total spelade';
  }

  @override
  String quizRankOf(int rank, int players) {
    return 'plats $rank av $players';
  }

  @override
  String quizCrowd(int players, int pct) {
    return '$players spelare · snitt $pct %';
  }

  @override
  String get quizBoard => 'Resultattavla';

  @override
  String get quizTabToday => 'I dag';

  @override
  String get quizTabDay => 'Den dagen';

  @override
  String get quizTabWeek => '7 dagar';

  @override
  String get quizTabAll => 'Genom tiderna';

  @override
  String get quizBoardSoon => 'Topplistan kommer snart.';

  @override
  String get quizBoardEmpty => 'Ingen har spelat än. Bli först!';

  @override
  String quizBoardFoot(int players, int pct) {
    return '$players spelare · snitt $pct %';
  }

  @override
  String quizBetterThan(int pct) {
    return 'du slog $pct % av spelarna';
  }

  @override
  String get quizAnonPlayer => 'Anonym spelare';

  @override
  String get quizYou => '(du)';

  @override
  String quizShadowRank(int rank) {
    return 'Du skulle ligga på plats $rank. Logga in för att komma med på topplistan.';
  }

  @override
  String get quizSignInBoard => 'Logga in för att synas på topplistan.';

  @override
  String get quizMyStats => 'Mina resultat';

  @override
  String get quizTraining => 'Träning';

  @override
  String get quizTrainingHint =>
      'En slumpvis dragning i det tema du väljer. Inget sparas.';

  @override
  String quizDaily(int number) {
    return 'Daglig serie #$number';
  }

  @override
  String get quizFree => 'Fritt spel';

  @override
  String get quizAllSeries => 'Alla serier';

  @override
  String get quizAskAlbum => 'Vilket spel eller album kommer det här från?';

  @override
  String get quizAskArtist => 'Vem komponerade det här?';

  @override
  String get quizAskTitle => 'Vilken låt är det här?';

  @override
  String get quizAskProduction => 'Vilket demo är det här soundtracket till?';

  @override
  String quizRight(int points) {
    return 'Rätt! +$points';
  }

  @override
  String get quizWrong => 'Fel';

  @override
  String get quizTimeUp => 'Tiden är ute';

  @override
  String get quizPts => 'poäng';

  @override
  String quizScore(int correct, int total) {
    return '$correct / $total rätt';
  }

  @override
  String get quizAlreadyDone =>
      'Redan spelad: det här resultatet är det som räknas.';

  @override
  String get quizPractice => 'Spela igen (träning)';

  @override
  String get quizPracticeNote =>
      'Träningsomgång: resultatet från ditt första försök behålls.';

  @override
  String get quizShare => 'Dela';

  @override
  String get quizCopied => 'Resultatet har kopierats';

  @override
  String get quizSkipped => 'Klippet är inte tillgängligt, hoppades över';

  @override
  String get quizTooFew =>
      'Inte tillräckligt många spelbara klipp för den här serien just nu.';

  @override
  String get quizSignInHint =>
      'Logga in för att spara dina resultat på ditt konto, på alla enheter.';

  @override
  String quizNudge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dagens blindtest: $count serier kvar att spela',
      one: 'Dagens blindtest: $count serie kvar att spela',
    );
    return '$_temp0';
  }

  @override
  String get quizSetHome => 'Daglig påminnelse på Hem';

  @override
  String get quizSetHomeHelp =>
      'En liten länk på Hem-sidan så länge en daglig serie återstår. Blindtest finns kvar i navigeringsfältet.';

  @override
  String get quizPrevMonth => 'Föregående månad';

  @override
  String get quizNextMonth => 'Nästa månad';

  @override
  String get quizCalAllDone => 'Allt spelat den här månaden';

  @override
  String quizCalTodo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serier kvar att spela den här månaden',
      one: '$count serie kvar att spela den här månaden',
    );
    return '$_temp0';
  }

  @override
  String get quizLegendTodo => 'att spela';

  @override
  String get quizLegendDone => 'spelad (resultat)';

  @override
  String get quizCustom => 'Eget quiz';

  @override
  String get quizCustomHint =>
      'Välj serie, plattform, år och frågetyper och dela sedan länken: samma quiz för alla.';

  @override
  String get quizCreate => 'Skapa quizet';

  @override
  String get quizAnother => 'Ny dragning';

  @override
  String get quizEditCriteria => 'Ändra kriterierna';

  @override
  String get quizWholeCatalogue => 'Hela katalogen';

  @override
  String get quizPodiumOnly => 'Bara prisbelönta låtar';

  @override
  String get quizAnyPlatform => 'Inget valt = alla plattformar.';

  @override
  String get quizFSeries => 'Serier';

  @override
  String get quizFSeriesHint => 'Inget markerat = hela katalogen.';

  @override
  String get quizFPlatform => 'Plattformar';

  @override
  String get quizFYears => 'År';

  @override
  String get quizFPodium => 'Tävlingar';

  @override
  String get quizFKinds => 'Frågor';

  @override
  String get quizFLength => 'Längd';

  @override
  String get quizKindNameAlbum => 'Spel eller album';

  @override
  String get quizKindNameArtist => 'Kompositör';

  @override
  String get quizKindNameTitle => 'Låt';

  @override
  String get quizKindNameProduction => 'Demo';

  @override
  String quizNClips(int count) {
    return '$count klipp';
  }

  @override
  String get quizFCollections => 'Eller välj samlingar en i taget';

  @override
  String get quizPickArtists => 'Artister';

  @override
  String get quizPickAlbums => 'Spel / album';

  @override
  String get quizPickGroups => 'Grupper';

  @override
  String get quizPickParties => 'Partyn';

  @override
  String get quizPickChips => 'Ljudkretsar';

  @override
  String get quizPickPublishers => 'Utgivare';

  @override
  String get quizPickGenres => 'Spelgenrer';

  @override
  String get quizPickSearch => 'Sök… (Enter: lägg till alla)';

  @override
  String quizPickAdded(int count) {
    return 'Tillagda: $count';
  }

  @override
  String quizPickCapped(int max) {
    return 'gränsen $max per lista nådd';
  }

  @override
  String get quizPickNone => 'Inget hittades';

  @override
  String get quizPickHint =>
      'Inom en lista: vilken som helst av dem. Mellan listor: alla måste stämma. Valda album läggs till som de är.';

  @override
  String get quizCounting => 'Räknar…';

  @override
  String quizPoolSize(int count) {
    return '$count låtar stämmer: gott om djup. Quizet drar bland de mest spelade.';
  }

  @override
  String quizPoolThin(int count) {
    return 'Bara $count låtar stämmer: lite djup, samma klipp kommer tillbaka ofta.';
  }

  @override
  String quizTooNarrow(int count) {
    return '$count låtar stämmer: inte tillräckligt för ett quiz.';
  }

  @override
  String get quizTooMany =>
      'För många kombinationer: korta ned listorna (högst 12 kombinationer).';

  @override
  String get quizSave => 'Spara';

  @override
  String get quizQuizName => 'Quizets namn';

  @override
  String quizSavedAs(String name) {
    return 'Sparat som ”$name”';
  }

  @override
  String get quizSavedToast => 'Quizet har sparats';

  @override
  String get quizShareLink => 'Dela länken';

  @override
  String get quizLinkCopied => 'Länken har kopierats';

  @override
  String get quizMyQuizzes => 'Mina quiz';

  @override
  String get quizRemove => 'Ta bort';

  @override
  String get quizFSize => 'Nedladdningsstorlek';

  @override
  String get quizFSizeHint =>
      'Största tillåtna nedladdning per klipp (fil eller spelarkiv). Tyngre spår utesluts.';

  @override
  String quizSizeMax(int size) {
    return 'max $size MB per klipp';
  }

  @override
  String get quizSizeNoLimit => 'Ingen gräns';

  @override
  String quizSizeConfirm(int count, String mb) {
    return 'Det här quizet laddar ner $mb MB för $count klipp. Allt laddas före första frågan.';
  }

  @override
  String quizSizeUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Okänd storlek för $count klipp: den syns under laddningen.',
      one: 'Okänd storlek för ett klipp: den syns under laddningen.',
    );
    return '$_temp0';
  }

  @override
  String get quizMbUnit => 'MB';

  @override
  String get quizMakeTitle => 'Skapa ett blindtest';

  @override
  String get searchCategoryMusicGenre => 'Musikgenrer';

  @override
  String get searchCategoryGameGenre => 'Spelgenrer';

  @override
  String get songViewOnSite => 'Visa på källwebbplatsen';

  @override
  String songAfterComposers(String names) {
    return 'Efter $names';
  }

  @override
  String get songListenOriginal => 'Lyssna på originalet';

  @override
  String get songOriginalProduction => 'Originalproduktion';

  @override
  String get songOriginalSoundtrack => 'Originalsoundtrack';

  @override
  String get albumInfo => 'Albuminfo';

  @override
  String get albumCreditArrangers => 'Arrangörer';

  @override
  String get albumCreditComposers => 'Kompositörer';

  @override
  String get albumCreditDirectors => 'Ledning';

  @override
  String get albumCreditAssistantDirectors => 'Biträdande ledning';

  @override
  String get albumCreditPerformers => 'Medverkande';

  @override
  String get albumCreditArtwork => 'Illustrationer';

  @override
  String get albumCreditLyrics => 'Texter';

  @override
  String get albumCreditAudioEngineers => 'Ljudtekniker';

  @override
  String songGuessedArtists(String names) {
    return 'Trolig upphovsperson: $names';
  }

  @override
  String get songGuessedArtistsNote =>
      'Härlett av The Mod Archive ur filnamnet eller modulens texter.';

  @override
  String modarchiveChartRank(int rank) {
    return 'Nr $rank på The Mod Archive';
  }

  @override
  String modarchiveDownloads(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString nedladdningar',
      one: '$countString nedladdning',
    );
    return '$_temp0';
  }

  @override
  String modarchiveFavoured(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString favoriter',
      one: '$countString favorit',
    );
    return '$_temp0';
  }

  @override
  String modarchiveMemberRating(String rating) {
    return 'Medlemmar: $rating/10';
  }

  @override
  String modarchiveReviewerRating(String rating) {
    return 'Recensenter: $rating/10';
  }

  @override
  String modarchiveReviewCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString recensioner',
      one: '$countString recension',
    );
    return '$_temp0';
  }

  @override
  String get modarchiveFeatured => 'Utvalt av webbplatsens team';

  @override
  String modarchiveLicense(String license) {
    return 'Licens: $license';
  }

  @override
  String get quizCmpOpen => 'Jämför med din statistik';

  @override
  String get quizCmpTitle => 'Jämför';

  @override
  String get quizCmpYou => 'Du';

  @override
  String get quizCmpVs => 'mot';

  @override
  String get quizCmpNone => 'Inte spelat';

  @override
  String get quizCmpHidden => 'Den här spelaren delar inte sin statistik.';

  @override
  String get quizCmpEmpty => 'Inget att jämföra för den här perioden.';

  @override
  String get quizCmpOnlyThem =>
      'Spela en dagsserie för att se dina egna siffror här.';

  @override
  String get quizCmpNeedPublic =>
      'Gör din egen statistik synlig för att jämföra med andra spelare.';

  @override
  String get quizCmpPublicLabel => 'Min blindteststatistik är synlig';

  @override
  String get quizCmpPublicHelp =>
      'Andra spelare kan jämföra den med sin egen, och du kan jämföra med dem. Avmarkerad räknas dina omgångar fortfarande på topplistan.';

  @override
  String get quizCmpPoints => 'Poäng';

  @override
  String get quizCmpAccuracy => 'Rätta svar';

  @override
  String get quizCmpGames => 'Spelade omgångar';

  @override
  String get quizCmpSpeed => 'Genomsnittlig svarstid';

  @override
  String get quizCmpBest => 'Bästa omgång';

  @override
  String get quizCmpDuel => 'Inbördes möten';

  @override
  String get quizCmpDuelWins => 'Vunna omgångar';

  @override
  String get quizCmpMetric => 'Mått';

  @override
  String get quizCmpSeconds => 's';

  @override
  String get quizCmpMetricCumul => 'Ackumulerade poäng';

  @override
  String get quizCmpMetricPoints => 'Poäng per dag';

  @override
  String get quizCmpMetricAccuracy => 'Rätta svar (%)';

  @override
  String get quizCmpTabOverview => 'Översikt';

  @override
  String get quizCmpTabSeries => 'Per serie';

  @override
  String get quizCmpTabKinds => 'Per frågetyp';

  @override
  String get quizCmpTabPlatforms => 'Per plattform';

  @override
  String get quizCmpTabDays => 'Per dag';

  @override
  String quizCmpDuelFoot(int games, int ties) {
    return 'Omgångar som båda spelat: $games · oavgjorda: $ties';
  }

  @override
  String get quizCmpSaveFailed =>
      'Inställningen kunde inte sparas. Försök igen.';

  @override
  String get quizCmpToSetting => 'Öppna inställningen';

  @override
  String get iosDocumentsHint => 'Lägg din musik i mappen My Music';

  @override
  String get artistNoCovers => 'Utan covers';

  @override
  String get artistCovers => 'Covers';

  @override
  String get artistCoversOnly => 'Bara covers';
}
