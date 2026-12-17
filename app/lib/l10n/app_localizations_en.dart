// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navLocal => 'Local';

  @override
  String get settingsTabsOrderTitle => 'Tab order';

  @override
  String get settingsTabsOrderSubtitle =>
      'Drag to reorder. The first four appear in the bottom bar; the rest live under “More”.';

  @override
  String get settingsTabsInBar => 'In the bar';

  @override
  String get settingsTabsInMore => 'Under “More”';

  @override
  String get settingsLaunchTab => 'Tab at launch';

  @override
  String get settingsLaunchTabSubtitle => 'Which tab the app opens on';

  @override
  String get navLibrary => 'Library';

  @override
  String get noFileSelected => 'No file selected';

  @override
  String get openFile => 'Open file';

  @override
  String get pickerLabelAudio => 'Audio';

  @override
  String get formatNotSupported => 'Format not supported';

  @override
  String playbackFormatUnsupported(String file, String ext) {
    return 'Unsupported format: $file (.$ext)';
  }

  @override
  String playbackFileMissing(String file) {
    return 'Not on this device: $file';
  }

  @override
  String playbackFileGone(String file) {
    return 'File no longer on the server: $file';
  }

  @override
  String playbackTrackNotInArchive(String file) {
    return '$file is not in the album\'s archive — the rip lists it but does not ship it.';
  }

  @override
  String playbackSourceTimeout(String host) {
    return '$host did not respond. Check your connection, then try again.';
  }

  @override
  String get failedToLoadFile => 'Failed to load file';

  @override
  String get libraryEmptyHint =>
      'Your artists, albums and playlists\nwill appear here.';

  @override
  String get libraryPlaylists => 'Playlists';

  @override
  String get libraryArtists => 'Artists';

  @override
  String get libraryAlbums => 'Albums';

  @override
  String get libraryTracks => 'Tracks';

  @override
  String get libraryFavorites => 'Favorites';

  @override
  String get libraryFavoritesSubtitle =>
      'Auto-playlist of your favorite tracks';

  @override
  String get libraryRecentlyAdded => 'Recently added';

  @override
  String get libraryEmpty => 'Nothing here yet';

  @override
  String get libraryRemoved => 'Removed from library';

  @override
  String get searchHint => 'Search…';

  @override
  String get searchTypePlaceholder => 'Type a title, artist or album…';

  @override
  String get searchNoResults => 'No results';

  @override
  String get searchDownloading => 'Downloading…';

  @override
  String searchError(String message) {
    return 'Error: $message';
  }

  @override
  String get tabAll => 'Tracks';

  @override
  String get tabArtists => 'Artists';

  @override
  String get tabAlbums => 'Albums';

  @override
  String get tabProductions => 'Productions';

  @override
  String get filterWithVideo => 'With video';

  @override
  String get videoUnavailable => 'This video is unavailable';

  @override
  String get noItems => 'No items';

  @override
  String get sortRelevance => 'Relevance';

  @override
  String get sortAZ => 'A–Z';

  @override
  String get recentlyPlayed => 'Recently played';

  @override
  String get noRecentTracks => 'No recently played tracks';

  @override
  String get playerSourceLocal => 'local';

  @override
  String get homePlayFiles => 'Play files';

  @override
  String get homePlayFolder => 'Play a folder';

  @override
  String get homeSectionsOrderTitle => 'Section order';

  @override
  String get homeSectionsOrderSubtitle =>
      'Drag to arrange the Home screen the way you like.';

  @override
  String get homeSectionsOrderReset => 'Default order';

  @override
  String get homeSectionsOrderSettings => 'Home section order';

  @override
  String countTotal(int loaded, String total) {
    return '$loaded / $total results';
  }

  @override
  String countLoadingMore(int loaded) {
    return '$loaded loaded…';
  }

  @override
  String countComplete(int loaded) {
    return '$loaded results';
  }

  @override
  String countScrollMore(int loaded) {
    return '$loaded loaded — scroll for more';
  }

  @override
  String countNLoaded(int n) {
    return '$n loaded';
  }

  @override
  String countFilesLoaded(int n) {
    return '$n file(s)';
  }

  @override
  String get browseFilterByTitle => 'Filter by title…';

  @override
  String get browseNoSongs => 'No songs available';

  @override
  String get browseByFormat => 'By format';

  @override
  String get browseByFormatSubtitle => 'MOD, XM, S3M, IT…';

  @override
  String get browseFilterByFormat => 'Filter by format…';

  @override
  String get browseByPlatform => 'By platform';

  @override
  String get browseByPlatformSubtitle => 'NES, SNES, Mega Drive, PlayStation…';

  @override
  String get browsePlatformNameHint => 'Platform name…';

  @override
  String get browseByChip => 'By sound chip';

  @override
  String get browseByChipSubtitle => 'YM2612, SPC700, APU…';

  @override
  String get browseChipHint => 'e.g. YM2612, SPC700…';

  @override
  String get browseOk => 'OK';

  @override
  String get browseByArtist => 'By artist';

  @override
  String get browseByArtistSubtitle => 'Browse the composers';

  @override
  String get browseFilterByName => 'Filter by name…';

  @override
  String get browseNoArtistFound => 'No artist found';

  @override
  String get browseNoArtistsAvailable => 'No artists available';

  @override
  String get browseNoArtist => 'No artists';

  @override
  String get browseNoAlbum => 'No albums';

  @override
  String get browseTopPacks => 'Top packs';

  @override
  String get browseTopPacksSubtitle => 'The highest-rated packs';

  @override
  String browseTopPacksLabel(String collection) {
    return 'Top packs — $collection';
  }

  @override
  String get browseLatestPacks => 'Latest packs';

  @override
  String get browseLatestPacksSubtitle => 'The most recent additions';

  @override
  String browseLatestPacksLabel(String collection) {
    return 'Latest packs — $collection';
  }

  @override
  String get browseAllSongs => 'All songs';

  @override
  String get browseAllSongsSubtitleAlpha => 'Browse in alphabetical order';

  @override
  String get browseAlphabetical => 'In alphabetical order';

  @override
  String browseAllLabel(String collection) {
    return 'All — $collection';
  }

  @override
  String get browseCollections => 'Collections';

  @override
  String browseFilesCount(String count) {
    return '$count files';
  }

  @override
  String get browseIndexing => 'Indexing in progress';

  @override
  String browseFilterFacet(String name) {
    return 'Filter $name…';
  }

  @override
  String get browseAllYears => 'All years';

  @override
  String get browseAllYearsSubtitle => 'All the party\'s songs';

  @override
  String get browseNoCompo => 'No compo indexed for this party.';

  @override
  String get browseOthers => 'Others';

  @override
  String browseCompoEntries(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n entries — ranking',
      one: '$n entry — ranking',
    );
    return '$_temp0';
  }

  @override
  String get browsePlayPlaylist => 'Play playlist';

  @override
  String get browsePlayAllRanked => 'Play all (in ranking order)';

  @override
  String browsePlaylistTracksRanked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tracks — ranking order',
      one: '$n track — ranking order',
    );
    return '$_temp0';
  }

  @override
  String get browseByAlbums => 'Browse by album';

  @override
  String get browsePlayAll => 'Play all';

  @override
  String get browseShuffle => 'Shuffle';

  @override
  String get browseSearchInFolder => 'Search in this folder…';

  @override
  String get browseFilterThisList => 'Filter this list…';

  @override
  String get browseSearchSubfolders => 'Search subfolders';

  @override
  String get browseEmptyFolder => 'Empty folder';

  @override
  String browsePlaybackError(String message) {
    return 'Playback failed: $message';
  }

  @override
  String browseTracksCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tracks',
      one: '$n track',
    );
    return '$_temp0';
  }

  @override
  String get browseViewMode => 'View';

  @override
  String get browseViewList => 'List';

  @override
  String get browseViewGrid => 'Grid';

  @override
  String get browseViewGridCompact => 'Compact grid';

  @override
  String get browseSearchAlbum => 'Search for an album…';

  @override
  String get browseSearchArtist => 'Search for an artist…';

  @override
  String get browsePlayAlbum => 'Play album';

  @override
  String get searchDownloadingAlbum => 'Downloading album…';

  @override
  String get searchCategoryChip => 'Chips';

  @override
  String get searchCategoryGroup => 'Groups';

  @override
  String get artistRealName => 'Real name';

  @override
  String get artistAliases => 'Aliases';

  @override
  String get artistBorn => 'Born';

  @override
  String get artistInterview => 'Interview';

  @override
  String get audioOutput => 'Audio output';

  @override
  String get audioOutputSystemDefault => 'System default';

  @override
  String get vizRangeAuto => 'Auto';

  @override
  String get contextNotes => 'Notes';

  @override
  String get notePlacedBadge => 'Placed in competition';

  @override
  String groupMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '$count member',
    );
    return '$_temp0';
  }

  @override
  String get groupViewSongs => 'View songs';

  @override
  String artistModules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modules',
      one: '$count module',
    );
    return '$_temp0';
  }

  @override
  String get searchCategoryParty => 'Parties';

  @override
  String get searchCategoryYear => 'Year';

  @override
  String get searchCategoryOrigin => 'Origin';

  @override
  String get searchCategoryProduction => 'Production';

  @override
  String get searchCategoryProductionType => 'Prod types';

  @override
  String get searchCategoryPublisher => 'Publishers';

  @override
  String get searchCategoryDeveloper => 'Developers';

  @override
  String get searchCategoryArcadeBoard => 'Arcade boards';

  @override
  String get searchCategorySaga => 'Saga';

  @override
  String get searchCategoryGenre => 'Genre';

  @override
  String get searchViaArtist => 'via artist';

  @override
  String get searchViaAlbum => 'via an album';

  @override
  String get searchViaSong => 'via a song';

  @override
  String get searchSortPopular => 'Popular';

  @override
  String get searchSortYear => 'Year';

  @override
  String get searchSortRandom => 'Random';

  @override
  String get searchSortRating => 'Rating';

  @override
  String statsTopPercent(int percent) {
    return 'Top $percent %';
  }

  @override
  String ratingVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes',
      one: '$count vote',
    );
    return '$_temp0';
  }

  @override
  String get searchSortAsc => 'Ascending';

  @override
  String get searchSortDesc => 'Descending';

  @override
  String get searchFilters => 'Filters';

  @override
  String get searchExactSearch => 'Exact search';

  @override
  String get searchExactSearchSubtitle => 'Disables approximate (fuzzy) search';

  @override
  String get searchTags => 'Tags';

  @override
  String searchTagSearchHint(String category) {
    return 'Search for a tag in « $category »…';
  }

  @override
  String get searchTagTypeToSearch => 'Type to search for tags.';

  @override
  String get searchTagsAndLogic => 'Multiple tags = logical AND.';

  @override
  String get searchFilterYear => 'Year';

  @override
  String get searchFilterAll => 'all';

  @override
  String searchYearRange(int min, int max) {
    return '$min – $max';
  }

  @override
  String get searchYearFilterNote =>
      'Filtering by year excludes undated songs.';

  @override
  String get searchMinRating => 'Rating ≥';

  @override
  String get searchPodium => 'Podium';

  @override
  String get searchPodiumAny => 'Any podium';

  @override
  String get searchPodiumUnavailable =>
      'The podium filter is not available on the server yet';

  @override
  String searchRatingValue(String value) {
    return '★ $value';
  }

  @override
  String get searchCancel => 'Cancel';

  @override
  String get searchReset => 'Reset';

  @override
  String get searchApply => 'Apply';

  @override
  String get searchClearRecent => 'Clear recent searches';

  @override
  String get searchBrowse => 'Browse';

  @override
  String get searchBrowseHint =>
      'Pick a facet (group, chip, year…) to explore the catalogue, or start Radio/Surprise above.';

  @override
  String get searchDidYouMean => 'Few results — try an approximate search?';

  @override
  String get searchYes => 'Yes';

  @override
  String get featuredCommunityTitle => 'New from the community';

  @override
  String get searchPlaylistSourceAll => 'All';

  @override
  String get searchPlaylistSourceUser => 'Community';

  @override
  String get searchPlaylistSourceServer => 'Rewamp';

  @override
  String get searchFormat => 'Format';

  @override
  String get searchPlatform => 'Platform';

  @override
  String get filterCollection => 'Collection';

  @override
  String get videoWatchDemo => 'Watch the demo';

  @override
  String get albumVideo => 'Video';

  @override
  String searchFacetSelected(String label, String value) {
    return '$label: $value';
  }

  @override
  String searchCollectionLabel(String name) {
    return 'Collection: $name';
  }

  @override
  String get searchCollectionAll => 'All';

  @override
  String get searchRadio => 'Radio';

  @override
  String get searchRadioTooltip => 'Random queue over the current filters';

  @override
  String get searchSurprise => 'Surprise';

  @override
  String get searchSurpriseTooltip => 'A random song';

  @override
  String searchTabWithCount(String label, String count) {
    return '$label ($count)';
  }

  @override
  String get searchNoSongs => 'No songs';

  @override
  String searchSongsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n songs',
      one: '$n song',
    );
    return '$_temp0';
  }

  @override
  String searchAlbumsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n albums',
      one: '$n album',
    );
    return '$_temp0';
  }

  @override
  String searchAka(String name) {
    return 'aka $name';
  }

  @override
  String get searchChooseCollection => 'Choose collection';

  @override
  String get searchFilterCollections => 'Filter collections…';

  @override
  String get searchFilterPlaceholder => 'Filter…';

  @override
  String searchAllOf(String label) {
    return 'All ($label)';
  }

  @override
  String get searchNoMatch => 'No match';

  @override
  String get searchNoPlaylist => 'No playlists';

  @override
  String get engineDescOpenmpt => 'Tracker modules (MOD/XM/S3M/IT/…)';

  @override
  String get engineDescXmp =>
      'Modules libopenmpt cannot read (.musx, .liq, .fnk…)';

  @override
  String get engineDescVgm =>
      'VGM/S98/GYM/DRO — sound chips, per-channel scope';

  @override
  String get engineDescGme =>
      'NES/GB/SNES/PC-Engine/AY/HES/KSS/SAP + RSN archives';

  @override
  String get engineDescNsfplay => 'NES NSF/NSFe — per-channel voices';

  @override
  String get engineDescGbsplay => 'Game Boy GBS/GBR';

  @override
  String get engineDescCpc =>
      'Amstrad CPC — .dsk disks run on an emulated CPC 6128';

  @override
  String get engineDescZxSpectrum =>
      'ZX Spectrum — .tap tapes run on an emulated 48K/128K Spectrum';

  @override
  String get engineDescSidplayfp => 'Commodore 64 SID (reSIDfp engine)';

  @override
  String get engineDescNez => 'PC-Engine HES + Sega SGC (SN76489/YM2413)';

  @override
  String get engineDescKss => 'MSX chiptunes (KSS/MGS/BGM/MPK/MBM/OPX)';

  @override
  String get engineDescFurnace => 'Multi-chip chiptunes .fur / DefleMask .dmf';

  @override
  String get engineDescDnft =>
      'FamiTracker .ftm / .0cc / .dnm — the tracker\'s own engine';

  @override
  String get engineDescZxtune =>
      'ZX Spectrum / AY (.ay/.vtx/.pt3/.stc/…) + .chp';

  @override
  String get engineDescUade =>
      'Amiga custom-chip formats via 68k emulation (~320 exts)';

  @override
  String get engineDescHively => 'AHX / Hively Tracker (.ahx/.hvl/.thx)';

  @override
  String get engineDescAsap => 'Atari 8-bit POKEY (.sap/.rmt/.cmc/.tmc/…)';

  @override
  String get engineDescAdplug => 'AdLib OPL2/OPL3 (.d00/.hsc/.cmf/.a2m/.rol/…)';

  @override
  String get engineDescMidi =>
      'Standard MIDI + SoundFont (.mid/.midi/.kar/.rmi)';

  @override
  String get engineDescHighlyExp => 'PlayStation PSF/PSF2';

  @override
  String get engineDescGsf => 'Game Boy Advance .gsf/.minigsf';

  @override
  String get engineDescVio2sf => 'Nintendo DS .2sf/.mini2sf';

  @override
  String get engineDescNcsf =>
      'Nintendo DS .ncsf/.minincsf — SDAT/SSEQ synth (16 voices)';

  @override
  String get engineDescV2m => 'V2M synth (.v2m/.v2mz)';

  @override
  String get engineDescSndh =>
      'Atari ST .sndh — real 68000 emulation + YM2149 + STE DAC · .ym (YM2–YM6, digidrums, SID)';

  @override
  String get engineDescLazyusf =>
      'Nintendo 64 .usf — R4300 emulation + RSP audio';

  @override
  String get engineDescWonderswan => 'WonderSwan .wsr — NEC V30MZ emulation';

  @override
  String get engineDescQsf => 'Capcom QSound .qsf — Z80 + QSound chip';

  @override
  String get engineDescHighlyTheoritical =>
      'Saturn .ssf / Dreamcast .dsf — 68000/ARM7 + SCSP';

  @override
  String get engineDescPt3 => 'ZX Spectrum .pt3 — real AY-3-8910/YM2149 synth';

  @override
  String get engineDescOrganya => 'Cave Story .org — Pixel\'s own engine';

  @override
  String get engineDescMinibae =>
      'Beatnik .rmf — the Beatnik Audio Engine, late-90s web and game music';

  @override
  String get engineDescNtgs =>
      'Apple IIGS (Ensoniq 5503) — NoiseTracker GS modules';

  @override
  String get engineDescRonKlaren => 'Amiga — Ron Klaren modules (.rk)';

  @override
  String get engineDescSamCop =>
      'SAM Coupé — Z80 programs driving the SAA1099 (.cop)';

  @override
  String get engineDescPxtone => 'Pixel\'s tracker — .ptcop/.pttune';

  @override
  String get engineDescSc68 =>
      'Atari ST (YM2149/STE) + Amiga (Paula) — real 68000 via emu68';

  @override
  String get engineDescPmd =>
      'PC-98 Professional Music Driver — OPNA FM + SSG + PPZ8 samples';

  @override
  String get engineDescMdx => 'Sharp X68000 — .mdx (+ .pdx samples), YM2151 FM';

  @override
  String get engineDescFmp => 'PC-98 FMP driver — OPNA + PPZ8 (.opi/.ovi/.ozi)';

  @override
  String get engineDescEup => 'FM Towns EUPHONY — YM2612 FM + PCM (.eup)';

  @override
  String get engineDescMac => 'Lossless .ape';

  @override
  String get engineDescVgmstream =>
      'Streamed game audio formats (700+, incl. .rrds)';

  @override
  String get engineDescMiniaudio => 'PCM/MP3/FLAC/OGG — fallback decoder';

  @override
  String browseCountSongs(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$loaded / $total songs',
      one: '$loaded / 1 song',
    );
    return '$_temp0';
  }

  @override
  String browseCountAlbums(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$loaded / $total albums',
      one: '$loaded / 1 album',
    );
    return '$_temp0';
  }

  @override
  String browseCountArtists(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$loaded / $total artists',
      one: '$loaded / 1 artist',
    );
    return '$_temp0';
  }

  @override
  String browseLoadedSongs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n songs',
      one: '$n song',
    );
    return '$_temp0';
  }

  @override
  String browseLoadedAlbums(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n albums',
      one: '$n album',
    );
    return '$_temp0';
  }

  @override
  String browseLoadedArtists(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n artists',
      one: '$n artist',
    );
    return '$_temp0';
  }

  @override
  String browseGroupsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n groups',
      one: '$n group',
    );
    return '$_temp0';
  }

  @override
  String get browseCountries => 'Countries';

  @override
  String browseCountriesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n countries',
      one: '$n country',
    );
    return '$_temp0';
  }

  @override
  String get browseFoldersCard => 'Folders';

  @override
  String get featuredTitle => 'Featured today';

  @override
  String featuredPartyNow(String party) {
    return '$party is on right now — podiums from past editions';
  }

  @override
  String featuredPartyStartsIn(int days, String party) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$party starts in $days days — podiums from past editions',
      one: '$party starts tomorrow — podiums from past editions',
    );
    return '$_temp0';
  }

  @override
  String featuredPartySeason(String series) {
    return '$series season — podiums from past editions';
  }

  @override
  String featuredMonthReleased(String month, String year) {
    return 'Released in $month $year';
  }

  @override
  String featuredAnniversaryYearsAgo(int age, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age years ago: the games of $year',
      one: 'One year ago: the games of $year',
    );
    return '$_temp0';
  }

  @override
  String featuredMonthDecade(String decade) {
    return 'The ${decade}s';
  }

  @override
  String featuredAnniversaryAge(int age, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age years ago: the games of $year',
      one: 'One year ago: the games of $year',
    );
    return '$_temp0';
  }

  @override
  String featuredMonthHeader(String month) {
    return 'Released in $month';
  }

  @override
  String get featuredAnniversaryHeader => 'Anniversaries';

  @override
  String get featuredBirthdayHeader => 'Today\'s birthdays';

  @override
  String get featuredBirthdayWeekHeader => 'This week\'s birthdays';

  @override
  String featuredBirthdayWeekHeaderRange(
      String header, String start, String end) {
    return '$header ($start – $end)';
  }

  @override
  String featuredBirthdayWeekArtist(String artist) {
    return '$artist\'s birthday this week';
  }

  @override
  String featuredGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count playlists',
      one: '$count playlist',
    );
    return '$_temp0';
  }

  @override
  String get commonRetry => 'Retry';

  @override
  String get netErrorOffline =>
      'You\'re offline. Downloaded music still plays; online content will come back with the connection.';

  @override
  String get netErrorSlow =>
      'The server is taking too long to respond — the network may be unstable or the server busy. This will reload by itself once it answers again.';

  @override
  String get netErrorServer =>
      'The server is having trouble right now. Try again in a moment.';

  @override
  String get netErrorGeneric =>
      'This content couldn\'t be loaded. Try again in a moment.';

  @override
  String get netBannerOffline => 'Offline — downloaded music still plays';

  @override
  String get netBannerSlow => 'Server not responding — retrying automatically';

  @override
  String get commonOptions => 'Options';

  @override
  String get commonDownload => 'Download';

  @override
  String get commonDeleteDownload => 'Delete download';

  @override
  String get commonAddToPlaylist => 'Add to playlist';

  @override
  String get commonPlayNext => 'Play next';

  @override
  String get commonAddToQueueEnd => 'Add to end of queue';

  @override
  String get commonAddToFavorites => 'Add to favorites';

  @override
  String get commonRemoveFromFavorites => 'Remove from favorites';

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
  String get subsongDeleteDownloadTitle => 'Delete this download?';

  @override
  String subsongDeleteDownloadBody(String path) {
    return 'The file and its local entries (history, tracks) will be deleted.\n\n$path';
  }

  @override
  String get subsongReadTracksFailed => 'Unable to read the tracks';

  @override
  String subsongTrackNumber(int number) {
    return 'Track $number';
  }

  @override
  String get subsongDefaultTrack => 'Default track';

  @override
  String subsongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subsongs',
      one: '$count subsong',
    );
    return '$_temp0';
  }

  @override
  String get subsongPlayAll => 'Play all';

  @override
  String get albumDownloading => 'Downloading album…';

  @override
  String albumDownloadingProgress(int done, int total) {
    return 'Downloading album… ($done/$total)';
  }

  @override
  String get albumDownloadToSeeTracks => 'Download the album to see its tracks';

  @override
  String get albumNotDownloadedHint =>
      'Album not downloaded — start playback to download it';

  @override
  String albumTrackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '$count track',
    );
    return '$_temp0';
  }

  @override
  String playChoiceSkippedShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count short ones skipped',
      one: '$count short one skipped',
    );
    return '$_temp0';
  }

  @override
  String get albumLoadingInfo => 'Loading details…';

  @override
  String albumAka(String label) {
    return 'aka $label';
  }

  @override
  String get albumPlayAlbum => 'Play album';

  @override
  String libraryItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String get libraryDownloadFromSearchFirst =>
      'Play this track from search first to download it';

  @override
  String get libraryAddedTrack => 'Track added to your library';

  @override
  String get libraryAddedAlbum => 'Album added to your library';

  @override
  String get libraryAddedArtist => 'Artist added to your library';

  @override
  String get libraryRemovedTrack => 'Track removed from your library';

  @override
  String get libraryRemovedAlbum => 'Album removed from your library';

  @override
  String get libraryRemovedArtist => 'Artist removed from your library';

  @override
  String get libraryImportBeforeAddTitle => 'Import first?';

  @override
  String get libraryImportBeforeAddBody =>
      'This file is playing from a temporary location the system can clear. Import it into your local library so the entry survives?';

  @override
  String get libraryImportBeforeAddArchiveBody =>
      'This track comes from an archive opened into a temporary cache. The whole archive will be imported into your local library, companion files included.';

  @override
  String get libraryAddNeedsCatalogueId =>
      'Cannot add this track: its catalogue id is unknown on this device.';

  @override
  String songTilePlayFailed(String message) {
    return 'Playback failed: $message';
  }

  @override
  String downloadFailed(String label) {
    return 'Download failed — $label';
  }

  @override
  String downloadInProgress(String label) {
    return 'Downloading — $label';
  }

  @override
  String get downloadsTitle => 'Downloads';

  @override
  String get downloadsEmpty => 'No pending downloads';

  @override
  String get downloadsPause => 'Pause';

  @override
  String get downloadsResume => 'Resume';

  @override
  String get downloadsCancel => 'Cancel download';

  @override
  String get downloadsClear => 'Remove all';

  @override
  String get downloadsPausedBanner =>
      'Downloads paused — the current file finishes first';

  @override
  String downloadInProgressPct(String label, int percent) {
    return 'Downloading — $label $percent %';
  }

  @override
  String get miniPlayerQueue => 'Playlist';

  @override
  String get miniPlayerHideQueue => 'Hide playlist';

  @override
  String get transportShuffle => 'Shuffle';

  @override
  String get transportShuffleOn => 'Shuffle on';

  @override
  String get transportLoopOff => 'Loop off';

  @override
  String get transportLoopQueue => 'Loop: queue';

  @override
  String get transportLoopTrack => 'Loop: current track';

  @override
  String get vizStereo => 'Stereo';

  @override
  String get vizSpectrum => 'Spectrum';

  @override
  String get vizVoices => 'Voices';

  @override
  String get vizNotes => 'Notes';

  @override
  String get vizPiano => 'Piano';

  @override
  String get vizPatterns => 'Patterns';

  @override
  String get patternScrollMode => 'Scroll mode';

  @override
  String get patternSmoothScroll => 'Smooth scrolling';

  @override
  String get patternPinnedRow => 'Pinned playing row';

  @override
  String get patternVolumeBars => 'Volume bars';

  @override
  String get patternColorScheme => 'Color scheme';

  @override
  String get patternSize => 'Size';

  @override
  String get patternColumns => 'Columns';

  @override
  String get patternColumnsAll => 'Full';

  @override
  String get patternColumnsNoteInstr => 'Reduced';

  @override
  String get patternColumnsNote => 'Minimal';

  @override
  String get vizClose => 'Close the visualizer';

  @override
  String get vizFullscreen => 'Fullscreen';

  @override
  String get vizExitFullscreen => 'Exit fullscreen';

  @override
  String get vizPrevPreset => 'Previous preset';

  @override
  String get vizNextPreset => 'Next preset';

  @override
  String get vizProjectmUnavailable => 'projectM unavailable';

  @override
  String get voicesTitle => 'Voices';

  @override
  String get voicesSpeed => 'Speed';

  @override
  String get voicesSpeedNormal => 'Normal speed';

  @override
  String get voicesSpeedNative => 'Engine tempo — pitch unchanged';

  @override
  String get voicesSpeedResampled => 'Resampled — pitch changes too';

  @override
  String get voicesNone => 'No voices for this track.';

  @override
  String get voicesLongPressSolo => 'long-press = solo';

  @override
  String get voicesMuteAll => 'Mute all';

  @override
  String get voicesUnmuteAll => 'Unmute all';

  @override
  String get voicesStereoOutput => 'Stereo output';

  @override
  String get voicesLeft => 'Left';

  @override
  String get voicesRight => 'Right';

  @override
  String get enginesFormatsTitle => 'Playable formats';

  @override
  String enginesFormatsSummary(int formats, int engines) {
    return '$formats playable formats, across $engines playback engines.';
  }

  @override
  String enginesLicenseFormats(String license, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count formats',
      one: '$count format',
    );
    return '$license · $_temp0';
  }

  @override
  String stilCoverOf(String title, String artist) {
    return 'Covers $title by $artist';
  }

  @override
  String stilCover(String work) {
    return 'Covers $work';
  }

  @override
  String get playerQueue => 'Queue';

  @override
  String get queueEdit => 'Edit';

  @override
  String get queueEditDone => 'Done';

  @override
  String get queueClear => 'Clear queue';

  @override
  String get queueAutoplayOn => 'Autoplay on: similar tracks follow the queue';

  @override
  String get queueAutoplayOff => 'Autoplay off';

  @override
  String get queueAutoplayRow => 'Added by autoplay';

  @override
  String get queueRadioRow => 'Added by the radio';

  @override
  String get queueClearConfirmTitle => 'Clear the queue?';

  @override
  String get queueClearConfirmBody =>
      'The queue will be emptied and playback will stop.';

  @override
  String get queueClearConfirm => 'Clear';

  @override
  String get queueRemoveSelected => 'Remove selected';

  @override
  String get queueRemoveTrack => 'Remove from queue';

  @override
  String get queueReorder => 'Reorder';

  @override
  String get playerArtwork => 'Artwork';

  @override
  String get playerVisualizer => 'Visualizer';

  @override
  String get playerVoices => 'Voices';

  @override
  String get playerTrackInfo => 'Track info';

  @override
  String get playerShowQueue => 'Playlist';

  @override
  String get playerHideQueue => 'Hide playlist';

  @override
  String get playerNoTrackInfo => 'No information available.';

  @override
  String get playerViewSubsongs => 'View subsongs';

  @override
  String get playerViewAlbum => 'View album';

  @override
  String get playerViewArtist => 'View artist';

  @override
  String get playerAddToPlaylist => 'Add to playlist';

  @override
  String get playerEngineSettings => 'Engine settings';

  @override
  String get queueAddToPlaylist => 'Add queue to a playlist';

  @override
  String get playerMoreOptions => 'More options';

  @override
  String get playerClose => 'Close';

  @override
  String get playerCancel => 'Cancel';

  @override
  String get playerDelete => 'Delete';

  @override
  String get playerAddFavorite => 'Add to favorites';

  @override
  String get playerRemoveFavorite => 'Remove from favorites';

  @override
  String get playerAddToLibrary => 'Add to library';

  @override
  String get playerRemoveFromLibrary => 'Remove from library';

  @override
  String get playerAddedToLibrary => 'Track added to library';

  @override
  String get playerRemovedFromLibrary => 'Track removed from library';

  @override
  String get playerDeleteDownload => 'Delete download';

  @override
  String get playerRedownload => 'Re-download file';

  @override
  String get playerRedownloadUnavailable =>
      'Re-download unavailable for this file';

  @override
  String get playerDeleteDownloadTitle => 'Delete download?';

  @override
  String playerDeleteDownloadBody(String path) {
    return 'The file and its local entries (history, tracks) will be deleted.\n\n$path';
  }

  @override
  String get homeYourTrends => 'Your trends';

  @override
  String get homeYourAllTimeTop => 'Your all-time top';

  @override
  String get homeTrending => 'Trending';

  @override
  String get homeFeaturedPlaylists => 'Featured playlists';

  @override
  String get homeAllTimeTop => 'All-time top';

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
      other: '$n plays',
      one: '$n play',
    );
    return '$_temp0';
  }

  @override
  String homeTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tracks',
      one: '$n track',
    );
    return '$_temp0';
  }

  @override
  String get homePlaylistUnreadable => 'Empty or unreadable playlist';

  @override
  String get homeExtractingArchive => 'Extracting archive…';

  @override
  String get homeArchiveEmpty => 'No playable files in the archive';

  @override
  String get homeNothingPlayable => 'Nothing playable in the selection';

  @override
  String get homeAlbumLoadFailed => 'Couldn\'t load this album';

  @override
  String get homeSongLoadFailed => 'Couldn\'t load this track';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Settings';

  @override
  String get playlistMoveUp => 'Move to parent folder';

  @override
  String playlistFolderPlaylistCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n playlists',
      one: '$n playlist',
    );
    return '$_temp0';
  }

  @override
  String playlistFolderSubfolderCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n subfolders',
      one: '$n subfolder',
    );
    return '$_temp0';
  }

  @override
  String get playlistDeleteFolderContentsHeader =>
      'This folder and everything inside will be permanently deleted:';

  @override
  String get playlistDeleteFolderEmptyBody => 'This folder will be deleted.';

  @override
  String get playlistFolderRoot => 'Root';

  @override
  String get playlistMoveToFolder => 'Move to folder';

  @override
  String playlistDeleteTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get playlistDeleteBody => 'This playlist will be permanently deleted.';

  @override
  String get playlistRenameFolderTitle => 'Rename folder';

  @override
  String get playlistClearFavorites => 'Delete all favorites';

  @override
  String get playlistClearFavoritesTitle => 'Delete all favorites?';

  @override
  String get playlistClearFavoritesBody =>
      'You will lose all your favorite tracks. This can\'t be undone.';

  @override
  String get playlistRemoveFromLibrary => 'Remove from library';

  @override
  String get playlistServerReadOnly => 'Server playlist · read-only';

  @override
  String get navAbout => 'About';

  @override
  String get navMore => 'More';

  @override
  String get shellAlbumQueuedAtEnd => 'Album added to the end of the queue';

  @override
  String get shellAlbumQueuedNext => 'Album will play next';

  @override
  String get shellAddingToQueue => 'Adding to queue…';

  @override
  String get shellAddingNext => 'Adding to play next…';

  @override
  String shellDownloadFailed(String error) {
    return 'Download failed: $error';
  }

  @override
  String shellTracksQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks added to the queue',
      one: '$count track added to the queue',
    );
    return '$_temp0';
  }

  @override
  String shellTrackQueuedAtEnd(String title) {
    return '\"$title\" added to the end of the queue';
  }

  @override
  String shellTrackQueuedNext(String title) {
    return '\"$title\" will play next';
  }

  @override
  String shellDownloadFailedSkipping(String title) {
    return 'Download failed: $title — skipping to next track';
  }

  @override
  String get shellNetworkUnavailable =>
      'Playback stopped: the network appears to be unavailable.';

  @override
  String get statsTitle => 'Statistics';

  @override
  String statsPeriodDays(int n) {
    return '$n days';
  }

  @override
  String get statsPeriodThisYear => 'This year';

  @override
  String get statsPeriodAll => 'All time';

  @override
  String get statsByMonthOrYear => 'By month / year…';

  @override
  String get statsByYear => 'By year';

  @override
  String get statsByMonth => 'By month';

  @override
  String get statsPlaysLabel => 'Plays';

  @override
  String get statsTracksLabel => 'Tracks';

  @override
  String get statsArtistsLabel => 'Artists';

  @override
  String get statsAlbumsLabel => 'Albums';

  @override
  String get statsListenTime => 'Listening time';

  @override
  String get statsByCollection => 'By collection';

  @override
  String get statsByFormat => 'By format';

  @override
  String get statsByEngine => 'By engine';

  @override
  String get statsPlaylistsLabel => 'Playlists';

  @override
  String get statsLocalFilesSection => 'Downloaded files';

  @override
  String get statsFilesLabel => 'Files';

  @override
  String get statsSpaceLabel => 'Disk space';

  @override
  String get statsNoPlaysInPeriod => 'No plays in this period';

  @override
  String get statsNoPlays => 'No plays';

  @override
  String get statsTopTracks => 'Top tracks';

  @override
  String get statsTopAlbums => 'Top albums';

  @override
  String get statsTopArtists => 'Top artists';

  @override
  String statsTopTracksIn(String period) {
    return 'Top tracks — $period';
  }

  @override
  String statsTopAlbumsIn(String period) {
    return 'Top albums — $period';
  }

  @override
  String statsTopArtistsIn(String period) {
    return 'Top artists — $period';
  }

  @override
  String get statsSeeAll => 'See all';

  @override
  String statsPlays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n plays',
      one: '$n play',
    );
    return '$_temp0';
  }

  @override
  String statsTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tracks',
      one: '$n track',
    );
    return '$_temp0';
  }

  @override
  String statsChartMax(int n) {
    return 'max $n';
  }

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonOk => 'OK';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRename => 'Rename';

  @override
  String get commonSort => 'Sort';

  @override
  String get commonPlayAll => 'Play all';

  @override
  String get sortName => 'Name';

  @override
  String get sortTitle => 'Title';

  @override
  String get sortArtist => 'Artist';

  @override
  String get sortAlbum => 'Album';

  @override
  String get sortDateAdded => 'Date added';

  @override
  String get sortDateModified => 'Date modified';

  @override
  String get commonClear => 'Clear';

  @override
  String get sortRecentlyModified => 'Recently modified';

  @override
  String get sortCreationDate => 'Creation date';

  @override
  String get playlistNameHint => 'Name';

  @override
  String get playlistNew => 'New playlist';

  @override
  String get playlistNewFolder => 'New folder';

  @override
  String get playlistNewTooltip => 'New playlist / folder';

  @override
  String get playlistAddTo => 'Add to playlist';

  @override
  String playlistAddToN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Add to $n playlists',
      one: 'Add to $n playlist',
    );
    return '$_temp0';
  }

  @override
  String get playlistSelectOne => 'Select a playlist';

  @override
  String get playlistFilterHint => 'Filter playlists…';

  @override
  String get playlistSearchHint => 'Search a playlist…';

  @override
  String get playlistNoMatch => 'No matching playlist';

  @override
  String get playlistNoneCreateHint => 'No playlist — create one with +';

  @override
  String playlistTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tracks',
      one: '$n track',
      zero: 'No tracks',
    );
    return '$_temp0';
  }

  @override
  String get playlistDuplicatesTitle => 'Already there';

  @override
  String playlistDuplicatesBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items are already in the selected playlists.',
      one: '$n item is already in the selected playlists.',
    );
    return '$_temp0';
  }

  @override
  String get playlistSkipDuplicates => 'Skip duplicates';

  @override
  String get playlistAddAgain => 'Add again';

  @override
  String playlistTracksAdded(int n, int m) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tracks added',
      one: '$n track added',
    );
    String _temp1 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m playlists',
      one: '$n playlist',
    );
    return '$_temp0 to $_temp1';
  }

  @override
  String playlistAddFailed(String error) {
    return 'Could not add: $error';
  }

  @override
  String get playlistRenameTitle => 'Rename playlist';

  @override
  String playlistDeleteFolderTitle(String name) {
    return 'Delete the folder “$name”?';
  }

  @override
  String get playlistDeleteFolderBody => 'Its contents move up one level.';

  @override
  String get playlistEmpty => 'Empty playlist';

  @override
  String get trackOptionsAddToLibrary => 'Add to library';

  @override
  String get trackOptionsRemoveFromLibrary => 'Remove from library';

  @override
  String get trackOptionsAddedToLibrary => 'Track added to the library';

  @override
  String get trackOptionsRemovedFromLibrary => 'Track removed from the library';

  @override
  String get trackOptionsViewAlbum => 'View album';

  @override
  String get trackOptionsViewArtist => 'View artist';

  @override
  String get trackOptionsPlayNow => 'Play now';

  @override
  String get trackOptionsPlayNext => 'Play next';

  @override
  String get trackOptionsAddToQueueEnd => 'Add to end of queue';

  @override
  String get trackOptionsPlayLast => 'Play last';

  @override
  String get trackOptionsDeleteDownload => 'Delete download';

  @override
  String get trackOptionsDeleteDownloadTitle => 'Delete this download?';

  @override
  String trackOptionsDeleteDownloadBody(String path) {
    return 'The file and its local entries (history, tracks) will be deleted.\n\n$path';
  }

  @override
  String get trackOptionsDownloadDeleted => 'Download deleted';

  @override
  String get trackOptionsAddToFavorites => 'Add to favorites';

  @override
  String get trackOptionsRemoveFromFavorites => 'Remove from favorites';

  @override
  String get trackOptionsAlbumAddedToFavorites => 'Album added to favorites';

  @override
  String get trackOptionsAlbumRemovedFromFavorites =>
      'Album removed from favorites';

  @override
  String get trackOptionsAlbumNotDownloaded =>
      'Album not downloaded — nothing to delete';

  @override
  String get trackOptionsDeleteAlbumTitle => 'Delete the downloaded album?';

  @override
  String trackOptionsDeleteAlbumBody(String dir) {
    return 'The folder and all its local entries (tracks, history) will be deleted.\n\n$dir';
  }

  @override
  String get trackOptionsAlbumDeleted => 'Album deleted from local storage';

  @override
  String get trackOptionsRedownloadAlbum => 'Re-download album';

  @override
  String get trackOptionsRedownloadAlbumSubtitle =>
      'Rewrites files AND local entries';

  @override
  String get trackOptionsDeleteAlbumFiles => 'Delete album files';

  @override
  String get trackOptionsDeleteAlbumFilesSubtitle =>
      'Downloaded folder + local entries (history)';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsGeneralSubtitle => 'Theme';

  @override
  String get settingsVisualisation => 'Visualization';

  @override
  String get settingsVisualisationSubtitle =>
      'Oscilloscopes, artwork background';

  @override
  String get settingsPlayback => 'Playback';

  @override
  String get settingsPlaybackSubtitle => 'Loops, fade-out, silence';

  @override
  String get settingsEngines => 'Engines';

  @override
  String get settingsEnginesSubtitle => 'libopenmpt, NSF, GBS, MIDI';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsDataSubtitle => 'ID, history, reset';

  @override
  String get settingsBackupExport => 'Export a backup';

  @override
  String get settingsBackupExportSubtitle =>
      'Save your library, playlists and settings to a file';

  @override
  String get settingsBackupImport => 'Import a backup';

  @override
  String get settingsBackupImportSubtitle =>
      'Restore your data from a backup file';

  @override
  String get settingsBackupExportFailed => 'Backup export failed';

  @override
  String get settingsBackupImportConfirmTitle => 'Import backup?';

  @override
  String get settingsBackupImportConfirmBody =>
      'This replaces your library, playlists and settings on this device. Downloaded files are kept.';

  @override
  String get settingsBackupImportConfirm => 'Import';

  @override
  String get settingsBackupImportedTitle => 'Backup imported';

  @override
  String get settingsBackupImportedBody =>
      'Your data has been restored. Restart the app to apply everything.';

  @override
  String get settingsBackupTooNew =>
      'This backup was made by a newer version of the app';

  @override
  String get settingsBackupInvalid => 'Not a valid Rewamp backup';

  @override
  String get settingsBackupImportFailed => 'Backup import failed';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAboutSubtitle => 'Credits and licenses';

  @override
  String get settingsCreditsSubtitle => 'Libraries, data & components';

  @override
  String get settingsSupport => 'Contact & support';

  @override
  String get settingsSupportSubtitle => 'Reach us, website';

  @override
  String get settingsSupportEmail => 'Send an email';

  @override
  String get settingsSupportEmailSubtitle => 'Question, bug or suggestion';

  @override
  String get settingsSupportEmailSubject => 'Rewamp — support';

  @override
  String get settingsSupportEmailIntro =>
      'Describe your question, bug or suggestion above. The information below helps us help you.';

  @override
  String get settingsSupportWebsite => 'Website';

  @override
  String get settingsDonation => 'Support Rewamp';

  @override
  String get settingsDonationSubtitle => 'Leave a tip, if you\'d like';

  @override
  String get settingsDonationBlurb =>
      'Rewamp is free and ad-free — a labour of love devoted to preserving demoscene and retro culture. Tips help fund the app\'s development and cover the database hosting costs. There\'s no obligation: if the app brings you joy, a little something is always appreciated.';

  @override
  String get settingsDonationFloppy => 'A floppy disk';

  @override
  String get settingsDonationCartridge => 'A cartridge';

  @override
  String get settingsDonationBox => 'A boxed game';

  @override
  String get settingsDonationCustom => 'Choose an amount';

  @override
  String get settingsCancel => 'Cancel';

  @override
  String get settingsOk => 'OK';

  @override
  String get settingsDelete => 'Delete';

  @override
  String get settingsReset => 'Reset';

  @override
  String get settingsRenew => 'Renew';

  @override
  String get settingsOff => 'Off';

  @override
  String get settingsOn => 'On';

  @override
  String get settingsAuto => 'Auto';

  @override
  String get settingsInfinite => 'Infinite';

  @override
  String get settingsDefault => 'Default';

  @override
  String get settingsCoreNoScope => 'no oscilloscope';

  @override
  String get settingsNone => 'None';

  @override
  String get settingsLevelLow => 'Low';

  @override
  String get settingsLevelHigh => 'High';

  @override
  String get settingsStereo => 'Stereo';

  @override
  String get settingsSurround => 'Surround';

  @override
  String settingsValuePercent(int value) {
    return '$value%';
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
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsArtworkTintTitle => 'Tint the player with the artwork';

  @override
  String get settingsArtworkTintSubtitle =>
      'The player picks up the cover\'s dominant color';

  @override
  String get settingsGlassEffectTitle => 'Liquid glass effect';

  @override
  String get settingsGlassEffectSubtitle =>
      'Lens and blur on the bottom bars — turn off on slow devices';

  @override
  String get settingsSkipIntroTitle => 'Skip the launch intro';

  @override
  String get settingsSkipIntroSubtitle =>
      'Open straight into the app, without the animation';

  @override
  String get settingsResetSection => 'Reset this section';

  @override
  String get settingsResetEngine => 'Reset this engine';

  @override
  String get settingsResetChoices => 'Reset these choices';

  @override
  String get settingsResetToDefault => 'Default value';

  @override
  String get settingsStartInVizTitle => 'Start in visualizer mode';

  @override
  String get settingsStartInVizSubtitle =>
      'The player opens on the oscilloscopes instead of the artwork';

  @override
  String get settingsVoiceGridTitle => 'Voice oscilloscope grid';

  @override
  String get settingsVoiceGridSubtitle =>
      'Show the borders separating each voice';

  @override
  String get settingsKeepAwakeTitle => 'Keep the screen on';

  @override
  String get settingsKeepAwakeSubtitle =>
      'While a visualizer is showing, the display does not dim or lock';

  @override
  String get settingsVoiceNamesTitle => 'Voice names';

  @override
  String get settingsVoiceNamesSubtitle =>
      'Show each voice\'s name inside its frame';

  @override
  String get settingsLineThickness => 'Line thickness';

  @override
  String get settingsScopeVoiceColor => 'Voice oscilloscope';

  @override
  String get settingsStereoColors => 'Stereo: colors';

  @override
  String get settingsStereoMono => 'Mono';

  @override
  String get settingsStereoBi => 'Bi';

  @override
  String get settingsStereoMonoColor => 'Stereo (mono)';

  @override
  String get settingsStereoLeftColor => 'Stereo left';

  @override
  String get settingsStereoRightColor => 'Stereo right';

  @override
  String get settingsNotePalette => 'Color palette';

  @override
  String get settingsNoteBoxStyle => 'Block style';

  @override
  String get settingsNoteStyleFlat => 'Flat';

  @override
  String get settingsNoteStyleBox => 'Box';

  @override
  String get settingsVizAll => 'All visualizers';

  @override
  String get settingsVizScopes => 'Oscilloscopes (stereo and per-voice)';

  @override
  String get settingsVizFrameRate => 'Frame rate';

  @override
  String get settingsVizFrameRateScreen => 'Screen';

  @override
  String settingsValueFps(int value) {
    return '$value fps';
  }

  @override
  String get settingsCrtSpeed => 'Intensity / speed';

  @override
  String get settingsArtworkOpacity => 'Background artwork opacity';

  @override
  String get settingsProjectMTitle => 'projectM settings';

  @override
  String get settingsProjectMSubtitle => 'Presets, transitions, quality, mesh…';

  @override
  String get settingsNotifyTrackTitle => 'Track-change notifications';

  @override
  String get settingsNotifyTrackSubtitle =>
      'System notification with the new track\'s title';

  @override
  String get settingsSilenceDetection => 'Silence detection';

  @override
  String get settingsCrossfade => 'Crossfade';

  @override
  String get localActionPlay => 'Play files or a folder';

  @override
  String get localActionImport => 'Import files or a folder';

  @override
  String localOpsImporting(String name) {
    return 'Importing $name…';
  }

  @override
  String get localOpsImportingSelection => 'Importing the selected files…';

  @override
  String localOpsDeleting(String name) {
    return 'Deleting $name…';
  }

  @override
  String get localOpsPhaseCopying => 'copying';

  @override
  String get localOpsPhaseExtracting => 'extracting';

  @override
  String get localOpsPhaseRegistering => 'adding to library';

  @override
  String get localOpsPhaseDeleting => 'removing files';

  @override
  String localOpsScanning(String name) {
    return 'Scanning $name…';
  }

  @override
  String get localOpsPhaseScanning => 'listing files';

  @override
  String get linkedRootsSection => 'Linked folders';

  @override
  String get linkedRootAppFolder => 'Rewamp folder (Files app)';

  @override
  String get linkedRootAppFolderHint =>
      'Put your files in the Files app › On My iPhone › Rewamp, or copy them from a computer with the Finder. They play from there, nothing is copied.';

  @override
  String get linkedRootsLink => 'Link a folder…';

  @override
  String get linkedRootsLinkSubtitle =>
      'Played from where it is, nothing is copied';

  @override
  String linkedRootsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '$count file',
      zero: 'No file listed yet',
    );
    return '$_temp0';
  }

  @override
  String get linkedRootUnavailable => 'Not reachable right now';

  @override
  String get linkedRootRescan => 'Refresh';

  @override
  String get linkedRootRename => 'Rename';

  @override
  String get linkedRootUnlink => 'Unlink';

  @override
  String get linkedRootUnlinkConfirmTitle => 'Unlink this folder?';

  @override
  String get linkedRootUnlinkConfirmBody =>
      'Nothing is deleted from the disk. Its favourites and playlist entries stay, greyed out until it is linked again.';

  @override
  String get linkedRootEmpty => 'No playable file in this folder.';

  @override
  String get linkedRootSearchHint => 'Search in this folder';

  @override
  String linkedRootSearchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '$count match',
      zero: 'No match',
    );
    return '$_temp0';
  }

  @override
  String get localImportFiles => 'Import files';

  @override
  String get storageLocalImports => 'Local imports';

  @override
  String get settingsVgmJapaneseTags => 'Japanese tags (GD3)';

  @override
  String get settingsVgmJapaneseTagsHelp =>
      'Prefer the Japanese title/game/artist fields of VGM tags when present.';

  @override
  String get settingsVgmLoopFade => 'End fade on looping tracks';

  @override
  String get settingsVgmLoopFadeHelp =>
      'The VGM format has no fade-out: a looping track plays its loop twice, then fades over this time. Off = hard stop. Tracks without a loop end as written.';

  @override
  String get localImportFolder => 'Import a folder';

  @override
  String get localLibraryTitle => 'On this device';

  @override
  String get libraryOnAnotherDevice => 'On another device';

  @override
  String get libraryHideElsewhere => 'Hide items not on this device';

  @override
  String get localLibraryEmpty =>
      'No local imports yet. Use “Import files” or “Import a folder” from Home.';

  @override
  String queueLimitReached(int count) {
    return 'Queue limited to the first $count tracks';
  }

  @override
  String localDeleteTrackConfirm(String name) {
    return 'Delete “$name”? The file and its companion files (artwork…) will be removed.';
  }

  @override
  String localDeleteFolderConfirm(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete folder “$name” and its $count tracks?',
      one: 'Delete folder “$name” and its $count track?',
    );
    return '$_temp0';
  }

  @override
  String localImportDone(int count) {
    return '$count track(s) imported to library';
  }

  @override
  String localImportDoneAlbums(int tracks, int albums) {
    return '$tracks track(s) imported — $albums album(s)';
  }

  @override
  String localImportFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get settingsCrossfadeHelp =>
      'Blends the end of each track into the start of the next. At 0, playback is still gapless.';

  @override
  String get settingsMinSubsongSection => 'Short subsongs';

  @override
  String get settingsMinSubsongTitle => 'Minimum length';

  @override
  String get settingsMinSubsongHelp =>
      'Subsongs shorter than this stay out of the list and the queue — a game file often holds more sound effects than music. At 0 nothing is dropped; a length the decoder cannot tell is never treated as short.';

  @override
  String get localNewFolder => 'New folder';

  @override
  String get localFolderName => 'Folder name';

  @override
  String get localRename => 'Rename';

  @override
  String get localMoveTo => 'Move to…';

  @override
  String get localMove => 'Move';

  @override
  String get localMoveNothing => 'Nothing moved';

  @override
  String get localNameInvalid => 'Invalid name';

  @override
  String get localNameTaken => 'That name is already taken';

  @override
  String get localMoveIntoItself => 'A folder cannot be moved into itself';

  @override
  String get localManageFailed => 'Operation failed';

  @override
  String subsongSkippedShort(int seconds) {
    return 'Not queued: under $seconds s (Settings → Playback)';
  }

  @override
  String get settingsAutoplaySection => 'Autoplay';

  @override
  String get settingsAutoplayTitle => 'Keep playing after the queue';

  @override
  String get settingsAutoplaySubtitle =>
      'When the queue nears its end, similar tracks are added to it. The ∞ button in the queue is the same setting.';

  @override
  String get settingsAutoplaySize => 'Tracks added each time';

  @override
  String get settingsAutoplayMode => 'How tracks are chosen';

  @override
  String get settingsAutoplayModeAuto => 'Automatic';

  @override
  String get settingsAutoplayModeAutoHint =>
      'Same artists first, then their groups, then the same collection.';

  @override
  String get settingsAutoplayModeArtist => 'Same artists';

  @override
  String get settingsAutoplayModeArtistHint =>
      'Only tracks by the artists that just played.';

  @override
  String get settingsAutoplayModeGroup => 'Same groups';

  @override
  String get settingsAutoplayModeGroupHint =>
      'Tracks by the groups those artists belong to.';

  @override
  String get settingsAutoplayModeCollection => 'Same collection';

  @override
  String get settingsAutoplayModeCollectionHint =>
      'Random tracks from the same collection, same platform first.';

  @override
  String get settingsAutoplayModeRecent => 'Recent listens';

  @override
  String get settingsAutoplayModeRecentHint =>
      'Picked from what you listened to lately, not only from the queue.';

  @override
  String get settingsQueuePrefetchSection => 'Queue downloads';

  @override
  String get settingsQueuePrefetchTitle => 'Download the whole queue';

  @override
  String get settingsQueuePrefetchSubtitle =>
      'One file at a time; the next missing track starts as soon as the previous one lands. Off: only the next track is fetched.';

  @override
  String get settingsCdRipDeclickSection => 'CD rips';

  @override
  String get settingsCdRipDeclickTitle => 'Remove clicks at track start';

  @override
  String get settingsCdRipDeclickSubtitle =>
      'Bad CD rips (mp3, ape, ogg, flac…) often open on a few corrupt samples. They are repaired until 200 ms of real music has played; the filter then steps aside.';

  @override
  String get settingsSilenceSkipTitle => 'Skip to the next track on silence';

  @override
  String get settingsSilenceSkipSubtitle =>
      'Moves on automatically when the output stays silent';

  @override
  String get settingsSilenceDelay => 'Silence delay';

  @override
  String get settingsDefaultDuration => 'Default duration';

  @override
  String get settingsDefaultDurationHelp =>
      'Used when a track reports no known duration (no tag, no server metadata) — keeps it from playing or looping forever. Never applies to Amiga tracks (UADE), which have their own songlength database.';

  @override
  String get settingsForcedLoopHeader => 'Forced loop / fade-out';

  @override
  String get settingsForcedLoopHelp =>
      'Some formats loop a specific section (VGM, tracker modules…); others don\'t. \"Infinite\" ignores the track\'s natural end.';

  @override
  String get settingsForceLoopCount => 'Force the number of loops';

  @override
  String get settingsLoopCount => 'Number of loops';

  @override
  String get settingsForceFadeout => 'Force a fade-out';

  @override
  String get settingsFadeoutDuration => 'Fade duration';

  @override
  String get settingsResetEnginesTitle => 'Reset engine settings?';

  @override
  String get settingsResetEnginesBody =>
      'All engine settings will go back to their default values.';

  @override
  String get settingsResetDefaultsTitle => 'Reset to default values';

  @override
  String get settingsResetDefaultsSubtitle => 'All engines';

  @override
  String get settingsDefaultDecoders => 'Default decoders';

  @override
  String get settingsDefaultDecodersSubtitle =>
      'Formats several engines can play';

  @override
  String get settingsDecodersHelp =>
      'Some formats can be played by several engines. Pick which one to use by default — every other format is routed automatically.';

  @override
  String get settingsDecoderAmigaTrackers => 'Amiga modules (mod, med, okt…)';

  @override
  String get settingsEngineOpenmptSubtitle => 'Trackers — MOD, XM, S3M, IT…';

  @override
  String get settingsEngineXmpSubtitle =>
      'Modules libopenmpt cannot read — .musx, .liq, .fnk…';

  @override
  String get settingsEngineGmeSubtitle =>
      'SPC, VGM(gme), KSS, AY… — EQ, stereo';

  @override
  String get settingsEngineNsfSubtitle =>
      'NES / NSF — quality, filters, per-chip options';

  @override
  String get settingsEngineGbsSubtitle => 'Game Boy / GBS — high-pass filter';

  @override
  String get settingsEngineMidiSubtitle => 'MIDI — SoundFont in use';

  @override
  String get settingsEngineGsfSubtitle =>
      'GBA / GSF — interpolation, low-pass, echo';

  @override
  String get settingsEngineUadeSubtitle =>
      'Amiga — panning, headphones, gain, LED';

  @override
  String get settingsEngineSidSubtitle =>
      'C64 / SID — clock, model, ReSIDfp filters';

  @override
  String get settingsEngineAdplugSubtitle =>
      'AdLib OPL — stereo/surround harmonic mode';

  @override
  String get settingsEngineHeSubtitle => 'PSF / PS1-PS2 — SPU, reverb';

  @override
  String get settingsEngineVgmSubtitle =>
      'VGM / S98 / DRO — YM2612, OPL3, QSound cores…';

  @override
  String get settingsMasterVolume => 'Master volume';

  @override
  String get settingsAmplification => 'Amplification';

  @override
  String get settingsAmigaFilter => 'Amiga filter';

  @override
  String get settingsInterpolation => 'Interpolation';

  @override
  String get settingsPolyphony => 'Polyphony';

  @override
  String get settingsReverb => 'Reverb';

  @override
  String get settingsChorus => 'Chorus';

  @override
  String get playbackMt32NoRoms =>
      'This MIDI was written for a Roland MT-32. Without its ROMs it plays on the SoundFont, with instruments mapped to General MIDI — import the ROMs in Settings › Engines › Munt for the real thing.';

  @override
  String get settingsMidiMt32ToGm => 'Adapt MT-32 files';

  @override
  String get settingsMidiMt32ToGmSubtitle =>
      'A MIDI written for a Roland MT-32 numbers its programs in the MT-32\'s own list: mapped to their closest General MIDI equivalent, it plays with plausible instruments instead of random ones.';

  @override
  String get settingsInterpNone => 'None';

  @override
  String get settingsInterpLinear => 'Linear';

  @override
  String get settingsInterpCubic => 'Cubic';

  @override
  String get settingsInterpSinc => 'Sinc (best)';

  @override
  String get settingsStereoSeparation => 'Stereo separation';

  @override
  String get settingsGmeSilenceSubtitle =>
      'Ends the track when the engine detects a long silence';

  @override
  String get settingsStereoDepth => 'Stereo depth';

  @override
  String get settingsEqualizer => 'Equalizer';

  @override
  String get settingsGmeEqSubtitle =>
      'AY, GBS, HES, KSS, NSF, NSFe, SAP, VGM — no effect on SPC';

  @override
  String get settingsBass => 'Bass';

  @override
  String get settingsTreble => 'Treble';

  @override
  String get settingsAppliedLive =>
      'Applied immediately, even during playback.';

  @override
  String get settingsAppliedNextTrack => 'Applied to the next track loaded.';

  @override
  String get settingsSidEmulation => 'Emulation';

  @override
  String get settingsSidResidfp => 'ReSIDfp (accurate)';

  @override
  String get settingsSidLite => 'SIDLite (fast)';

  @override
  String get settingsSidSampling => 'Sampling';

  @override
  String get settingsSidSamplingInterp => 'Interpolation (fast)';

  @override
  String get settingsSidSamplingResample => 'Resample (best)';

  @override
  String get settingsSidClock => 'Clock';

  @override
  String get settingsSidModel => 'SID model';

  @override
  String get settingsSidFilter => 'SID filter';

  @override
  String get settingsSidForceSecond => 'Force a 2nd SID';

  @override
  String get settingsSidSecondSubtitle => 'Stereo 2SID tunes';

  @override
  String get settingsSidSecondAddr => '2nd SID address';

  @override
  String get settingsSidForceThird => 'Force a 3rd SID';

  @override
  String get settingsSidThirdAddr => '3rd SID address';

  @override
  String get settingsSidAutoFilter => 'Auto 6581 filter range';

  @override
  String get settingsSidAutoFilterSubtitle =>
      'Value recommended for the tune\'s author (sidplayfp tables)';

  @override
  String get settingsSid6581Range => '6581 filter range';

  @override
  String get settingsSid6581Curve => '6581 filter curve';

  @override
  String get settingsSid8580Curve => '8580 filter curve';

  @override
  String get settingsSidNote =>
      'SID filter and curves are applied live; emulation/sampling/clock/model/2nd-3rd SID take effect on the next track.';

  @override
  String get settingsAudioOutput => 'Audio output';

  @override
  String get settingsAdplugNote =>
      'Surround: two slightly detuned OPL chips. Applied to the next track.';

  @override
  String get settingsHeSpuMain => 'Main voices (SPU)';

  @override
  String get settingsHeSpuReverb => 'Reverb (SPU)';

  @override
  String get settingsNsfQuality => 'Quality (nsfplay)';

  @override
  String get settingsNsfFade => 'End fade';

  @override
  String get settingsNsfFadeHelp =>
      'Fade-out at the end of a track, when the file gives none (an .m3u or NSFe can set its own). It is part of the track\'s length. Off = hard stop.';

  @override
  String get settingsGmeFadeHelp =>
      'Fade-out at the end of a track, when the file gives none (an NSFe, an .m3u or an SPC tag can set its own). It comes after the track\'s length; a file without a length plays 2:30. Off = hard stop. Applied to the next track loaded.';

  @override
  String get settingsNezFadeHelp =>
      'Fade-out at the end of a track. HES and SGC files have no length: a track lasts the catalogue length, else Playback → Default duration, fade included. Off = hard stop. Applied to the next track loaded.';

  @override
  String get settingsEngineNezSubtitle => 'HES, SGC — end fade';

  @override
  String get settingsLowpassFilter => 'Low-pass filter';

  @override
  String get settingsHighpassFilter => 'High-pass filter';

  @override
  String get settingsRegion => 'Region';

  @override
  String get settingsNsfRegionNtscForced => 'NTSC forced';

  @override
  String get settingsNsfRegionPalForced => 'PAL forced';

  @override
  String get settingsNsfRegionDendyForced => 'Dendy forced';

  @override
  String get settingsNsfForceIrq => 'Force IRQ';

  @override
  String get settingsNsfApu1Title => '2A03 — pulses (APU1)';

  @override
  String get settingsNsfApu2Title => '2A03 — triangle / noise / DPCM (APU2)';

  @override
  String get settingsNsfUnmuteOnReset => 'Unmute on reset';

  @override
  String get settingsNsfPhaseRefresh => 'Refresh phase';

  @override
  String get settingsNsfPhaseRefreshSubtitle =>
      'Reset the phase when the period is written';

  @override
  String get settingsNsfNonlinearMixer => 'Non-linear mixing';

  @override
  String get settingsNsfApu1NonlinearSubtitle =>
      'The 2A03\'s real mix (otherwise linear)';

  @override
  String get settingsNsfDutySwap => 'Swap duty cycles';

  @override
  String get settingsNsfDutySwapSubtitle => 'Order of the 25% / 50% duties';

  @override
  String get settingsNsfNegateSweep => 'Negative sweep on init';

  @override
  String get settingsNsfEnable4011 => 'Register \$4011 enabled';

  @override
  String get settingsNsfEnable4011Subtitle =>
      'Direct DAC output (original clicks)';

  @override
  String get settingsNsfPeriodicNoise => 'Periodic noise';

  @override
  String get settingsNsfPeriodicNoiseSubtitle =>
      'Short mode of the noise generator';

  @override
  String get settingsNsfDpcmAntiClick => 'DPCM anti-click';

  @override
  String get settingsNsfRandomizeNoise => 'Randomize noise on init';

  @override
  String get settingsNsfTriangleMute => 'Mute the triangle';

  @override
  String get settingsNsfTriangleMuteSubtitle =>
      'Silences the triangle at ultrasonic periods';

  @override
  String get settingsNsfRandomizeTri => 'Randomize triangle on init';

  @override
  String get settingsNsfDpcmReverse => 'Reversed DPCM';

  @override
  String get settingsNsfN163Serial => 'Serial multiplexing';

  @override
  String get settingsNsfN163SerialSubtitle =>
      'The real N163 buzz on multi-voice tunes';

  @override
  String get settingsNsfN163PhaseReadOnly => 'Read-only phase';

  @override
  String get settingsNsfN163LimitWavelength => 'Limit the wavelength';

  @override
  String get settingsNsfFdsCutoff => 'Low-pass cutoff';

  @override
  String get settingsNsfFds4085Reset => '\$4085 reset';

  @override
  String get settingsNsfFdsWriteProtect => 'Write protection';

  @override
  String get settingsNsfVrc7Patch => 'Patch set';

  @override
  String get settingsNsfVrc7Opll => 'OPLL mode';

  @override
  String get settingsNsfVrc7OpllSubtitle =>
      'Emulate a YM2413 instead of the VRC7';

  @override
  String get settingsGbsHpFilter => 'High-pass filter (gbsplay)';

  @override
  String get settingsEnginePsgplaySubtitle =>
      'Atari ST / SNDH — YM2149 channel mix';

  @override
  String get settingsPsgMix => 'PSG channel mix';

  @override
  String get settingsPsgMixEmpiric => 'Empiric (Atari ST)';

  @override
  String get settingsPsgMixLinear => 'Linear';

  @override
  String get settingsPsgMixStereo => 'Stereo';

  @override
  String get settingsPsgMixEmpiricHint =>
      'The three channels mixed as on a real Atari ST (measured levels): a crunchy sound, in mono.';

  @override
  String get settingsPsgMixLinearHint =>
      'A plain sum of the three channels: a cleaner sound, in mono.';

  @override
  String get settingsPsgMixStereoHint =>
      'Linear mix, each channel placed between left and right.';

  @override
  String settingsPsgPanVoice(String voice) {
    return 'Channel $voice';
  }

  @override
  String get settingsPsgPanCentre => 'Centre';

  @override
  String settingsPsgPanLeft(int percent) {
    return 'Left $percent %';
  }

  @override
  String settingsPsgPanRight(int percent) {
    return 'Right $percent %';
  }

  @override
  String get settingsGbsFilterDmg => 'DMG (classic GB)';

  @override
  String get settingsGbsFilterCgb => 'CGB (GB Color)';

  @override
  String get settingsEcho => 'Echo';

  @override
  String get settingsUadePostfx => 'Post-processing';

  @override
  String get settingsUadePostfxSubtitle =>
      'Enables the effect chain (required for everything below)';

  @override
  String get settingsUadePan => 'Panning (stereo separation)';

  @override
  String get settingsUadePanValue => 'Panning amount';

  @override
  String get settingsUadeHeadphones => 'Headphones';

  @override
  String get settingsUadeLed => 'LED (Paula filter)';

  @override
  String get settingsUadeLedAuto => 'Auto (per tune)';

  @override
  String get settingsUadeLedOn => 'Forced ON';

  @override
  String get settingsUadeLedOff => 'Forced OFF';

  @override
  String get settingsUadeFilterType => 'Filter type';

  @override
  String get settingsUadeGain => 'Gain';

  @override
  String get settingsUadeGainValue => 'Gain amount';

  @override
  String get settingsSoundfontLoading => 'Loading the catalogue…';

  @override
  String settingsSoundfontCatalogueError(String error) {
    return 'Catalogue unavailable ($error)';
  }

  @override
  String settingsSoundfontDownloadFailed(String error) {
    return 'Download failed: $error';
  }

  @override
  String get settingsSoundfontImport => 'Import a SoundFont…';

  @override
  String get settingsSoundfontImportSubtitle =>
      'Choose an .sf2 file on this device';

  @override
  String get settingsSoundfontImported => 'Imported';

  @override
  String get settingsSoundfontInvalid => 'That file is not a SoundFont (.sf2)';

  @override
  String settingsSoundfontImportFailed(String error) {
    return 'Import failed — $error';
  }

  @override
  String get settingsSoundfontDelete => 'Delete the file';

  @override
  String get settingsCreditsHeader => 'Credits & licenses';

  @override
  String get settingsRightsNotice =>
      'Rewamp is a player: it hosts no files and distributes no music. Tracks come from online preservation archives and remain the property of their rights holders. It is your responsibility to ensure that listening to them, downloading them and keeping them complies with the applicable rights and with the law of your country.';

  @override
  String settingsFormatsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count formats supported',
      one: '$count format supported',
    );
    return '$_temp0';
  }

  @override
  String settingsFormatsEngines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spread across $count playback engines — see the details',
      one: 'Handled by $count playback engine — see the details',
    );
    return '$_temp0';
  }

  @override
  String get settingsUadeDataTitle => 'Amiga songlengths & metadata';

  @override
  String get settingsUadeDataSubtitle =>
      'audacious-uade songdb by Matti Tiainen (mvtiaine), CC BY-NC-SA 4.0.';

  @override
  String get settingsGb64Title => 'C64 / SID data & cover art';

  @override
  String get settingsGb64Subtitle =>
      'GameBase64 (gb64.com) — C64 game metadata and visuals.';

  @override
  String get settingsFt2FontTitle => 'FastTracker 2 font';

  @override
  String get settingsFt2FontSubtitle =>
      'The pattern visualizer\'s FastTracker II style uses the FT2 bitmap font from ft2-clone by 8bitbubsy (16-bits.org).';

  @override
  String settingsLinkCopied(String url) {
    return '$url copied';
  }

  @override
  String get settingsOpenLink => 'Open link';

  @override
  String get settingsEnginesHeader => 'Playback engines';

  @override
  String get settingsComponentsHeader => 'Other components';

  @override
  String get settingsResetAll => 'Reset all settings';

  @override
  String get settingsResetAllSubtitle =>
      'General, Visualization, Playback, Engines — not the library';

  @override
  String get settingsResetAllTitle => 'Reset all settings?';

  @override
  String get settingsResetAllBody =>
      'General, Visualization, Playback and every engine will go back to their default values. Your library and history are untouched.';

  @override
  String get settingsRenewUserId => 'Renew the anonymous ID';

  @override
  String get settingsRenewUserIdTitle => 'Renew the anonymous ID?';

  @override
  String get settingsRenewUserIdBody =>
      'A new anonymous ID will be created for server statistics.\n\nThe old one will no longer be used. Your local history and favorites are unaffected.';

  @override
  String get settingsRenewUserIdFailed => 'Failed — server unreachable';

  @override
  String settingsNewUserId(String id) {
    return 'New ID: $id';
  }

  @override
  String settingsUserIdValue(String id) {
    return 'ID: $id';
  }

  @override
  String get settingsNoUserId => 'No ID registered';

  @override
  String get settingsCleanDb => 'Clean up the local database';

  @override
  String get settingsCleanDbSubtitle =>
      'Removes entries whose file no longer exists (deleted downloads, old errors)';

  @override
  String settingsOrphansRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orphan entries removed',
      one: '$count orphan entry removed',
    );
    return '$_temp0';
  }

  @override
  String get settingsDbClean => 'Local database is clean — nothing to remove';

  @override
  String get settingsClearCache => 'Clear the cache (artwork & metadata)';

  @override
  String get settingsClearCacheSubtitle =>
      'Removes cached covers and fetched metadata (STIL, songlengths) — re-downloaded on the next play';

  @override
  String settingsCacheCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cache cleared ($count covers)',
      one: 'Cache cleared ($count cover)',
    );
    return '$_temp0';
  }

  @override
  String get storageTitle => 'Storage';

  @override
  String get storageSubtitle => 'What the app keeps on disk, with deletion';

  @override
  String get storageDownloads => 'Downloads';

  @override
  String get storageArtworkCache => 'Artwork cache';

  @override
  String get storageSoundfonts => 'SoundFonts';

  @override
  String get storagePresets => 'Visualizer presets';

  @override
  String get storageOpenedFiles => 'Opened files';

  @override
  String get storageOpenedEmpty =>
      'Files opened from outside the app (share, “Open with”, the file picker on mobile) are copied here.';

  @override
  String get storageInUse => 'in a playlist or library';

  @override
  String get storageDeleteAll => 'Delete all';

  @override
  String get storageClear => 'Clear';

  @override
  String get storageDeleteSelection => 'Delete selection';

  @override
  String get storageSelectAll => 'Select all';

  @override
  String get storageFilterHint => 'Filter by name';

  @override
  String get storageNoMatch => 'No file matches this filter.';

  @override
  String storageSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '$count selected',
    );
    return '$_temp0';
  }

  @override
  String storageDeleteSelectionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count files?',
      one: 'Delete $count file?',
    );
    return '$_temp0';
  }

  @override
  String storageDeleteSelectionInUseBody(int count, int inUse) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Delete $count files? $inUse of them are used by a playlist or the library — those entries will lose their file.',
    );
    return '$_temp0';
  }

  @override
  String get storageDownloadsClearBody =>
      'Delete every downloaded file and its library rows? Favourites and playlists keep their entries, but the files will need downloading again.';

  @override
  String get storageSoundfontsClearBody =>
      'Delete every SoundFont, imported ones included? Catalogue SoundFonts re-download on demand; imported files are lost.';

  @override
  String get storagePresetsClearBody =>
      'Delete downloaded preset packs and imported presets? Bundled presets are kept; packs re-download on demand, imported files are lost.';

  @override
  String get storageOpenedDeleteAllTitle => 'Delete opened files';

  @override
  String get storageInUseDeleteTitle => 'File in use';

  @override
  String get storageInUseDeleteBody =>
      'A playlist or the library still points at this file. Deleting it will leave those entries without their file.';

  @override
  String storageCategoryStat(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files — $size',
      one: '$count file — $size',
    );
    return '$_temp0';
  }

  @override
  String storageDownloadsSubtitle(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files — $size · managed from albums and tracks',
      one: '$count file — $size · managed from albums and tracks',
    );
    return '$_temp0';
  }

  @override
  String storageOpenedDeleteAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Delete $count files? Files used by a playlist or the library are kept.',
      one:
          'Delete $count file? Files used by a playlist or the library are kept.',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetStats => 'Reset the statistics';

  @override
  String get settingsResetStatsSubtitle =>
      'Removes the listening history and the play counters';

  @override
  String get settingsClearStatsTitle => 'Reset the statistics?';

  @override
  String get settingsClearStatsBody =>
      'This will permanently delete:\n• the whole listening history\n• the play counters\n\nYour favorites and your library are unaffected.';

  @override
  String get settingsStatsCleared => 'Statistics deleted';

  @override
  String get settingsResetDatabase => 'Reset the database';

  @override
  String get settingsResetDatabaseSubtitle =>
      'Deletes everything: history, favorites, playlists, cache';

  @override
  String get settingsResetDbTitle => 'Reset the database?';

  @override
  String get settingsCleanLocalTitle => 'Clean up unplayable local entries';

  @override
  String get cleanStageScan => 'Scanning entries…';

  @override
  String get cleanStageSync => 'Syncing with your account…';

  @override
  String get cleanStagePurge => 'Removing from your account…';

  @override
  String get cleanStageDelete => 'Removing locally…';

  @override
  String get settingsCleanLocalBody =>
      'Library entries naming a file that is no longer on this device. They are removed from your account too, so they disappear from your other devices.';

  @override
  String settingsCleanLocalDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries removed',
      one: '$count entry removed',
      zero: 'Nothing to clean up',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetDbBody =>
      'This will permanently delete:\n• the whole listening history\n• every counter\n• every favorite\n• every playlist\n• all cached metadata\n\nYour audio files are not deleted.';

  @override
  String get settingsDbReset => 'Database reset';

  @override
  String get settingsDeleteDownloads => 'Delete the downloads';

  @override
  String get settingsDeleteDownloadsSubtitle =>
      'Deletes every file in the online folder (tracks, artwork)';

  @override
  String get settingsCleanAll => 'Clean the local database and cache';

  @override
  String get settingsCleanAllSubtitle =>
      'Removes entries whose file is gone, library entries pointing at files kept on another device, and the artwork & metadata cache';

  @override
  String get settingsCleanAllConfirmBody =>
      'Library entries pointing at files kept on another device are also removed from your account, so from your other devices. Artwork and metadata are re-downloaded on next play.';

  @override
  String get settingsDataAdvanced => 'Advanced';

  @override
  String get settingsDataAdvancedSubtitle =>
      'Each cleanup step on its own, the cache, and the resets';

  @override
  String get settingsDataGroupDb => 'Database';

  @override
  String get settingsDataGroupCache => 'Cache';

  @override
  String get settingsDataGroupReset => 'Reset';

  @override
  String get settingsDeleteDownloadsTitle => 'Delete the downloads?';

  @override
  String get settingsDeleteDownloadsBody =>
      'This will permanently delete every downloaded file (tracks, albums, artwork) from the online folder.\n\nThe database entries will stay but will point at files that no longer exist.';

  @override
  String get settingsDownloadsDeleted => 'Downloads deleted';

  @override
  String get settingsColor => 'Color';

  @override
  String get settingsPmPresets => 'Presets';

  @override
  String get settingsPmRandomNext => 'Random next preset';

  @override
  String get settingsPmRandomNextSubtitle => 'Off: play the presets in order';

  @override
  String get settingsPmLockPreset => 'Lock the preset';

  @override
  String get settingsPmLockPresetSubtitle => 'No automatic switching';

  @override
  String get settingsPmPresetDuration => 'Time between presets';

  @override
  String get settingsPmTransitions => 'Transitions';

  @override
  String get settingsPmBlend => 'Cross-fade transition';

  @override
  String get settingsPmBlendSubtitle => 'Off: switch presets instantly';

  @override
  String get settingsPmTransitionStyle => 'Transition style';

  @override
  String get settingsPmTransitionStyleSubtitle =>
      'Which pattern the blend uses';

  @override
  String get settingsPmTransitionRandom => 'Random';

  @override
  String get settingsPmHardcut => 'Hardcut';

  @override
  String get settingsPmShowPresetName => 'Show the preset name when it changes';

  @override
  String get settingsPmHardcutSubtitle => 'Beat-synced preset switching';

  @override
  String get settingsPmHardcutTime => 'Hardcut: minimum time';

  @override
  String get settingsPmHardcutSensitivity => 'Hardcut: sensitivity';

  @override
  String get settingsPmRendering => 'Rendering';

  @override
  String get settingsPmQuality => 'Quality';

  @override
  String get settingsPmQualitySubtitle =>
      'Render resolution (Max = native resolution)';

  @override
  String get settingsPmBeatSensitivity => 'Beat sensitivity';

  @override
  String get settingsPmAspectRatio => 'Respect the aspect ratio';

  @override
  String get settingsPmAspectRatioSubtitle => 'For the shaders that support it';

  @override
  String get settingsPmPermissive => 'Permissive mode';

  @override
  String get settingsPmPermissiveSubtitle =>
      'Load .milk files that have script errors';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountSubtitle => 'Save and sync your library';

  @override
  String get accountAnonymous => 'Anonymous account';

  @override
  String get accountAnonymousExplain =>
      'Your favourites and your history are stored on the server, but only this device can reach them. Add an email address to find them again elsewhere.';

  @override
  String get accountEmailAttached =>
      'Address confirmed — this account can be restored';

  @override
  String get accountEmailPending => 'Address not confirmed yet';

  @override
  String get accountInsecureStorage =>
      'This device\'s secure storage is unavailable: the account identifier is stored unencrypted.';

  @override
  String get accountSaveCta => 'Save my account';

  @override
  String get accountStatSongs => 'Favourite tracks';

  @override
  String get accountStatAlbums => 'Favourite albums';

  @override
  String get accountStatPlays => 'Plays';

  @override
  String get accountCreatedLabel => 'Created';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountRevoke => 'Log out everywhere';

  @override
  String get accountRevokeSubtitle => 'Signs out every other device';

  @override
  String get accountRevokeBody =>
      'Every other device is signed out. This one stays connected.';

  @override
  String get accountRevokeDone => 'Other devices signed out';

  @override
  String get accountDelete => 'Delete my account';

  @override
  String get accountDeleteSubtitle =>
      'Erases the account and its data on the server. Irreversible.';

  @override
  String accountDeleteBody(int items, int lists) {
    return '$items favourites and $lists playlists will be deleted from the server. This cannot be undone.';
  }

  @override
  String get accountDeleteKeepsLocal =>
      'Your downloads and this device\'s library are not affected.';

  @override
  String get accountDeleteDone => 'Account deleted';

  @override
  String get accountSignOutSubtitle =>
      'This device goes back to a new, empty account';

  @override
  String get accountSignOutTitle => 'Sign out?';

  @override
  String accountSignOutBody(String email) {
    return 'You can come back to this account with a code sent to $email.';
  }

  @override
  String get accountSignedOut => 'Signed out';

  @override
  String get accountNoSignOut => 'Signing out is unavailable';

  @override
  String get accountNoSignOutSubtitle =>
      'Without an email address, this account could never be recovered.';

  @override
  String get accountDetach => 'Unlink address';

  @override
  String get accountDetachSubtitle =>
      'The account goes back to anonymous, no data is deleted';

  @override
  String get accountDetachBody =>
      'Without an address, this account can no longer be recovered from another device.';

  @override
  String get accountDetachDone => 'Address unlinked';

  @override
  String get accountOffline => 'Account unavailable offline';

  @override
  String get accountEmailTitle => 'Email address';

  @override
  String get accountEmailExplain =>
      'We send you a 6-digit code to confirm the address. It is only used to recover your account.';

  @override
  String get accountEmailLabel => 'Email address';

  @override
  String get accountCodeTitle => 'Confirmation code';

  @override
  String accountCodeExplain(String email) {
    return 'Code sent to $email. It is valid for 10 minutes.';
  }

  @override
  String get accountCodeLabel => '6-digit code';

  @override
  String get accountSendCode => 'Send the code';

  @override
  String get accountVerify => 'Confirm';

  @override
  String get accountResend => 'Resend the code';

  @override
  String accountResendIn(int n) {
    return 'Resend in $n s';
  }

  @override
  String get accountCheckSpam =>
      'The email can take up to a minute to arrive — check your spam folder.';

  @override
  String get accountErrorInvalidEmail => 'Invalid address';

  @override
  String get accountErrorTooMany =>
      'Too many requests, try again in a few minutes';

  @override
  String get accountErrorInvalidCode => 'Wrong or expired code';

  @override
  String get accountErrorCodeLength => 'The code has 6 digits';

  @override
  String get albumOfflinePartial =>
      'Offline — showing what is already on this device';

  @override
  String get accountErrorNetwork => 'Connection failed, try again';

  @override
  String get accountMergeTitle => 'Merge this library?';

  @override
  String accountMergeBody(String email) {
    return 'This device\'s favourites and history will be added to the $email account. This cannot be undone.';
  }

  @override
  String get accountMergeConfirm => 'Merge';

  @override
  String get accountCarryLocal => 'Keep this device\'s favourites';

  @override
  String accountCarryLocalOn(int n) {
    return 'The $n favourites and the playlists on this device are added to the account.';
  }

  @override
  String get accountCarryLocalOff =>
      'They are deleted from this device and replaced by the account\'s. Downloaded files are kept.';

  @override
  String get accountDropLocalTitle => 'Drop this device\'s data?';

  @override
  String get accountCreatedOk => 'Account saved, your library is backed up';

  @override
  String get accountMergedOk => 'Signed in — your local favourites were added';

  @override
  String get accountSignedInOk => 'Signed in';

  @override
  String get playlistEntryMissing => 'File missing on this device';

  @override
  String get playlistEntryMissingRestorable =>
      'File missing — can be downloaded again';

  @override
  String playlistMissingCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n missing',
      one: '$n missing',
    );
    return '$_temp0';
  }

  @override
  String get playlistBackupToAccount => 'Back up to my account';

  @override
  String get playlistBackupSubtitle =>
      'Keeps this playlist even if the app is reinstalled';

  @override
  String get playlistBackupUpdate => 'Update the backup';

  @override
  String get playlistBackupUpdateSubtitle =>
      'Replaces the account copy with this version';

  @override
  String get playlistBackupStop => 'Stop backing up';

  @override
  String get playlistBackupStopped => 'Backup removed';

  @override
  String get playlistBackupDone => 'Playlist backed up';

  @override
  String get playlistBackupFailed => 'Backup failed';

  @override
  String get playlistBackupNoAccount => 'No account on this device';

  @override
  String get playlistSyncTooltip => 'Sync with my account';

  @override
  String get playlistSyncRunning => 'Syncing…';

  @override
  String get playlistSyncDone => 'Playlists synced';

  @override
  String get playlistSyncPartial => 'Some playlists could not be backed up';

  @override
  String get playlistFetchMissing => 'Download the missing tracks';

  @override
  String get playlistFetchDone => 'Missing tracks downloaded';

  @override
  String get playlistFetchPartial => 'Some tracks could not be downloaded';

  @override
  String get playlistEntryFetchFailed => 'This track could not be downloaded';

  @override
  String get accountStatPlaylists => 'Playlists';

  @override
  String get accountSyncNow => 'Sync now';

  @override
  String get accountSyncAuto => 'Runs on its own in the background';

  @override
  String get accountSyncAnonymous =>
      'Backed up to the server. Add an email to sync another device.';

  @override
  String get accountSyncPending => 'Changes waiting to be sent';

  @override
  String accountSyncLast(String when) {
    return 'Last sync: $when';
  }

  @override
  String get accountSyncDone => 'Sync done';

  @override
  String get accountSyncFailed => 'Sync failed, will retry';

  @override
  String get podiumFirst => '1st';

  @override
  String get podiumSecond => '2nd';

  @override
  String get podiumThird => '3rd';

  @override
  String podiumMusicOf(String production, String place, String compo) {
    return 'music of $production, $place — $compo';
  }

  @override
  String podiumContains(String place, String compo) {
    return 'contains the $place of $compo';
  }

  @override
  String get podiumBrowserTitle => 'Podiums';

  @override
  String get podiumHubBias => 'Each song counts once, for its best placing.';

  @override
  String get podiumRecentWinners => 'Recent winners';

  @override
  String get podiumRecentWinnersSubtitle =>
      'Gold of the last two years, newest compos first';

  @override
  String get podiumViaSelf => 'Music compos';

  @override
  String get podiumViaSelfSubtitle => 'The song itself competed';

  @override
  String get podiumViaProduction => 'Demo soundtracks';

  @override
  String get podiumViaProductionSubtitle => 'The demo or game it scores placed';

  @override
  String get podiumByKind => 'By compo kind';

  @override
  String get podiumByEra => 'By era';

  @override
  String get podiumByParty => 'By party';

  @override
  String get podiumByPartySubtitle => 'Party series ranked by medals';

  @override
  String get podiumTopArtists => 'Most awarded artists';

  @override
  String get podiumAll => 'All podiums';

  @override
  String get podiumAllSubtitle => 'Newest compos first, then by rank';

  @override
  String get podiumChipVia => 'Nature';

  @override
  String get podiumChipKind => 'Compo kind';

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
  String get compoKindExecutable => 'Executable';

  @override
  String get compoKindOldskool => 'Oldskool';

  @override
  String get compoKindCombined => 'Combined';

  @override
  String get compoKindSoundtrack => 'Soundtrack';

  @override
  String get compoKindTrackedHint => 'Tracker modules: MOD, XM, IT…';

  @override
  String get compoKindChipHint => 'Chip music: SID, AY, NES, Game Boy…';

  @override
  String get compoKindStreamingHint => 'Streamed audio: MP3, OGG, WAV…';

  @override
  String get compoKindExecutableHint => 'Music generated by a tiny program';

  @override
  String get compoKindOldskoolHint =>
      'Vintage hardware or tracked, no streaming';

  @override
  String get compoKindCombinedHint => 'Compo with no format restriction';

  @override
  String get compoKindSoundtrackHint => 'Music of a placed demo or game';

  @override
  String podiumDecadeLabel(String decade) {
    return '${decade}s';
  }

  @override
  String get podiumSortPodium => 'Newest compos first';

  @override
  String get competitionEmpty => 'This competition has no entries';

  @override
  String get competitionEntryNoMusic =>
      'No music in the catalogue for this entry';

  @override
  String competitionEntryTunes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tunes',
      one: '$n tune',
    );
    return '$_temp0';
  }

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get onboardingWelcomeTitle => 'Welcome to Rewamp';

  @override
  String get onboardingWelcomeBody =>
      'A player for chiptunes, tracker modules and game music — Amiga, Atari, C64, consoles, arcade and PC. Listen from the great online archives, or open your own files.';

  @override
  String onboardingVersion(String version, String build) {
    return 'Version $version (build $build)';
  }

  @override
  String get onboardingExploreTitle => 'Explore';

  @override
  String get onboardingExploreBody =>
      'Browse and search tens of thousands of chiptunes and tracker modules from the great online archives, by artist, album, platform or party. Tap to listen, download to keep.';

  @override
  String get onboardingLibraryTitle => 'Your library';

  @override
  String get onboardingLibraryBody =>
      'Save what you like, build playlists, organise them in folders. Anything downloaded plays offline, and your library follows you across devices once you sign in.';

  @override
  String get onboardingPlayerTitle => 'The player';

  @override
  String get onboardingPlayerBody =>
      'Swipe to change track, and open the visualizers: oscilloscope, per-voice scopes, scrolling notes, tracker grid. Multi-track files expose their subsongs, and every voice can be muted on its own.';

  @override
  String get onboardingReplayTitle => 'Welcome tour';

  @override
  String get onboardingReplaySubtitle =>
      'Replay the introduction and the feature tour';

  @override
  String get settingsPatternTitle => 'Patterns';

  @override
  String get settingsPatternSubtitle =>
      'Tracker grid: colours, columns, scrolling';

  @override
  String get patternOpaqueBg => 'Opaque background';

  @override
  String get patternOpaqueBgSubtitle => 'Hides the cover art behind the grid';

  @override
  String get commonSave => 'Save';

  @override
  String get commonImport => 'Import';

  @override
  String get accountDisplayName => 'Public name';

  @override
  String get accountDisplayNameNotSet =>
      'Not set — required to publish a playlist';

  @override
  String get accountDisplayNameHint =>
      'The name you want to be credited under.';

  @override
  String get accountDisplayNameChangeWarning =>
      'Changing it sends every playlist you published back for review.';

  @override
  String get accountDisplayNameTaken =>
      'This name is taken. Choose another one.';

  @override
  String get accountDisplayNameLength => 'Between 2 and 40 characters.';

  @override
  String get accountDisplayNameSaved => 'Public name saved';

  @override
  String accountDisplayNameBackInReview(int n) {
    return 'Playlists sent back for review: $n';
  }

  @override
  String get playlistPublish => 'Make public';

  @override
  String get playlistPublishSubtitle => 'Request publication (reviewed first)';

  @override
  String get playlistPublishTitle => 'Publish this playlist?';

  @override
  String get playlistPublishBody =>
      'It becomes visible to everyone once approved, credited to your public name. The cover comes from its tracks.';

  @override
  String get playlistPublishCta => 'Request';

  @override
  String get playlistPublishSubmitted => 'Sent for review';

  @override
  String get playlistPublishPending => 'Waiting for approval';

  @override
  String get playlistPublishApproved => 'Public';

  @override
  String playlistPublishRejected(String reason) {
    return 'Refused: $reason';
  }

  @override
  String get playlistPublishRejectedShort => 'Refused';

  @override
  String get playlistPublishNeedName =>
      'Choose the name you want to be credited under';

  @override
  String get playlistPublishNeedTracks =>
      'At least 5 tracks are needed to publish';

  @override
  String get playlistPublishHasLocal =>
      'Files from your device cannot be published — others cannot play them';

  @override
  String get playlistPublishTooManyPending =>
      'You already have 3 playlists waiting for approval';

  @override
  String get playlistPublishRefused =>
      'Publication refused: check the tracks and the pending requests';

  @override
  String get playlistPublishFailed => 'Publication failed';

  @override
  String get playlistPublishWithdrawn => 'Playlist is private again';

  @override
  String get playlistUnpublish => 'Make private';

  @override
  String get playlistUnpublishSubtitle => 'Removes it from public playlists';

  @override
  String get playlistRenamePublishedTitle => 'Rename a published playlist?';

  @override
  String get playlistRenamePublishedBody =>
      'The name is what gets reviewed: renaming sends the playlist back for approval and unpublishes it meanwhile. Adding or reordering tracks does not.';

  @override
  String playlistByAuthor(String author) {
    return 'by $author';
  }

  @override
  String get settingsSpectrumMode => 'Spectrum mode';

  @override
  String get settingsSpectrumModeStandard => 'Standard';

  @override
  String get settingsSpectrumModeColored => 'Colored';

  @override
  String get settingsSpectrumModeBeam => 'Beam';

  @override
  String get settingsSpectrumModeLine => 'Line';

  @override
  String get settingsSpectrumModeRing => 'Ring';

  @override
  String get settingsPianoMode => 'Piano look';

  @override
  String get settingsPianoModeRoll => 'Keyboards';

  @override
  String get settingsPianoModeFalling => 'Falling notes';

  @override
  String get settingsPianoColor => 'Colors';

  @override
  String get settingsPianoColorVoice => 'By voice';

  @override
  String get settingsPianoColorInstrument => 'By instrument';

  @override
  String get settingsPianoGlow => 'Glow on struck keys';

  @override
  String get settingsPianoLighting => 'Light and shadows on the keys';

  @override
  String get settingsPianoVoiceNames => 'Voice names';

  @override
  String get featuredAdditionsHeader => 'New in the catalogue';

  @override
  String get featuredAdditionsCard => 'Just added';

  @override
  String get featuredAdditionsPlaylist => 'The freshly added tunes';

  @override
  String get releaseNotesTitle => 'What\'s new';

  @override
  String get releaseNotesDataReset =>
      'Local data was reset for this version. Your library and playlists rebuild from your account; downloads start over.';

  @override
  String get releaseNotesDismiss => 'Continue';

  @override
  String get pmManagePresets => 'Manage presets';

  @override
  String get pmPickTooltip => 'Pick a preset';

  @override
  String get pmPickFilter => 'Filter presets';

  @override
  String get pmSourceTooltip => 'Preset source';

  @override
  String get pmAddToPlaylistTooltip => 'Add preset to a playlist';

  @override
  String pmSlowPresetDropped(String name) {
    return '“$name” is too heavy for this device and was set aside.';
  }

  @override
  String get pmSlowDeviceTitle => 'This device is too slow';

  @override
  String get pmSlowDeviceOff =>
      'The visualiser was turned off: this device cannot keep up with Milkdrop presets.';

  @override
  String settingsPmSlowPresets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count presets set aside',
      one: '$count preset set aside',
    );
    return '$_temp0';
  }

  @override
  String get settingsPmSlowPresetsSubtitle =>
      'Too slow on this device. Playback skips them.';

  @override
  String get settingsPmSlowPresetsRestore => 'Restore';

  @override
  String get pmSourceBundled => 'Built-in presets';

  @override
  String get pmSourceImports => 'My imports';

  @override
  String get pmSourceAll => 'All presets';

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
  String get pmNewPlaylist => 'New playlist…';

  @override
  String get pmPlaylistName => 'Playlist name';

  @override
  String get pmAddedToPlaylist => 'Added to playlist';

  @override
  String get pmAlreadyInPlaylist => 'Already in this playlist';

  @override
  String get pmTabPacks => 'Packs';

  @override
  String get pmTabBrowse => 'Browse';

  @override
  String get pmTabPlaylists => 'Playlists';

  @override
  String get pmTabPopular => 'Popular';

  @override
  String get pmTabSetAside => 'Set aside';

  @override
  String get pmSetAsideEmpty =>
      'Nothing set aside. Presets that make this device drop below 6 fps land here.';

  @override
  String get pmSetAsideRestoreAll => 'Restore all';

  @override
  String get pmInstall => 'Install';

  @override
  String get pmInstallQueued => 'Install queued';

  @override
  String get pmUninstall => 'Uninstall';

  @override
  String get pmUninstalled => 'Pack removed';

  @override
  String get pmUse => 'Use';

  @override
  String get pmDefaultPackBanner => 'Recommended starter pack';

  @override
  String pmLicense(String license) {
    return 'License: $license';
  }

  @override
  String get pmPacksOffline => 'Server unreachable';

  @override
  String get pmSearchPresets => 'Search presets…';

  @override
  String get pmPlayNow => 'Play now';

  @override
  String get pmDownloadAction => 'Download';

  @override
  String get pmDownloaded => 'Preset downloaded';

  @override
  String get pmDownloadFailed => 'Download failed';

  @override
  String pmPreviewing(String name) {
    return 'Playing: $name';
  }

  @override
  String get pmLocalSection => 'My playlists';

  @override
  String get pmCuratedSection => 'Rewamp playlists';

  @override
  String get pmImportPlaylist => 'Download and use';

  @override
  String get pmPlaylistImported => 'Playlist ready';

  @override
  String get pmImportFiles => 'Import files…';

  @override
  String pmImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count presets imported',
      one: '$count preset imported',
      zero: 'No preset imported',
    );
    return '$_temp0';
  }

  @override
  String get pmPresetsImported => 'Presets added to the projectM library';

  @override
  String get pmNoPlaylists => 'No preset playlists yet';

  @override
  String get pmSourceApplied => 'Preset source applied';

  @override
  String get pmPlaylistEmpty => 'This playlist is empty';

  @override
  String get pmDays7 => '7 days';

  @override
  String get pmDays30 => '30 days';

  @override
  String get pmDays365 => '1 year';

  @override
  String pmUsesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plays',
      one: '$count play',
    );
    return '$_temp0';
  }

  @override
  String get pmInstallFailed => 'Install failed';

  @override
  String get pmSingleDownloads => 'Individual downloads';

  @override
  String pmAvailableIn(String pack) {
    return 'Available in $pack';
  }

  @override
  String get pmCleanUp => 'Clean up';

  @override
  String pmCleanedUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count presets deleted',
      one: '$count preset deleted',
      zero: 'Nothing to clean up',
    );
    return '$_temp0';
  }

  @override
  String get pmLockAction => 'Lock this preset';

  @override
  String get pmUnlockAction => 'Unlock the preset';

  @override
  String get pmOrderRandom => 'Shuffle presets';

  @override
  String get pmOrderSequential => 'Play presets in order';

  @override
  String get pmUpdateAvailable => 'Update available';

  @override
  String get pmUpdate => 'Update';

  @override
  String get pmSelectAll => 'Select all';

  @override
  String get pmSelectNone => 'Deselect all';

  @override
  String pmSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '$count selected',
      zero: 'None selected',
    );
    return '$_temp0';
  }

  @override
  String get pmUnusedTextures => 'Unused textures';

  @override
  String pmTexturesFreed(String size) {
    return '$size freed';
  }

  @override
  String pmTexturesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count textures',
      one: '$count texture',
    );
    return '$_temp0';
  }

  @override
  String get browseCharts => 'Charts';

  @override
  String get chartsGlobal => 'Global';

  @override
  String get chartsByCollection => 'By collection';

  @override
  String get chartsTopSongs => 'Top songs';

  @override
  String get chartsTopAlbums => 'Top albums';

  @override
  String get chartsRewampSection => 'Top rewamp';

  @override
  String get chartsPublishedSection => 'Published charts';

  @override
  String chartsUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String get chartsSource => 'Source';

  @override
  String get settingsMidiSynth => 'MIDI synthesizer';

  @override
  String get settingsMidiSynthAuto =>
      'Automatic (MT-32 when the file asks for it)';

  @override
  String get settingsMidiSynthSoundfont => 'SoundFont (FluidLite)';

  @override
  String get settingsMidiSynthMt32 => 'Roland MT-32 (emulation)';

  @override
  String get settingsMt32Section => 'Roland MT-32 emulation';

  @override
  String get settingsMt32RomsTitle => 'MT-32 ROMs';

  @override
  String get settingsMt32RomsMissing =>
      'No usable ROM set — import the control and PCM ROMs of an MT-32 or CM-32L';

  @override
  String settingsMt32RomsActive(String set) {
    return 'Active set: $set';
  }

  @override
  String get settingsMt32Import => 'Import ROM files…';

  @override
  String get settingsMt32ImportSubtitle =>
      'Control + PCM ROM (.rom/.bin), MAME split halves accepted. ROMs are not distributed with the app.';

  @override
  String settingsMt32ImportRejected(String name) {
    return '$name is not a known MT-32 / CM-32L ROM';
  }

  @override
  String settingsMt32ImportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ROM files imported',
      one: '$count ROM file imported',
    );
    return '$_temp0';
  }

  @override
  String get settingsMt32Model => 'Model';

  @override
  String get settingsMt32ModelAuto => 'Automatic (CM-32L if available)';

  @override
  String get settingsMt32Reverb => 'Reverb';

  @override
  String get engineDescMt32 =>
      'Roland MT-32 / CM-32L emulation for MIDI (.mid/.midi/.kar/.rmi)';

  @override
  String get miniWindowEnter => 'Mini player';

  @override
  String get miniWindowExit => 'Back to the main window';

  @override
  String get miniWindowIdle => 'Nothing playing';

  @override
  String get settingsAlwaysOnTopTitle => 'Always on top';

  @override
  String get settingsAlwaysOnTopSubtitle =>
      'Keep the window above all others — main window and mini player alike';

  @override
  String get windowAlwaysOnTopOn => 'Always on top: on';

  @override
  String get miniWindowCoverFill => 'Zoom cover to fill';

  @override
  String get miniWindowCoverFit => 'Show whole cover';

  @override
  String get libraryFileMissing => 'File missing';

  @override
  String get settingsPlayStartSection => 'Starting playback';

  @override
  String get settingsPlayStartInApp => 'Tapping a track in the app';

  @override
  String get settingsPlayStartInAppHint =>
      'A long press (right-click) always offers the choice.';

  @override
  String get settingsPlayStartExternal => 'File opened from the system';

  @override
  String get settingsPlayStartExternalHint =>
      'Double-click, “Open with”, drop on the app icon.';

  @override
  String get settingsPlayStartAsk => 'Ask';

  @override
  String get settingsLaunchWindow => 'At startup';

  @override
  String get settingsLaunchWindowNormal => 'Normal window';

  @override
  String get settingsLaunchWindowMini => 'Mini player';

  @override
  String get settingsLaunchWindowLast => 'As when last closed';

  @override
  String get miniWindowQuit => 'Quit Rewamp';

  @override
  String get miniWindowCompact => 'Compact mini player';

  @override
  String get settingsMidiSynthOpl3 => 'OPL3 FM (AdLib / Sound Blaster)';

  @override
  String get settingsMidiSynthOpn2 => 'OPN2 FM (Mega Drive / Genesis)';

  @override
  String get settingsEngineAdlmidiSubtitle =>
      'MIDI and DOS game music on an emulated OPL3 chip';

  @override
  String get settingsEngineOpnmidiSubtitle =>
      'MIDI on an emulated OPN2 / OPNA chip (Mega Drive, PC-98)';

  @override
  String get settingsAdlBank => 'Instrument bank';

  @override
  String get settingsAdlEmulator => 'Emulator';

  @override
  String get settingsAdlChips => 'Emulated chips';

  @override
  String get settingsAdlVolumeModel => 'Volume model';

  @override
  String get settingsAdlVolumeGeneric => 'Generic';

  @override
  String get settingsAdlSoftPan => 'Smooth panning';

  @override
  String get engineDescAdlmidi =>
      'MIDI, XMI, DMX MUS, HMI/HMP on an emulated OPL3 chip (AdLib / Sound Blaster)';

  @override
  String get engineDescOpnmidi =>
      'MIDI on an emulated OPN2 (Mega Drive) or OPNA (PC-98) chip';

  @override
  String get fmBanksBuiltIn => 'Built-in';

  @override
  String get fmBanksImported => 'Imported';

  @override
  String get fmBanksFilterHint => 'Filter by name';

  @override
  String get fmBanksNoMatch => 'No bank matches';

  @override
  String get fmBanksImportedEmpty =>
      'No imported bank yet. Drop a .wopl or .wopn file on the window, open it with Rewamp, or import it here.';

  @override
  String fmBankImported(String name, String engine) {
    return 'Bank “$name” imported and selected for $engine';
  }

  @override
  String fmBankImportInvalid(String name) {
    return '“$name” is not a WOPL or WOPN bank';
  }

  @override
  String fmBankDeleteConfirm(String name) {
    return 'Delete the bank “$name”?';
  }

  @override
  String get fmBanksImportTile => 'Import banks…';

  @override
  String fmBanksImportSubtitle(String ext) {
    return '$ext files (from Wohlstand\'s bank editors or collections). The file\'s header decides; imported banks can be removed from the bank list.';
  }

  @override
  String get fmEmuAccuracyVeryHigh => 'Very accurate';

  @override
  String get fmEmuAccuracyGood => 'Accurate';

  @override
  String get fmEmuAccuracyApproximate => 'Approximate';

  @override
  String get fmEmuCpuLight => 'Fast';

  @override
  String get fmEmuCpuMedium => 'Moderate CPU';

  @override
  String get fmEmuCpuHeavy => 'CPU-heavy';

  @override
  String settingsDefaultFor(String format) {
    return 'Default player for $format';
  }

  @override
  String get settingsDefaultForActive => 'This engine plays this format';

  @override
  String settingsDefaultForSet(String section) {
    return 'Tap to play this format with this engine — every choice is also in “$section”';
  }

  @override
  String get settingsDecoderDosMidi => 'DOS game MIDI (XMI, MUS, HMI…)';

  @override
  String get playWithTitle => 'Play with…';

  @override
  String playWithAuto(String engine) {
    return 'Automatic ($engine)';
  }

  @override
  String get playWithPlayingNow => 'Playing now';

  @override
  String get playWithRemember => 'Remember this choice';

  @override
  String get playWithRememberOn => 'Every time this file (or album) plays';

  @override
  String get playWithRememberOff => 'For this playback only';

  @override
  String get playWithScopeFile => 'This file';

  @override
  String get playWithScopeAlbum => 'Whole album';

  @override
  String get playWithApply => 'Play';

  @override
  String playWithCurrent(String engine) {
    return 'Engine: $engine';
  }

  @override
  String get settingsForgetPlayWith => 'Forget « Play with… » choices';

  @override
  String settingsForgetPlayWithSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count remembered choices',
      one: '$count remembered choice',
      zero: 'No remembered choice',
    );
    return '$_temp0';
  }

  @override
  String get settingsForgetPlayWithBody =>
      'Everything remembered for a file or an album (engine, bank, SoundFont, model) is forgotten: they play with the defaults again.';

  @override
  String get playWithBank => 'Instrument bank';

  @override
  String playWithBankDefault(String name) {
    return 'The setting\'s bank ($name)';
  }

  @override
  String get fmBankInUseTitle => 'Bank in use';

  @override
  String fmBankInUseIntro(String name) {
    return '“$name” is chosen for:';
  }

  @override
  String fmBankInUseFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '$count file',
    );
    return '$_temp0';
  }

  @override
  String fmBankInUseAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count albums',
      one: '$count album',
    );
    return '$_temp0';
  }

  @override
  String get fmBankInUseOutro =>
      'They will play with the engine\'s bank setting again. Delete it anyway?';

  @override
  String playWithSoundfontDefault(String name) {
    return 'The setting\'s SoundFont ($name)';
  }

  @override
  String playWithMt32Default(String model) {
    return 'Setting: $model';
  }

  @override
  String get playWithOptionSetting => 'Setting';

  @override
  String get soundfontInUseTitle => 'SoundFont in use';

  @override
  String get soundfontInUseOutro =>
      'They will play with the SoundFont of the settings again. Delete it anyway?';

  @override
  String get playWithTitleAlbum => 'Play album with…';

  @override
  String get playWithSave => 'Save';

  @override
  String get shortcutsTitle => 'Keyboard shortcuts';

  @override
  String get shortcutsSubtitle => 'Playback, visualizer and window keys';

  @override
  String get shortcutsHint =>
      'Single keys are ignored while a text field has the focus. Visualizer keys only work while the visualizer is shown.';

  @override
  String get shortcutsGroupTransport => 'Playback';

  @override
  String get shortcutsGroupVisualizer => 'Visualizer';

  @override
  String get shortcutsGroupWindow => 'Window and navigation';

  @override
  String get shortcutsKeySpace => 'Space';

  @override
  String get shortcutsKeyEscape => 'Esc';

  @override
  String get shortcutPlayPause => 'Play / pause';

  @override
  String get shortcutPrevTrack => 'Previous track';

  @override
  String get shortcutNextTrack => 'Next track';

  @override
  String get shortcutSeekBack10 => 'Back 10 seconds';

  @override
  String get shortcutSeekForward10 => 'Forward 10 seconds';

  @override
  String get shortcutSeekBack60 => 'Back 1 minute';

  @override
  String get shortcutSeekForward60 => 'Forward 1 minute';

  @override
  String get shortcutSeekPercent => 'Jump to 0 %…90 % of the track';

  @override
  String get shortcutRepeat => 'Repeat mode';

  @override
  String get shortcutShuffle => 'Shuffle';

  @override
  String get shortcutFavorite => 'Favourite';

  @override
  String get shortcutSpeedDown => 'Slower';

  @override
  String get shortcutSpeedUp => 'Faster';

  @override
  String get shortcutSpeedReset => 'Normal speed';

  @override
  String get shortcutVizNext => 'Next visualizer';

  @override
  String get shortcutVizPrev => 'Previous visualizer';

  @override
  String get shortcutVizControls => 'Show the visualizer controls';

  @override
  String get shortcutPmNext => 'projectM: next preset';

  @override
  String get shortcutPmPrev => 'projectM: previous preset';

  @override
  String get shortcutPmLock => 'projectM: lock the preset';

  @override
  String get shortcutPmRandom => 'projectM: random order';

  @override
  String get shortcutPmPicker => 'projectM: preset list';

  @override
  String get shortcutMiniWindow => 'Mini player';

  @override
  String get shortcutMiniViz => 'Mini player with visualizer';

  @override
  String get shortcutAlwaysOnTop => 'Always on top';

  @override
  String get shortcutPlayer => 'Open / close the player';

  @override
  String get shortcutEscape => 'Close the topmost panel';

  @override
  String get shortcutQueue => 'Queue panel';

  @override
  String get shortcutSearch => 'Search';

  @override
  String get shortcutTabs => 'Tabs, in sidebar order';

  @override
  String get shortcutOpenFiles => 'Open files…';

  @override
  String get shortcutLinkFolder => 'Link a folder…';

  @override
  String get shortcutInfo => 'Track info';

  @override
  String get shortcutSettings => 'Settings';

  @override
  String get shortcutFullscreen => 'Full screen';

  @override
  String get shortcutHelp => 'This list';

  @override
  String get navHelp => 'Help';

  @override
  String get helpTitle => 'Help';

  @override
  String get helpDocsTitle => 'Online documentation';

  @override
  String get helpDocsSubtitle =>
      'Step-by-step guides with screenshots on rewamp.app (in English)';

  @override
  String get sleepTimerTitle => 'Sleep timer';

  @override
  String get sleepTimerExplain =>
      'Playback pauses after the chosen time, fading out over the last 30 seconds.';

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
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
    return 'Remaining: $time';
  }

  @override
  String get sleepTimerOff => 'Turn off';

  @override
  String get sleepTimerEnded => 'Sleep timer ended — playback paused';

  @override
  String get sleepTimerNothingToPlay => 'No recent listens to start from';

  @override
  String get releaseNotesV15Famitracker =>
      'FamiTracker modules (.ftm, .0cc, .dnm) now play with Dn-FamiTracker\'s own engine — the sound the composer heard — with their tracks, voices, patterns and a native speed control. Furnace is still available through “Play with…”.';

  @override
  String get releaseNotesV15Radio =>
      'Playlists: Radio and Surprise buttons on every playlist, and on the playlists screen to play from all of them at once.';

  @override
  String get releaseNotesV15Fades =>
      'Settings → Engines: choose how long NSF music played by Game Music Emu fades out, and HES/SGC music played by NEZplug now fades out instead of stopping dead.';

  @override
  String get releaseNotesV15Notes =>
      'Visualizers: a note struck again at the same pitch now shows as a new note in the notation, piano and pattern views (NES and its expansion chips).';

  @override
  String get releaseNotesV15Playlists =>
      'M3U playlists: open one straight from the file browser; the album, artist and composer named in its header are shown, and a playlist of a single GBS track plays the right one.';

  @override
  String get releaseNotesV15Intro =>
      'Settings → General: a new option skips the launch intro.';

  @override
  String get releaseNotesV15Fixes =>
      'Fixed: favorites that undid themselves after a sync, the Square 2 scope of GBA music (GSF) also showing the Wave channel, the SID filter coming back after a rewind, accented letters in AdLib titles and authors, and the artist missing from the player for chip music files that name one.';

  @override
  String get releaseNotesV15EngineFixes =>
      'Also fixed: GBA oscilloscopes now in step with the sound, NES samples (DPCM) no longer cut off in the oscilloscope of VGM files, and Furnace songs no longer play too slowly or with wrong pitch slides when the Furnace tracker is installed on the same computer.';

  @override
  String get releaseNotesV15Platforms =>
      'Android: notes and oscilloscopes in step with the sound and smooth again with Dolby Atmos; in linked folders, NSF and GBS files list all their tracks, .vgz files open, and songs from archives stay in playlists after the cache is cleared. Android and Linux: PSF sets whose library is named in a different case now play.';

  @override
  String get settingsRenderBackend => 'Rendering engine';

  @override
  String get settingsRenderBackendAuto => 'Automatic';

  @override
  String get settingsRenderBackendAutoHint =>
      'Impeller on Apple Silicon Macs, Skia on Intel Macs';

  @override
  String get settingsRenderBackendImpellerHint =>
      'Modern renderer, full glass effect. Can garble text on some Intel Macs.';

  @override
  String get settingsRenderBackendSkiaHint =>
      'Classic renderer, safer on Intel Macs. Simplified glass effect.';

  @override
  String settingsRenderBackendActive(String name) {
    return 'Active: $name';
  }

  @override
  String get settingsRenderBackendRestart => 'Takes effect at next launch';

  @override
  String get carPlayNext => 'Next track';

  @override
  String get carPlayPrevious => 'Previous track';

  @override
  String get settingsCarPlayCreditTitle => 'CarPlay & Siri';

  @override
  String get settingsCarPlayCreditSubtitle =>
      'Original contribution: Heine Kastbjerg (bstrr)';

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
      other: '$count people on Rewamp right now',
      one: '$count person on Rewamp right now',
    );
    return '$_temp0';
  }

  @override
  String liveSubListening(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listening',
      one: '$count listening',
    );
    return '$_temp0';
  }

  @override
  String get liveBucketNow => 'Playing now';

  @override
  String get liveBucketHour => 'This hour';

  @override
  String get liveBucketToday => 'Earlier today';

  @override
  String liveNListening(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listening',
      one: '$count listening',
    );
    return '$_temp0';
  }

  @override
  String liveNPlays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plays',
      one: '$count play',
    );
    return '$_temp0';
  }

  @override
  String get liveEmpty => 'Nothing to show yet.';

  @override
  String get livePrivacy => 'Anonymous: tracks only, never who is listening.';

  @override
  String get liveUnavailable => 'Not available yet.';

  @override
  String get settingsShareListeningTitle => 'Show my plays in Live';

  @override
  String get settingsShareListeningSubtitle =>
      'Your plays still count for your stats and the charts; they are just never listed in Live.';

  @override
  String get settingsLiveShowSelfTitle => 'Also see my own plays in Live';

  @override
  String get settingsLiveShowSelfSubtitle =>
      'Live normally leaves out what you are playing yourself. This only changes what you see, not what others see.';

  @override
  String get shortcutVizInfo => 'Show the track and preset names';

  @override
  String get handoffTitle => 'Pick up where you left off';

  @override
  String get handoffResume => 'Resume here';

  @override
  String get handoffDismiss => 'Dismiss';

  @override
  String get handoffGone => 'These tracks are no longer available.';

  @override
  String get statsRhythm => 'Listening rhythm';

  @override
  String get statsFavHour => 'Favourite hour';

  @override
  String get statsFavDay => 'Favourite day';

  @override
  String get statsRecordDay => 'Record day';

  @override
  String get statsStreakCurrent => 'Current streak';

  @override
  String get statsStreakLongest => 'Longest streak';

  @override
  String statsDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get statsDiscovery => 'Discoveries';

  @override
  String get statsNewTracks => 'New tracks';

  @override
  String get statsNewArtists => 'New artists';

  @override
  String get statsNewAlbums => 'New albums';

  @override
  String get statsDiscoveryShare => 'Plays on new tracks';

  @override
  String get statsByPlatform => 'By platform';

  @override
  String get statsVsPrevious => 'vs the previous period';

  @override
  String get statsHabits => 'How you listen';

  @override
  String get statsAvgPlay => 'Average play';

  @override
  String get statsCompleted => 'Played to the end';

  @override
  String get statsOnRepeat => 'On repeat';

  @override
  String get statsTop10Share => 'Share of your top 10 artists';

  @override
  String get statsByEra => 'By era';

  @override
  String get statsByDevice => 'By device';

  @override
  String get statsPodiumPlays => 'Plays of award-winning tracks';

  @override
  String get liveOnlyYou => 'that\'s you';

  @override
  String get liveIncludingYou => 'including you';

  @override
  String get vizLayoutSolo => 'Show only this visualizer';

  @override
  String get vizLayoutShowAll => 'Show all visualizers';

  @override
  String get settingsVizLayoutReset => 'Reset visualizer layout';

  @override
  String get settingsVizLayoutHint =>
      'Combine several visualizers: drag a visualizer button onto the view. Press and hold a visualizer to move it, drag it out of the view to remove it.';

  @override
  String get quizTitle => 'Blind test';

  @override
  String get quizPlay => 'Play';

  @override
  String get quizStart => 'Start';

  @override
  String get quizNext => 'Next';

  @override
  String get quizSeeResult => 'See the result';

  @override
  String quizRules(int count, int seconds) {
    return '$count clips. You have $seconds s per clip: the faster you answer, the more points. Keys 1 to 4 answer, Enter moves on.';
  }

  @override
  String quizIntroShort(int count, int seconds) {
    return '$count clips of $seconds s, four answers each. The faster you answer, the more you score.';
  }

  @override
  String get quizSeriesGames => 'Retro gaming';

  @override
  String get quizSeriesScene => 'Demoscene & trackers';

  @override
  String get quizSeriesMicro8 => '8-bit computers';

  @override
  String get quizSeriesMicro16 => '16-bit computers';

  @override
  String get quizSeriesHintGames => 'Consoles and arcade: name the game';

  @override
  String get quizSeriesHintScene =>
      'Prize-winning tunes from demo parties: name the tune, its composer or the demo';

  @override
  String get quizSeriesHintMicro8 =>
      'C64, Atari XL, ZX Spectrum: name the tune or its composer';

  @override
  String get quizSeriesHintMicro16 =>
      'Atari ST and Amiga: name the game, the tune or its composer';

  @override
  String get quizNoStats => 'Play a daily series to start your stats.';

  @override
  String quizStGood(int correct, int total) {
    return 'correct answers ($correct / $total)';
  }

  @override
  String get quizStPoints => 'points';

  @override
  String get quizStDone => 'daily series played';

  @override
  String quizStStreak(int best) {
    return 'day streak (best: $best)';
  }

  @override
  String get quizStPerfect => 'perfect games';

  @override
  String quizNGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '$count game',
    );
    return '$_temp0';
  }

  @override
  String get quizPreparing => 'Preparing the clips…';

  @override
  String get quizReady =>
      'The clips are ready. The timer starts with the first one.';

  @override
  String quizPrepStep(int done, int total, String mb) {
    return '$done / $total · $mb MB';
  }

  @override
  String get quizJudgeFail => 'The server did not answer.';

  @override
  String get quizRetry => 'Retry';

  @override
  String get quizRankedNote => 'This game counts on the leaderboard.';

  @override
  String get quizUnranked =>
      'Not ranked: this series was not judged by the server.';

  @override
  String get quizToday => 'Today';

  @override
  String get quizBackToday => 'Today';

  @override
  String quizNum(int number) {
    return '#$number';
  }

  @override
  String get quizPrevDay => 'Previous day';

  @override
  String get quizNextDay => 'Next day';

  @override
  String quizDayDone(int done, int total) {
    return '$done / $total played';
  }

  @override
  String quizRankOf(int rank, int players) {
    return 'rank $rank of $players';
  }

  @override
  String quizCrowd(int players, int pct) {
    String _temp0 = intl.Intl.pluralLogic(
      players,
      locale: localeName,
      other: '$players players · avg $pct %',
      one: '$players player · avg $pct %',
    );
    return '$_temp0';
  }

  @override
  String get quizBoard => 'Leaderboard';

  @override
  String get quizTabToday => 'Today';

  @override
  String get quizTabDay => 'That day';

  @override
  String get quizTabWeek => '7 days';

  @override
  String get quizTabAll => 'All time';

  @override
  String get quizBoardSoon => 'The leaderboard is coming soon.';

  @override
  String get quizBoardEmpty => 'Nobody has played yet. Be the first!';

  @override
  String quizBoardFoot(int players, int pct) {
    String _temp0 = intl.Intl.pluralLogic(
      players,
      locale: localeName,
      other: '$players players · average $pct %',
      one: '$players player · average $pct %',
    );
    return '$_temp0';
  }

  @override
  String quizBetterThan(int pct) {
    return 'you beat $pct % of players';
  }

  @override
  String get quizAnonPlayer => 'Anonymous player';

  @override
  String get quizYou => '(you)';

  @override
  String quizShadowRank(int rank) {
    return 'You would be #$rank. Sign in to enter the leaderboard.';
  }

  @override
  String get quizSignInBoard => 'Sign in to appear on the leaderboard.';

  @override
  String get quizMyStats => 'My results';

  @override
  String get quizTraining => 'Practice';

  @override
  String get quizTrainingHint =>
      'A random draw in the theme you pick. Nothing is recorded.';

  @override
  String quizDaily(int number) {
    return 'Daily series #$number';
  }

  @override
  String get quizFree => 'Free play';

  @override
  String get quizAllSeries => 'All series';

  @override
  String get quizAskAlbum => 'Which game or album is this from?';

  @override
  String get quizAskArtist => 'Who composed this?';

  @override
  String get quizAskTitle => 'What is this tune?';

  @override
  String get quizAskProduction => 'Which demo is this the soundtrack of?';

  @override
  String quizRight(int points) {
    return 'Correct! +$points';
  }

  @override
  String get quizWrong => 'Wrong';

  @override
  String get quizTimeUp => 'Time is up';

  @override
  String get quizPts => 'pts';

  @override
  String quizScore(int correct, int total) {
    return '$correct / $total correct';
  }

  @override
  String get quizAlreadyDone =>
      'Already played: this score is the one that counts.';

  @override
  String get quizPractice => 'Play again (practice)';

  @override
  String get quizPracticeNote =>
      'Practice run: the score of your first attempt is kept.';

  @override
  String get quizShare => 'Share';

  @override
  String get quizCopied => 'Result copied';

  @override
  String get quizSkipped => 'Clip unavailable, skipped';

  @override
  String get quizTooFew =>
      'Not enough playable clips for this series right now.';

  @override
  String get quizSignInHint =>
      'Sign in to keep your scores on your account, across devices.';

  @override
  String quizNudge(int count) {
    return 'Today\'s blind test: $count series left to play';
  }

  @override
  String get quizSetHome => 'Daily reminder on Home';

  @override
  String get quizSetHomeHelp =>
      'A small link on the Home page while a daily series is left to play. The Blind test entry stays in the navigation bar.';

  @override
  String get quizPrevMonth => 'Previous month';

  @override
  String get quizNextMonth => 'Next month';

  @override
  String get quizCalAllDone => 'Everything played this month';

  @override
  String quizCalTodo(int count) {
    return '$count series left to play this month';
  }

  @override
  String get quizLegendTodo => 'to play';

  @override
  String get quizLegendDone => 'played (score)';

  @override
  String get quizCustom => 'Custom quiz';

  @override
  String get quizCustomHint =>
      'Pick the series, platform, years and question types, then share the link: same quiz for everyone.';

  @override
  String get quizCreate => 'Create the quiz';

  @override
  String get quizAnother => 'Another draw';

  @override
  String get quizEditCriteria => 'Change the criteria';

  @override
  String get quizWholeCatalogue => 'Whole catalogue';

  @override
  String get quizPodiumOnly => 'Prize-winning tunes only';

  @override
  String get quizAnyPlatform => 'None ticked = any platform.';

  @override
  String get quizFSeries => 'Series';

  @override
  String get quizFSeriesHint => 'None ticked = the whole catalogue.';

  @override
  String get quizFPlatform => 'Platforms';

  @override
  String get quizFYears => 'Years';

  @override
  String get quizFPodium => 'Competitions';

  @override
  String get quizFKinds => 'Questions';

  @override
  String get quizFLength => 'Length';

  @override
  String get quizKindNameAlbum => 'Game or album';

  @override
  String get quizKindNameArtist => 'Composer';

  @override
  String get quizKindNameTitle => 'Tune';

  @override
  String get quizKindNameProduction => 'Demo';

  @override
  String quizNClips(int count) {
    return '$count clips';
  }

  @override
  String get quizFCollections => 'Or pick collections one by one';

  @override
  String get quizPickArtists => 'Artists';

  @override
  String get quizPickAlbums => 'Games / albums';

  @override
  String get quizPickGroups => 'Groups';

  @override
  String get quizPickParties => 'Parties';

  @override
  String get quizPickChips => 'Sound chips';

  @override
  String get quizPickPublishers => 'Publishers';

  @override
  String get quizPickGenres => 'Game genres';

  @override
  String get quizPickSearch => 'Search… (Enter adds all)';

  @override
  String quizPickAdded(int count) {
    return 'Added: $count';
  }

  @override
  String quizPickCapped(int max) {
    return 'limit of $max per list reached';
  }

  @override
  String get quizPickNone => 'Nothing found';

  @override
  String get quizPickHint =>
      'Within a list: any of them. Between lists: all must match. Chosen albums are added as they are.';

  @override
  String get quizCounting => 'Counting…';

  @override
  String quizPoolSize(int count) {
    return '$count tunes match: plenty of depth. The quiz draws from the most played.';
  }

  @override
  String quizPoolThin(int count) {
    return 'Only $count tunes match: little depth, the same clips will come back often.';
  }

  @override
  String quizTooNarrow(int count) {
    return '$count tunes match: not enough for a quiz.';
  }

  @override
  String get quizTooMany =>
      'Too many combinations: shorten the lists (12 combinations at most).';

  @override
  String get quizSave => 'Save';

  @override
  String get quizQuizName => 'Quiz name';

  @override
  String quizSavedAs(String name) {
    return 'Saved as “$name”';
  }

  @override
  String get quizSavedToast => 'Quiz saved';

  @override
  String get quizShareLink => 'Share the link';

  @override
  String get quizLinkCopied => 'Link copied';

  @override
  String get quizMyQuizzes => 'My quizzes';

  @override
  String get quizRemove => 'Remove';

  @override
  String get quizFSize => 'Download size';

  @override
  String get quizFSizeHint =>
      'Largest download allowed per clip (file or game archive). Heavier tracks are left out.';

  @override
  String quizSizeMax(int size) {
    return '$size MB max per clip';
  }

  @override
  String get quizSizeNoLimit => 'No limit';

  @override
  String quizSizeConfirm(int count, String mb) {
    return 'This quiz downloads $mb MB for $count clips. Everything is loaded before the first question.';
  }

  @override
  String quizSizeUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Size unknown for $count clips: it will be weighed while loading.',
      one: 'Size unknown for one clip: it will be weighed while loading.',
    );
    return '$_temp0';
  }

  @override
  String get quizMbUnit => 'MB';

  @override
  String get quizMakeTitle => 'Create a blind test';

  @override
  String get searchCategoryMusicGenre => 'Music genres';

  @override
  String get searchCategoryGameGenre => 'Game genres';

  @override
  String get songViewOnSite => 'View on the source site';

  @override
  String songAfterComposers(String names) {
    return 'After $names';
  }

  @override
  String get songListenOriginal => 'Play the original';

  @override
  String get songOriginalProduction => 'Original production';

  @override
  String get songOriginalSoundtrack => 'Original soundtrack';

  @override
  String get albumInfo => 'Album info';

  @override
  String get albumCreditArrangers => 'Arrangers';

  @override
  String get albumCreditComposers => 'Composers';

  @override
  String get albumCreditDirectors => 'Directors';

  @override
  String get albumCreditAssistantDirectors => 'Assistant directors';

  @override
  String get albumCreditPerformers => 'Performers';

  @override
  String get albumCreditArtwork => 'Artwork';

  @override
  String get albumCreditLyrics => 'Lyrics';

  @override
  String get albumCreditAudioEngineers => 'Audio engineers';

  @override
  String songGuessedArtists(String names) {
    return 'Probable attribution: $names';
  }

  @override
  String get songGuessedArtistsNote =>
      'Deduced by The Mod Archive from the file name or the module\'s texts.';

  @override
  String modarchiveChartRank(int rank) {
    return 'No. $rank on The Mod Archive';
  }

  @override
  String modarchiveDownloads(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString downloads',
      one: '$countString download',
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
      other: '$countString favourites',
      one: '$countString favourite',
    );
    return '$_temp0';
  }

  @override
  String modarchiveMemberRating(String rating) {
    return 'Members: $rating/10';
  }

  @override
  String modarchiveReviewerRating(String rating) {
    return 'Critics: $rating/10';
  }

  @override
  String modarchiveReviewCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString reviews',
      one: '$countString review',
    );
    return '$_temp0';
  }

  @override
  String get modarchiveFeatured => 'Featured by the site\'s team';

  @override
  String modarchiveLicense(String license) {
    return 'Licence: $license';
  }

  @override
  String get quizCmpOpen => 'Compare with your stats';

  @override
  String get quizCmpTitle => 'Compare';

  @override
  String get quizCmpYou => 'You';

  @override
  String get quizCmpVs => 'vs';

  @override
  String get quizCmpNone => 'Not played';

  @override
  String get quizCmpHidden => 'This player does not share their statistics.';

  @override
  String get quizCmpEmpty => 'Nothing to compare over this period.';

  @override
  String get quizCmpOnlyThem =>
      'Play a daily series to see your own numbers here.';

  @override
  String get quizCmpNeedPublic =>
      'Make your own statistics visible to compare with other players.';

  @override
  String get quizCmpPublicLabel => 'My blind test statistics are visible';

  @override
  String get quizCmpPublicHelp =>
      'Other players can compare them with theirs, and you can compare with them. Unticked, your games still count on the leaderboard.';

  @override
  String get quizCmpPoints => 'Points';

  @override
  String get quizCmpAccuracy => 'Correct answers';

  @override
  String get quizCmpGames => 'Games played';

  @override
  String get quizCmpSpeed => 'Average answer time';

  @override
  String get quizCmpBest => 'Best game';

  @override
  String get quizCmpDuel => 'Head to head';

  @override
  String get quizCmpDuelWins => 'Games won';

  @override
  String get quizCmpMetric => 'Measure';

  @override
  String get quizCmpSeconds => 's';

  @override
  String get quizCmpMetricCumul => 'Cumulative points';

  @override
  String get quizCmpMetricPoints => 'Points per day';

  @override
  String get quizCmpMetricAccuracy => 'Correct answers (%)';

  @override
  String get quizCmpTabOverview => 'Overview';

  @override
  String get quizCmpTabSeries => 'By series';

  @override
  String get quizCmpTabKinds => 'By question type';

  @override
  String get quizCmpTabPlatforms => 'By platform';

  @override
  String get quizCmpTabDays => 'By day';

  @override
  String quizCmpDuelFoot(int games, int ties) {
    return 'Games both played: $games · ties: $ties';
  }

  @override
  String get quizCmpSaveFailed => 'Could not save the setting. Try again.';

  @override
  String get quizCmpToSetting => 'Open the setting';

  @override
  String get iosDocumentsHint => 'Put your music in the My Music folder';

  @override
  String get artistNoCovers => 'Without covers';

  @override
  String get artistCovers => 'Covers';

  @override
  String get artistCoversOnly => 'Covers only';
}
