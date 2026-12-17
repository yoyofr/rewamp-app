// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Cerca';

  @override
  String get navLocal => 'Locale';

  @override
  String get settingsTabsOrderTitle => 'Ordine delle schede';

  @override
  String get settingsTabsOrderSubtitle =>
      'Trascina per ordinare. Le prime quattro stanno nella barra in basso, le altre sotto «Altro».';

  @override
  String get settingsTabsInBar => 'Nella barra';

  @override
  String get settingsTabsInMore => 'Sotto «Altro»';

  @override
  String get settingsLaunchTab => 'Scheda all’avvio';

  @override
  String get settingsLaunchTabSubtitle => 'Con quale scheda si apre l’app';

  @override
  String get navLibrary => 'Libreria';

  @override
  String get noFileSelected => 'Nessun file selezionato';

  @override
  String get openFile => 'Apri file';

  @override
  String get pickerLabelAudio => 'Audio';

  @override
  String get formatNotSupported => 'Formato non supportato';

  @override
  String playbackFormatUnsupported(String file, String ext) {
    return 'Formato non supportato: $file (.$ext)';
  }

  @override
  String playbackFileMissing(String file) {
    return 'Non presente su questo dispositivo: $file';
  }

  @override
  String playbackFileGone(String file) {
    return 'File non più sul server: $file';
  }

  @override
  String playbackTrackNotInArchive(String file) {
    return '$file non è nell\'archivio dell\'album: il rip la elenca ma non la include.';
  }

  @override
  String playbackSourceTimeout(String host) {
    return '$host non ha risposto. Controlla la connessione e riprova.';
  }

  @override
  String get failedToLoadFile => 'Impossibile caricare il file';

  @override
  String get libraryEmptyHint =>
      'I tuoi artisti, album e playlist\nappariranno qui.';

  @override
  String get libraryPlaylists => 'Playlist';

  @override
  String get libraryArtists => 'Artisti';

  @override
  String get libraryAlbums => 'Album';

  @override
  String get libraryTracks => 'Brani';

  @override
  String get libraryFavorites => 'Preferiti';

  @override
  String get libraryFavoritesSubtitle =>
      'Playlist automatica dei tuoi brani preferiti';

  @override
  String get libraryRecentlyAdded => 'Aggiunti di recente';

  @override
  String get libraryEmpty => 'Ancora niente qui';

  @override
  String get libraryRemoved => 'Rimosso dalla libreria';

  @override
  String get searchHint => 'Cerca…';

  @override
  String get searchTypePlaceholder => 'Digita un titolo, artista o album…';

  @override
  String get searchNoResults => 'Nessun risultato';

  @override
  String get searchDownloading => 'Download in corso…';

  @override
  String searchError(String message) {
    return 'Errore: $message';
  }

  @override
  String get tabAll => 'Brani';

  @override
  String get tabArtists => 'Artisti';

  @override
  String get tabAlbums => 'Album';

  @override
  String get tabProductions => 'Produzioni';

  @override
  String get filterWithVideo => 'Con video';

  @override
  String get videoUnavailable => 'Questo video non è disponibile';

  @override
  String get noItems => 'Nessun elemento';

  @override
  String get sortRelevance => 'Pertinenza';

  @override
  String get sortAZ => 'A–Z';

  @override
  String get recentlyPlayed => 'Ascoltati di recente';

  @override
  String get noRecentTracks => 'Nessun brano ascoltato di recente';

  @override
  String get playerSourceLocal => 'locale';

  @override
  String get homePlayFiles => 'Riproduci file';

  @override
  String get homePlayFolder => 'Riproduci una cartella';

  @override
  String get homeSectionsOrderTitle => 'Ordine delle sezioni';

  @override
  String get homeSectionsOrderSubtitle =>
      'Trascina per disporre la schermata Home come preferisci.';

  @override
  String get homeSectionsOrderReset => 'Ordine predefinito';

  @override
  String get homeSectionsOrderSettings => 'Ordine delle sezioni della Home';

  @override
  String countTotal(int loaded, String total) {
    return '$loaded / $total risultati';
  }

  @override
  String countLoadingMore(int loaded) {
    return '$loaded caricati…';
  }

  @override
  String countComplete(int loaded) {
    return '$loaded risultati';
  }

  @override
  String countScrollMore(int loaded) {
    return '$loaded caricati — scorri per caricarne altri';
  }

  @override
  String countNLoaded(int n) {
    return '$n caricati';
  }

  @override
  String countFilesLoaded(int n) {
    return '$n file';
  }

  @override
  String get browseFilterByTitle => 'Filtra per titolo…';

  @override
  String get browseNoSongs => 'Nessun brano disponibile';

  @override
  String get browseByFormat => 'Per formato';

  @override
  String get browseByFormatSubtitle => 'MOD, XM, S3M, IT…';

  @override
  String get browseFilterByFormat => 'Filtra per formato…';

  @override
  String get browseByPlatform => 'Per piattaforma';

  @override
  String get browseByPlatformSubtitle => 'NES, SNES, Mega Drive, PlayStation…';

  @override
  String get browsePlatformNameHint => 'Nome della piattaforma…';

  @override
  String get browseByChip => 'Per chip sonoro';

  @override
  String get browseByChipSubtitle => 'YM2612, SPC700, APU…';

  @override
  String get browseChipHint => 'es. YM2612, SPC700…';

  @override
  String get browseOk => 'OK';

  @override
  String get browseByArtist => 'Per artista';

  @override
  String get browseByArtistSubtitle => 'Sfoglia i compositori';

  @override
  String get browseFilterByName => 'Filtra per nome…';

  @override
  String get browseNoArtistFound => 'Nessun artista trovato';

  @override
  String get browseNoArtistsAvailable => 'Nessun artista disponibile';

  @override
  String get browseNoArtist => 'Nessun artista';

  @override
  String get browseNoAlbum => 'Nessun album';

  @override
  String get browseTopPacks => 'Top pack';

  @override
  String get browseTopPacksSubtitle => 'I pack con il punteggio più alto';

  @override
  String browseTopPacksLabel(String collection) {
    return 'Top pack — $collection';
  }

  @override
  String get browseLatestPacks => 'Ultimi pack';

  @override
  String get browseLatestPacksSubtitle => 'Le aggiunte più recenti';

  @override
  String browseLatestPacksLabel(String collection) {
    return 'Ultimi pack — $collection';
  }

  @override
  String get browseAllSongs => 'Tutti i brani';

  @override
  String get browseAllSongsSubtitleAlpha => 'Sfoglia in ordine alfabetico';

  @override
  String get browseAlphabetical => 'In ordine alfabetico';

  @override
  String browseAllLabel(String collection) {
    return 'Tutti — $collection';
  }

  @override
  String get browseCollections => 'Collezioni';

  @override
  String browseFilesCount(String count) {
    return '$count file';
  }

  @override
  String get browseIndexing => 'Indicizzazione in corso';

  @override
  String browseFilterFacet(String name) {
    return 'Filtra $name…';
  }

  @override
  String get browseAllYears => 'Tutti gli anni';

  @override
  String get browseAllYearsSubtitle => 'Tutti i brani della demoparty';

  @override
  String get browseNoCompo => 'Nessuna compo indicizzata per questa demoparty.';

  @override
  String get browseOthers => 'Altri';

  @override
  String browseCompoEntries(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n partecipazioni — classifica',
      one: '$n partecipazione — classifica',
    );
    return '$_temp0';
  }

  @override
  String get browsePlayPlaylist => 'Riproduci la playlist';

  @override
  String get browsePlayAllRanked => 'Riproduci tutto (in ordine di classifica)';

  @override
  String browsePlaylistTracksRanked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n brani — ordine di classifica',
      one: '$n brano — ordine di classifica',
    );
    return '$_temp0';
  }

  @override
  String get browseByAlbums => 'Sfoglia per album';

  @override
  String get browsePlayAll => 'Riproduci tutto';

  @override
  String get browseShuffle => 'Riproduzione casuale';

  @override
  String get browseSearchInFolder => 'Cerca in questa cartella…';

  @override
  String get browseFilterThisList => 'Filtra questo elenco…';

  @override
  String get browseSearchSubfolders => 'Cerca nelle sottocartelle';

  @override
  String get browseEmptyFolder => 'Cartella vuota';

  @override
  String browsePlaybackError(String message) {
    return 'Riproduzione non riuscita: $message';
  }

  @override
  String browseTracksCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n brani',
      one: '$n brano',
    );
    return '$_temp0';
  }

  @override
  String get browseViewMode => 'Visualizzazione';

  @override
  String get browseViewList => 'Elenco';

  @override
  String get browseViewGrid => 'Griglia';

  @override
  String get browseViewGridCompact => 'Griglia compatta';

  @override
  String get browseSearchAlbum => 'Cerca un album…';

  @override
  String get browseSearchArtist => 'Cerca un artista…';

  @override
  String get browsePlayAlbum => 'Riproduci l\'album';

  @override
  String get searchDownloadingAlbum => 'Download dell\'album in corso…';

  @override
  String get searchCategoryChip => 'Chip';

  @override
  String get searchCategoryGroup => 'Gruppi';

  @override
  String get artistRealName => 'Nome reale';

  @override
  String get artistAliases => 'Alias';

  @override
  String get artistBorn => 'Nascita';

  @override
  String get artistInterview => 'Intervista';

  @override
  String get audioOutput => 'Uscita audio';

  @override
  String get audioOutputSystemDefault => 'Predefinita di sistema';

  @override
  String get vizRangeAuto => 'Auto';

  @override
  String get contextNotes => 'Note';

  @override
  String get notePlacedBadge => 'Classificata in competizione';

  @override
  String groupMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membri',
      one: '$count membro',
    );
    return '$_temp0';
  }

  @override
  String get groupViewSongs => 'Vedi brani';

  @override
  String artistModules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moduli',
      one: '$count modulo',
    );
    return '$_temp0';
  }

  @override
  String get searchCategoryParty => 'Demoparty';

  @override
  String get searchCategoryYear => 'Anno';

  @override
  String get searchCategoryOrigin => 'Origine';

  @override
  String get searchCategoryProduction => 'Produzione';

  @override
  String get searchCategoryProductionType => 'Tipi di prod';

  @override
  String get searchCategoryPublisher => 'Editori';

  @override
  String get searchCategoryDeveloper => 'Sviluppatori';

  @override
  String get searchCategoryArcadeBoard => 'Schede arcade';

  @override
  String get searchCategorySaga => 'Saga';

  @override
  String get searchCategoryGenre => 'Genere';

  @override
  String get searchViaArtist => 'tramite artista';

  @override
  String get searchViaAlbum => 'tramite un album';

  @override
  String get searchViaSong => 'tramite un brano';

  @override
  String get searchSortPopular => 'Popolari';

  @override
  String get searchSortYear => 'Anno';

  @override
  String get searchSortRandom => 'Casuale';

  @override
  String get searchSortRating => 'Valutazione';

  @override
  String statsTopPercent(int percent) {
    return 'Top $percent %';
  }

  @override
  String ratingVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voti',
      one: '$count voto',
    );
    return '$_temp0';
  }

  @override
  String get searchSortAsc => 'Crescente';

  @override
  String get searchSortDesc => 'Decrescente';

  @override
  String get searchFilters => 'Filtri';

  @override
  String get searchExactSearch => 'Ricerca esatta';

  @override
  String get searchExactSearchSubtitle =>
      'Disattiva la ricerca approssimativa (fuzzy)';

  @override
  String get searchTags => 'Tag';

  @override
  String searchTagSearchHint(String category) {
    return 'Cerca un tag in « $category »…';
  }

  @override
  String get searchTagTypeToSearch => 'Digita per cercare dei tag.';

  @override
  String get searchTagsAndLogic => 'Più tag = E logico.';

  @override
  String get searchFilterYear => 'Anno';

  @override
  String get searchFilterAll => 'tutti';

  @override
  String searchYearRange(int min, int max) {
    return '$min – $max';
  }

  @override
  String get searchYearFilterNote =>
      'Filtrare per anno esclude i brani senza data.';

  @override
  String get searchMinRating => 'Voto ≥';

  @override
  String get searchPodium => 'Podio';

  @override
  String get searchPodiumAny => 'Qualsiasi podio';

  @override
  String get searchPodiumUnavailable =>
      'Il filtro podio non è ancora disponibile sul server';

  @override
  String searchRatingValue(String value) {
    return '★ $value';
  }

  @override
  String get searchCancel => 'Annulla';

  @override
  String get searchReset => 'Reimposta';

  @override
  String get searchApply => 'Applica';

  @override
  String get searchClearRecent => 'Cancella le ricerche recenti';

  @override
  String get searchBrowse => 'Sfoglia';

  @override
  String get searchBrowseHint =>
      'Scegli una faccetta (gruppo, chip, anno…) per esplorare il catalogo, oppure avvia Radio/Sorpresa qui sopra.';

  @override
  String get searchDidYouMean =>
      'Pochi risultati — provare una ricerca approssimativa?';

  @override
  String get searchYes => 'Sì';

  @override
  String get featuredCommunityTitle => 'Novità dalla community';

  @override
  String get searchPlaylistSourceAll => 'Tutte';

  @override
  String get searchPlaylistSourceUser => 'Community';

  @override
  String get searchPlaylistSourceServer => 'Rewamp';

  @override
  String get searchFormat => 'Formato';

  @override
  String get searchPlatform => 'Piattaforma';

  @override
  String get filterCollection => 'Collezione';

  @override
  String get videoWatchDemo => 'Guarda la demo';

  @override
  String get albumVideo => 'Video';

  @override
  String searchFacetSelected(String label, String value) {
    return '$label: $value';
  }

  @override
  String searchCollectionLabel(String name) {
    return 'Collezione: $name';
  }

  @override
  String get searchCollectionAll => 'Tutte';

  @override
  String get searchRadio => 'Radio';

  @override
  String get searchRadioTooltip => 'Coda casuale sui filtri attuali';

  @override
  String get searchSurprise => 'Sorpresa';

  @override
  String get searchSurpriseTooltip => 'Un brano a caso';

  @override
  String searchTabWithCount(String label, String count) {
    return '$label ($count)';
  }

  @override
  String get searchNoSongs => 'Nessun brano';

  @override
  String searchSongsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n brani',
      one: '$n brano',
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
    return 'alias $name';
  }

  @override
  String get searchChooseCollection => 'Scegli una collezione';

  @override
  String get searchFilterCollections => 'Filtra le collezioni…';

  @override
  String get searchFilterPlaceholder => 'Filtra…';

  @override
  String searchAllOf(String label) {
    return 'Tutti ($label)';
  }

  @override
  String get searchNoMatch => 'Nessuna corrispondenza';

  @override
  String get searchNoPlaylist => 'Nessuna playlist';

  @override
  String get engineDescOpenmpt => 'Moduli tracker (MOD/XM/S3M/IT/…)';

  @override
  String get engineDescXmp =>
      'Moduli che libopenmpt non legge (.musx, .liq, .fnk…)';

  @override
  String get engineDescVgm => 'VGM/S98/GYM/DRO — chip sonori, scope per canale';

  @override
  String get engineDescGme =>
      'NES/GB/SNES/PC-Engine/AY/HES/KSS/SAP + archivi RSN';

  @override
  String get engineDescNsfplay => 'NES NSF/NSFe — voci per canale';

  @override
  String get engineDescGbsplay => 'Game Boy GBS/GBR';

  @override
  String get engineDescCpc =>
      'Amstrad CPC — dischi .dsk eseguiti su un CPC 6128 emulato';

  @override
  String get engineDescZxSpectrum =>
      'ZX Spectrum — cassette .tap eseguite su uno Spectrum 48K/128K emulato';

  @override
  String get engineDescSidplayfp => 'Commodore 64 SID (motore reSIDfp)';

  @override
  String get engineDescNez => 'PC-Engine HES + Sega SGC (SN76489/YM2413)';

  @override
  String get engineDescKss => 'Chiptune MSX (KSS/MGS/BGM/MPK/MBM/OPX)';

  @override
  String get engineDescFurnace => 'Chiptune multi-chip .fur / DefleMask .dmf';

  @override
  String get engineDescDnft =>
      'FamiTracker .ftm / .0cc / .dnm — il motore del tracker stesso';

  @override
  String get engineDescZxtune =>
      'ZX Spectrum / AY (.ay/.vtx/.pt3/.stc/…) + .chp';

  @override
  String get engineDescUade =>
      'Formati Amiga custom-chip tramite emulazione 68k (~320 est.)';

  @override
  String get engineDescHively => 'AHX / Hively Tracker (.ahx/.hvl/.thx)';

  @override
  String get engineDescAsap => 'Atari 8-bit POKEY (.sap/.rmt/.cmc/.tmc/…)';

  @override
  String get engineDescAdplug => 'AdLib OPL2/OPL3 (.d00/.hsc/.cmf/.a2m/.rol/…)';

  @override
  String get engineDescMidi =>
      'MIDI standard + SoundFont (.mid/.midi/.kar/.rmi)';

  @override
  String get engineDescHighlyExp => 'PlayStation PSF/PSF2';

  @override
  String get engineDescGsf => 'Game Boy Advance .gsf/.minigsf';

  @override
  String get engineDescVio2sf => 'Nintendo DS .2sf/.mini2sf';

  @override
  String get engineDescNcsf =>
      'Nintendo DS .ncsf/.minincsf — synth SDAT/SSEQ (16 voci)';

  @override
  String get engineDescV2m => 'Synth V2M (.v2m/.v2mz)';

  @override
  String get engineDescSndh =>
      'Atari ST .sndh — vera emulazione 68000 + YM2149 + DAC STE · .ym (YM2–YM6, digidrums, SID)';

  @override
  String get engineDescLazyusf =>
      'Nintendo 64 .usf — emulazione R4300 + audio RSP';

  @override
  String get engineDescWonderswan => 'WonderSwan .wsr — emulazione NEC V30MZ';

  @override
  String get engineDescQsf => 'Capcom QSound .qsf — Z80 + chip QSound';

  @override
  String get engineDescHighlyTheoritical =>
      'Saturn .ssf / Dreamcast .dsf — 68000/ARM7 + SCSP';

  @override
  String get engineDescPt3 => 'ZX Spectrum .pt3 — vero synth AY-3-8910/YM2149';

  @override
  String get engineDescOrganya =>
      'Cave Story .org — il motore originale di Pixel';

  @override
  String get engineDescMinibae =>
      'Beatnik .rmf — Beatnik Audio Engine, musica web e da videogiochi di fine anni \'90';

  @override
  String get engineDescNtgs =>
      'Apple IIGS (Ensoniq 5503) — moduli NoiseTracker GS';

  @override
  String get engineDescRonKlaren => 'Amiga — moduli Ron Klaren (.rk)';

  @override
  String get engineDescSamCop =>
      'SAM Coupé — programmi Z80 che pilotano il SAA1099 (.cop)';

  @override
  String get engineDescPxtone => 'Il tracker di Pixel — .ptcop/.pttune';

  @override
  String get engineDescSc68 =>
      'Atari ST (YM2149/STE) + Amiga (Paula) — vero 68000 via emu68';

  @override
  String get engineDescPmd =>
      'Professional Music Driver del PC-98 — FM OPNA + SSG + campioni PPZ8';

  @override
  String get engineDescMdx =>
      'Sharp X68000 — .mdx (+ campioni .pdx), FM YM2151';

  @override
  String get engineDescFmp =>
      'Driver FMP del PC-98 — OPNA + PPZ8 (.opi/.ovi/.ozi)';

  @override
  String get engineDescEup => 'EUPHONY dell\'FM Towns — FM YM2612 + PCM (.eup)';

  @override
  String get engineDescMac => 'Lossless .ape';

  @override
  String get engineDescVgmstream =>
      'Formati audio streaming da videogiochi (700+, inclusi .rrds)';

  @override
  String get engineDescMiniaudio => 'PCM/MP3/FLAC/OGG — decoder di riserva';

  @override
  String browseCountSongs(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$loaded / $total brani',
      one: '$loaded / 1 brano',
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
      other: '$loaded / $total artisti',
      one: '$loaded / 1 artista',
    );
    return '$_temp0';
  }

  @override
  String browseLoadedSongs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n brani',
      one: '$n brano',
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
      other: '$n artisti',
      one: '$n artista',
    );
    return '$_temp0';
  }

  @override
  String browseGroupsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n gruppi',
      one: '$n gruppo',
    );
    return '$_temp0';
  }

  @override
  String get browseCountries => 'Paesi';

  @override
  String browseCountriesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n paesi',
      one: '$n paese',
    );
    return '$_temp0';
  }

  @override
  String get browseFoldersCard => 'Cartelle';

  @override
  String get featuredTitle => 'In evidenza oggi';

  @override
  String featuredPartyNow(String party) {
    return '$party è in corso proprio ora — i podi delle edizioni passate';
  }

  @override
  String featuredPartyStartsIn(int days, String party) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$party inizia tra $days giorni — i podi delle edizioni passate',
      one: '$party inizia domani — i podi delle edizioni passate',
    );
    return '$_temp0';
  }

  @override
  String featuredPartySeason(String series) {
    return 'È la stagione di $series — i podi delle edizioni passate';
  }

  @override
  String featuredMonthReleased(String month, String year) {
    return 'Uscito nel $month $year';
  }

  @override
  String featuredAnniversaryYearsAgo(int age, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age anni fa: i giochi del $year',
      one: 'Un anno fa: i giochi del $year',
    );
    return '$_temp0';
  }

  @override
  String featuredMonthDecade(String decade) {
    return 'Gli anni $decade';
  }

  @override
  String featuredAnniversaryAge(int age, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age anni fa: i giochi del $year',
      one: 'Un anno fa: i giochi del $year',
    );
    return '$_temp0';
  }

  @override
  String featuredMonthHeader(String month) {
    return 'Usciti a $month';
  }

  @override
  String get featuredAnniversaryHeader => 'Anniversari';

  @override
  String get featuredBirthdayHeader => 'Compleanni di oggi';

  @override
  String get featuredBirthdayWeekHeader => 'Compleanni della settimana';

  @override
  String featuredBirthdayWeekHeaderRange(
      String header, String start, String end) {
    return '$header ($start – $end)';
  }

  @override
  String featuredBirthdayWeekArtist(String artist) {
    return 'Compleanno di $artist questa settimana';
  }

  @override
  String featuredGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count playlist',
      one: '$count playlist',
    );
    return '$_temp0';
  }

  @override
  String get commonRetry => 'Riprova';

  @override
  String get netErrorOffline =>
      'Sei offline. La musica scaricata continua a suonare; i contenuti online torneranno con la connessione.';

  @override
  String get netErrorSlow =>
      'Il server impiega troppo a rispondere: la rete potrebbe essere instabile o il server sovraccarico. Si ricaricherà da solo appena risponde.';

  @override
  String get netErrorServer =>
      'Il server ha dei problemi in questo momento. Riprova tra poco.';

  @override
  String get netErrorGeneric =>
      'Impossibile caricare questo contenuto. Riprova tra poco.';

  @override
  String get netBannerOffline =>
      'Offline — la musica scaricata resta disponibile';

  @override
  String get netBannerSlow =>
      'Il server non risponde — nuovo tentativo automatico';

  @override
  String get commonOptions => 'Opzioni';

  @override
  String get commonDownload => 'Scarica';

  @override
  String get commonDeleteDownload => 'Elimina il download';

  @override
  String get commonAddToPlaylist => 'Aggiungi alla playlist';

  @override
  String get commonPlayNext => 'Riproduci successivo';

  @override
  String get commonAddToQueueEnd => 'Aggiungi alla fine della coda';

  @override
  String get commonAddToFavorites => 'Aggiungi ai preferiti';

  @override
  String get commonRemoveFromFavorites => 'Rimuovi dai preferiti';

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
  String get subsongDeleteDownloadTitle => 'Eliminare questo download?';

  @override
  String subsongDeleteDownloadBody(String path) {
    return 'Il file e le sue voci locali (cronologia, tracce) verranno eliminati.\n\n$path';
  }

  @override
  String get subsongReadTracksFailed => 'Impossibile leggere le tracce';

  @override
  String subsongTrackNumber(int number) {
    return 'Traccia $number';
  }

  @override
  String get subsongDefaultTrack => 'Traccia predefinita';

  @override
  String subsongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sottobrani',
      one: '$count sottobrano',
    );
    return '$_temp0';
  }

  @override
  String get subsongPlayAll => 'Riproduci tutto';

  @override
  String get albumDownloading => 'Download dell\'album in corso…';

  @override
  String albumDownloadingProgress(int done, int total) {
    return 'Download dell\'album in corso… ($done/$total)';
  }

  @override
  String get albumDownloadToSeeTracks =>
      'Scarica l\'album per vederne le tracce';

  @override
  String get albumNotDownloadedHint =>
      'Album non scaricato — avvia la riproduzione per scaricarlo';

  @override
  String albumTrackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count brani',
      one: '$count brano',
    );
    return '$_temp0';
  }

  @override
  String playChoiceSkippedShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count brevi escluse',
      one: '$count breve esclusa',
    );
    return '$_temp0';
  }

  @override
  String get albumLoadingInfo => 'Caricamento dei dettagli…';

  @override
  String albumAka(String label) {
    return 'alias $label';
  }

  @override
  String get albumPlayAlbum => 'Riproduci l\'album';

  @override
  String libraryItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '$count elemento',
    );
    return '$_temp0';
  }

  @override
  String get libraryDownloadFromSearchFirst =>
      'Riproduci prima questo brano dalla ricerca per scaricarlo';

  @override
  String get libraryAddedTrack => 'Brano aggiunto alla libreria';

  @override
  String get libraryAddedAlbum => 'Album aggiunto alla libreria';

  @override
  String get libraryAddedArtist => 'Artista aggiunto alla libreria';

  @override
  String get libraryRemovedTrack => 'Brano rimosso dalla libreria';

  @override
  String get libraryRemovedAlbum => 'Album rimosso dalla libreria';

  @override
  String get libraryRemovedArtist => 'Artista rimosso dalla libreria';

  @override
  String get libraryImportBeforeAddTitle => 'Importare prima?';

  @override
  String get libraryImportBeforeAddBody =>
      'Questo file viene riprodotto da una posizione temporanea che il sistema può svuotare. Importarlo nella libreria locale perché la voce sopravviva?';

  @override
  String get libraryImportBeforeAddArchiveBody =>
      'Questo brano proviene da un archivio aperto in una cache temporanea. L’intero archivio sarà importato nella libreria locale, file di corredo compresi.';

  @override
  String get libraryAddNeedsCatalogueId =>
      'Impossibile aggiungere questo brano: il suo identificativo di catalogo è sconosciuto su questo dispositivo.';

  @override
  String songTilePlayFailed(String message) {
    return 'Riproduzione non riuscita: $message';
  }

  @override
  String downloadFailed(String label) {
    return 'Download non riuscito — $label';
  }

  @override
  String downloadInProgress(String label) {
    return 'Download — $label';
  }

  @override
  String get downloadsTitle => 'Download';

  @override
  String get downloadsEmpty => 'Nessun download in attesa';

  @override
  String get downloadsPause => 'Metti in pausa';

  @override
  String get downloadsResume => 'Riprendi';

  @override
  String get downloadsCancel => 'Annulla il download';

  @override
  String get downloadsClear => 'Rimuovi tutto';

  @override
  String get downloadsPausedBanner =>
      'Download in pausa — il file corrente viene completato';

  @override
  String downloadInProgressPct(String label, int percent) {
    return 'Download — $label $percent %';
  }

  @override
  String get miniPlayerQueue => 'Playlist';

  @override
  String get miniPlayerHideQueue => 'Nascondi la playlist';

  @override
  String get transportShuffle => 'Riproduzione casuale';

  @override
  String get transportShuffleOn => 'Riproduzione casuale attiva';

  @override
  String get transportLoopOff => 'Ripetizione disattivata';

  @override
  String get transportLoopQueue => 'Ripeti: coda';

  @override
  String get transportLoopTrack => 'Ripeti: brano corrente';

  @override
  String get vizStereo => 'Stereo';

  @override
  String get vizSpectrum => 'Spettro';

  @override
  String get vizVoices => 'Voci';

  @override
  String get vizNotes => 'Note';

  @override
  String get vizPiano => 'Piano';

  @override
  String get vizPatterns => 'Pattern';

  @override
  String get patternScrollMode => 'Modalità scorrimento';

  @override
  String get patternSmoothScroll => 'Scorrimento fluido';

  @override
  String get patternPinnedRow => 'Riga attiva fissata';

  @override
  String get patternVolumeBars => 'Barre del volume';

  @override
  String get patternColorScheme => 'Schema colori';

  @override
  String get patternSize => 'Dimensione';

  @override
  String get patternColumns => 'Colonne';

  @override
  String get patternColumnsAll => 'Completo';

  @override
  String get patternColumnsNoteInstr => 'Ridotto';

  @override
  String get patternColumnsNote => 'Minimo';

  @override
  String get vizClose => 'Chiudi il visualizzatore';

  @override
  String get vizFullscreen => 'Schermo intero';

  @override
  String get vizExitFullscreen => 'Esci da schermo intero';

  @override
  String get vizPrevPreset => 'Preset precedente';

  @override
  String get vizNextPreset => 'Preset successivo';

  @override
  String get vizProjectmUnavailable => 'projectM non disponibile';

  @override
  String get voicesTitle => 'Voci';

  @override
  String get voicesSpeed => 'Velocità';

  @override
  String get voicesSpeedNormal => 'Velocità normale';

  @override
  String get voicesSpeedNative => 'Tempo del motore — intonazione invariata';

  @override
  String get voicesSpeedResampled =>
      'Ricampionato — cambia anche l\'intonazione';

  @override
  String get voicesNone => 'Nessuna voce per questo brano.';

  @override
  String get voicesLongPressSolo => 'pressione prolungata = solo';

  @override
  String get voicesMuteAll => 'Disattiva tutto';

  @override
  String get voicesUnmuteAll => 'Riattiva tutto';

  @override
  String get voicesStereoOutput => 'Uscita stereo';

  @override
  String get voicesLeft => 'Sinistra';

  @override
  String get voicesRight => 'Destra';

  @override
  String get enginesFormatsTitle => 'Formati riproducibili';

  @override
  String enginesFormatsSummary(int formats, int engines) {
    return '$formats formati riproducibili, distribuiti su $engines motori di riproduzione.';
  }

  @override
  String enginesLicenseFormats(String license, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count formati',
      one: '$count formato',
    );
    return '$license · $_temp0';
  }

  @override
  String stilCoverOf(String title, String artist) {
    return 'Riprende $title di $artist';
  }

  @override
  String stilCover(String work) {
    return 'Riprende $work';
  }

  @override
  String get playerQueue => 'Coda';

  @override
  String get queueEdit => 'Modifica';

  @override
  String get queueEditDone => 'Fine';

  @override
  String get queueClear => 'Svuota la coda';

  @override
  String get queueAutoplayOn =>
      'Riproduzione automatica attiva: brani simili seguono la coda';

  @override
  String get queueAutoplayOff => 'Riproduzione automatica disattivata';

  @override
  String get queueAutoplayRow => 'Aggiunto dalla riproduzione automatica';

  @override
  String get queueRadioRow => 'Aggiunto dalla radio';

  @override
  String get queueClearConfirmTitle => 'Svuotare la coda?';

  @override
  String get queueClearConfirmBody =>
      'La coda verrà svuotata e la riproduzione si fermerà.';

  @override
  String get queueClearConfirm => 'Svuota';

  @override
  String get queueRemoveSelected => 'Rimuovi selezione';

  @override
  String get queueRemoveTrack => 'Rimuovi dalla coda';

  @override
  String get queueReorder => 'Riordina';

  @override
  String get playerArtwork => 'Artwork';

  @override
  String get playerVisualizer => 'Visualizzatore';

  @override
  String get playerVoices => 'Voci';

  @override
  String get playerTrackInfo => 'Info del brano';

  @override
  String get playerShowQueue => 'Playlist';

  @override
  String get playerHideQueue => 'Nascondi la playlist';

  @override
  String get playerNoTrackInfo => 'Nessuna informazione disponibile.';

  @override
  String get playerViewSubsongs => 'Vedi i sottobrani';

  @override
  String get playerViewAlbum => 'Vedi l\'album';

  @override
  String get playerViewArtist => 'Vedi l\'artista';

  @override
  String get playerAddToPlaylist => 'Aggiungi alla playlist';

  @override
  String get playerEngineSettings => 'Impostazioni del motore';

  @override
  String get queueAddToPlaylist => 'Aggiungi la coda a una playlist';

  @override
  String get playerMoreOptions => 'Altre opzioni';

  @override
  String get playerClose => 'Chiudi';

  @override
  String get playerCancel => 'Annulla';

  @override
  String get playerDelete => 'Elimina';

  @override
  String get playerAddFavorite => 'Aggiungi ai preferiti';

  @override
  String get playerRemoveFavorite => 'Rimuovi dai preferiti';

  @override
  String get playerAddToLibrary => 'Aggiungi alla libreria';

  @override
  String get playerRemoveFromLibrary => 'Rimuovi dalla libreria';

  @override
  String get playerAddedToLibrary => 'Brano aggiunto alla libreria';

  @override
  String get playerRemovedFromLibrary => 'Brano rimosso dalla libreria';

  @override
  String get playerDeleteDownload => 'Elimina il download';

  @override
  String get playerRedownload => 'Riscarica il file';

  @override
  String get playerRedownloadUnavailable =>
      'Riscaricamento non disponibile per questo file';

  @override
  String get playerDeleteDownloadTitle => 'Eliminare il download?';

  @override
  String playerDeleteDownloadBody(String path) {
    return 'Il file e le sue voci locali (cronologia, tracce) verranno eliminati.\n\n$path';
  }

  @override
  String get homeYourTrends => 'Le tue tendenze';

  @override
  String get homeYourAllTimeTop => 'La tua top di sempre';

  @override
  String get homeTrending => 'Tendenze';

  @override
  String get homeFeaturedPlaylists => 'Playlist in evidenza';

  @override
  String get homeAllTimeTop => 'Top di sempre';

  @override
  String get homePeriod7d => '7 gg';

  @override
  String get homePeriod30d => '30 gg';

  @override
  String get homePeriod90d => '90 gg';

  @override
  String homePlaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ascolti',
      one: '$n ascolto',
    );
    return '$_temp0';
  }

  @override
  String homeTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n brani',
      one: '$n brano',
    );
    return '$_temp0';
  }

  @override
  String get homePlaylistUnreadable => 'Playlist vuota o illeggibile';

  @override
  String get homeExtractingArchive => 'Estrazione dell’archivio…';

  @override
  String get homeArchiveEmpty => 'Nessun file riproducibile nell’archivio';

  @override
  String get homeNothingPlayable => 'Niente di riproducibile nella selezione';

  @override
  String get homeAlbumLoadFailed => 'Impossibile caricare questo album';

  @override
  String get homeSongLoadFailed => 'Impossibile caricare questo brano';

  @override
  String get navStats => 'Statistiche';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get playlistMoveUp => 'Sposta nella cartella superiore';

  @override
  String playlistFolderPlaylistCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n playlist',
      one: '$n playlist',
    );
    return '$_temp0';
  }

  @override
  String playlistFolderSubfolderCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sottocartelle',
      one: '$n sottocartella',
    );
    return '$_temp0';
  }

  @override
  String get playlistDeleteFolderContentsHeader =>
      'Questa cartella e tutto il suo contenuto verranno eliminati definitivamente:';

  @override
  String get playlistDeleteFolderEmptyBody =>
      'Questa cartella verrà eliminata.';

  @override
  String get playlistFolderRoot => 'Radice';

  @override
  String get playlistMoveToFolder => 'Sposta in una cartella';

  @override
  String playlistDeleteTitle(String name) {
    return 'Eliminare «$name»?';
  }

  @override
  String get playlistDeleteBody =>
      'Questa playlist verrà eliminata definitivamente.';

  @override
  String get playlistRenameFolderTitle => 'Rinomina cartella';

  @override
  String get playlistClearFavorites => 'Elimina tutti i preferiti';

  @override
  String get playlistClearFavoritesTitle => 'Eliminare tutti i preferiti?';

  @override
  String get playlistClearFavoritesBody =>
      'Perderai tutti i tuoi brani preferiti. Operazione irreversibile.';

  @override
  String get playlistRemoveFromLibrary => 'Rimuovi dalla libreria';

  @override
  String get playlistServerReadOnly => 'Playlist del server · sola lettura';

  @override
  String get navAbout => 'Informazioni';

  @override
  String get navMore => 'Altro';

  @override
  String get shellAlbumQueuedAtEnd => 'Album aggiunto alla fine della coda';

  @override
  String get shellAlbumQueuedNext => 'L\'album verrà riprodotto subito dopo';

  @override
  String get shellAddingToQueue => 'Aggiunta alla coda…';

  @override
  String get shellAddingNext => 'Aggiunta come successivo…';

  @override
  String shellDownloadFailed(String error) {
    return 'Download non riuscito: $error';
  }

  @override
  String shellTracksQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count brani aggiunti alla coda',
      one: '$count brano aggiunto alla coda',
    );
    return '$_temp0';
  }

  @override
  String shellTrackQueuedAtEnd(String title) {
    return '\"$title\" aggiunto alla fine della coda';
  }

  @override
  String shellTrackQueuedNext(String title) {
    return '\"$title\" verrà riprodotto subito dopo';
  }

  @override
  String shellDownloadFailedSkipping(String title) {
    return 'Download non riuscito: $title — passo al brano successivo';
  }

  @override
  String get shellNetworkUnavailable =>
      'Riproduzione interrotta: la rete sembra non disponibile.';

  @override
  String get statsTitle => 'Statistiche';

  @override
  String statsPeriodDays(int n) {
    return '$n giorni';
  }

  @override
  String get statsPeriodThisYear => 'Quest\'anno';

  @override
  String get statsPeriodAll => 'Tutto';

  @override
  String get statsByMonthOrYear => 'Per mese / anno…';

  @override
  String get statsByYear => 'Per anno';

  @override
  String get statsByMonth => 'Per mese';

  @override
  String get statsPlaysLabel => 'Ascolti';

  @override
  String get statsTracksLabel => 'Brani';

  @override
  String get statsArtistsLabel => 'Artisti';

  @override
  String get statsAlbumsLabel => 'Album';

  @override
  String get statsListenTime => 'Tempo di ascolto';

  @override
  String get statsByCollection => 'Per collezione';

  @override
  String get statsByFormat => 'Per formato';

  @override
  String get statsByEngine => 'Per motore';

  @override
  String get statsPlaylistsLabel => 'Playlist';

  @override
  String get statsLocalFilesSection => 'File scaricati';

  @override
  String get statsFilesLabel => 'File';

  @override
  String get statsSpaceLabel => 'Spazio su disco';

  @override
  String get statsNoPlaysInPeriod => 'Nessun ascolto in questo periodo';

  @override
  String get statsNoPlays => 'Nessun ascolto';

  @override
  String get statsTopTracks => 'Top brani';

  @override
  String get statsTopAlbums => 'Top album';

  @override
  String get statsTopArtists => 'Top artisti';

  @override
  String statsTopTracksIn(String period) {
    return 'Top brani — $period';
  }

  @override
  String statsTopAlbumsIn(String period) {
    return 'Top album — $period';
  }

  @override
  String statsTopArtistsIn(String period) {
    return 'Top artisti — $period';
  }

  @override
  String get statsSeeAll => 'Vedi tutto';

  @override
  String statsPlays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ascolti',
      one: '$n ascolto',
    );
    return '$_temp0';
  }

  @override
  String statsTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n brani',
      one: '$n brano',
    );
    return '$_temp0';
  }

  @override
  String statsChartMax(int n) {
    return 'max $n';
  }

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonCreate => 'Crea';

  @override
  String get commonOk => 'OK';

  @override
  String get commonDelete => 'Elimina';

  @override
  String get commonRename => 'Rinomina';

  @override
  String get commonSort => 'Ordina';

  @override
  String get commonPlayAll => 'Riproduci tutto';

  @override
  String get sortName => 'Nome';

  @override
  String get sortTitle => 'Titolo';

  @override
  String get sortArtist => 'Artista';

  @override
  String get sortAlbum => 'Album';

  @override
  String get sortDateAdded => 'Data di aggiunta';

  @override
  String get sortDateModified => 'Data di modifica';

  @override
  String get commonClear => 'Cancella';

  @override
  String get sortRecentlyModified => 'Modificate di recente';

  @override
  String get sortCreationDate => 'Data di creazione';

  @override
  String get playlistNameHint => 'Nome';

  @override
  String get playlistNew => 'Nuova playlist';

  @override
  String get playlistNewFolder => 'Nuova cartella';

  @override
  String get playlistNewTooltip => 'Nuova playlist / cartella';

  @override
  String get playlistAddTo => 'Aggiungi alla playlist';

  @override
  String playlistAddToN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Aggiungi a $n playlist',
      one: 'Aggiungi a $n playlist',
    );
    return '$_temp0';
  }

  @override
  String get playlistSelectOne => 'Seleziona una playlist';

  @override
  String get playlistFilterHint => 'Filtra le playlist…';

  @override
  String get playlistSearchHint => 'Cerca una playlist…';

  @override
  String get playlistNoMatch => 'Nessuna playlist corrispondente';

  @override
  String get playlistNoneCreateHint => 'Nessuna playlist — creane una con +';

  @override
  String playlistTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n brani',
      one: '$n brano',
      zero: 'Nessun brano',
    );
    return '$_temp0';
  }

  @override
  String get playlistDuplicatesTitle => 'Già presenti';

  @override
  String playlistDuplicatesBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n elementi sono già presenti nelle playlist selezionate.',
      one: '$n elemento è già presente nelle playlist selezionate.',
    );
    return '$_temp0';
  }

  @override
  String get playlistSkipDuplicates => 'Ignora i duplicati';

  @override
  String get playlistAddAgain => 'Aggiungi di nuovo';

  @override
  String playlistTracksAdded(int n, int m) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n brani aggiunti',
      one: '$n brano aggiunto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m playlist',
      one: '$n playlist',
    );
    return '$_temp0 a $_temp1';
  }

  @override
  String playlistAddFailed(String error) {
    return 'Impossibile aggiungere: $error';
  }

  @override
  String get playlistRenameTitle => 'Rinomina la playlist';

  @override
  String playlistDeleteFolderTitle(String name) {
    return 'Eliminare la cartella “$name”?';
  }

  @override
  String get playlistDeleteFolderBody =>
      'Il suo contenuto risale di un livello.';

  @override
  String get playlistEmpty => 'Playlist vuota';

  @override
  String get trackOptionsAddToLibrary => 'Aggiungi alla libreria';

  @override
  String get trackOptionsRemoveFromLibrary => 'Rimuovi dalla libreria';

  @override
  String get trackOptionsAddedToLibrary => 'Brano aggiunto alla libreria';

  @override
  String get trackOptionsRemovedFromLibrary => 'Brano rimosso dalla libreria';

  @override
  String get trackOptionsViewAlbum => 'Vedi l\'album';

  @override
  String get trackOptionsViewArtist => 'Vedi l\'artista';

  @override
  String get trackOptionsPlayNow => 'Riproduci ora';

  @override
  String get trackOptionsPlayNext => 'Riproduci successivo';

  @override
  String get trackOptionsAddToQueueEnd => 'Aggiungi alla fine della coda';

  @override
  String get trackOptionsPlayLast => 'Riproduci per ultimo';

  @override
  String get trackOptionsDeleteDownload => 'Elimina il download';

  @override
  String get trackOptionsDeleteDownloadTitle => 'Eliminare questo download?';

  @override
  String trackOptionsDeleteDownloadBody(String path) {
    return 'Il file e le sue voci locali (cronologia, tracce) verranno eliminati.\n\n$path';
  }

  @override
  String get trackOptionsDownloadDeleted => 'Download eliminato';

  @override
  String get trackOptionsAddToFavorites => 'Aggiungi ai preferiti';

  @override
  String get trackOptionsRemoveFromFavorites => 'Rimuovi dai preferiti';

  @override
  String get trackOptionsAlbumAddedToFavorites => 'Album aggiunto ai preferiti';

  @override
  String get trackOptionsAlbumRemovedFromFavorites =>
      'Album rimosso dai preferiti';

  @override
  String get trackOptionsAlbumNotDownloaded =>
      'Album non scaricato — niente da eliminare';

  @override
  String get trackOptionsDeleteAlbumTitle => 'Eliminare l\'album scaricato?';

  @override
  String trackOptionsDeleteAlbumBody(String dir) {
    return 'La cartella e tutte le sue voci locali (tracce, cronologia) verranno eliminate.\n\n$dir';
  }

  @override
  String get trackOptionsAlbumDeleted => 'Album eliminato dalla memoria locale';

  @override
  String get trackOptionsRedownloadAlbum => 'Riscarica l\'album';

  @override
  String get trackOptionsRedownloadAlbumSubtitle =>
      'Riscrive i file E le voci locali';

  @override
  String get trackOptionsDeleteAlbumFiles => 'Elimina i file dell\'album';

  @override
  String get trackOptionsDeleteAlbumFilesSubtitle =>
      'Cartella scaricata + voci locali (cronologia)';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsGeneral => 'Generali';

  @override
  String get settingsGeneralSubtitle => 'Tema';

  @override
  String get settingsVisualisation => 'Visualizzazione';

  @override
  String get settingsVisualisationSubtitle => 'Oscilloscopi, artwork di sfondo';

  @override
  String get settingsPlayback => 'Riproduzione';

  @override
  String get settingsPlaybackSubtitle => 'Ripetizioni, dissolvenza, silenzio';

  @override
  String get settingsEngines => 'Motori';

  @override
  String get settingsEnginesSubtitle => 'libopenmpt, NSF, GBS, MIDI';

  @override
  String get settingsData => 'Dati';

  @override
  String get settingsDataSubtitle => 'Identificativo, cronologia, ripristino';

  @override
  String get settingsBackupExport => 'Esporta un backup';

  @override
  String get settingsBackupExportSubtitle =>
      'Salva la tua libreria, le playlist e le impostazioni in un file';

  @override
  String get settingsBackupImport => 'Importa un backup';

  @override
  String get settingsBackupImportSubtitle =>
      'Ripristina i tuoi dati da un file di backup';

  @override
  String get settingsBackupExportFailed =>
      'Esportazione del backup non riuscita';

  @override
  String get settingsBackupImportConfirmTitle => 'Importare il backup?';

  @override
  String get settingsBackupImportConfirmBody =>
      'Questo sostituisce la libreria, le playlist e le impostazioni su questo dispositivo. I file scaricati vengono mantenuti.';

  @override
  String get settingsBackupImportConfirm => 'Importa';

  @override
  String get settingsBackupImportedTitle => 'Backup importato';

  @override
  String get settingsBackupImportedBody =>
      'I tuoi dati sono stati ripristinati. Riavvia l’app per applicare tutto.';

  @override
  String get settingsBackupTooNew =>
      'Questo backup è stato creato da una versione più recente dell’app';

  @override
  String get settingsBackupInvalid => 'Backup Rewamp non valido';

  @override
  String get settingsBackupImportFailed =>
      'Importazione del backup non riuscita';

  @override
  String get settingsAbout => 'Informazioni';

  @override
  String get settingsAboutSubtitle => 'Crediti e licenze';

  @override
  String get settingsCreditsSubtitle => 'Librerie, dati e componenti';

  @override
  String get settingsSupport => 'Contatti e supporto';

  @override
  String get settingsSupportSubtitle => 'Contattaci, sito web';

  @override
  String get settingsSupportEmail => 'Invia un\'email';

  @override
  String get settingsSupportEmailSubtitle => 'Domanda, bug o suggerimento';

  @override
  String get settingsSupportEmailSubject => 'Rewamp — supporto';

  @override
  String get settingsSupportEmailIntro =>
      'Descrivi sopra la tua domanda, il bug o il suggerimento. Le informazioni qui sotto ci aiutano ad aiutarti.';

  @override
  String get settingsSupportWebsite => 'Sito web';

  @override
  String get settingsDonation => 'Sostieni Rewamp';

  @override
  String get settingsDonationSubtitle => 'Una mancia, se ti va';

  @override
  String get settingsDonationBlurb =>
      'Rewamp è gratuito e senza pubblicità — un lavoro fatto con passione dedicato alla conservazione della cultura demoscene e retro. Le donazioni aiutano a finanziare lo sviluppo dell\'app e a coprire i costi di hosting del database. Nessun obbligo: se l\'app ti piace, un piccolo gesto è sempre gradito.';

  @override
  String get settingsDonationFloppy => 'Un floppy disk';

  @override
  String get settingsDonationCartridge => 'Una cartuccia';

  @override
  String get settingsDonationBox => 'Un gioco in scatola';

  @override
  String get settingsDonationCustom => 'Scegli un importo';

  @override
  String get settingsCancel => 'Annulla';

  @override
  String get settingsOk => 'OK';

  @override
  String get settingsDelete => 'Elimina';

  @override
  String get settingsReset => 'Ripristina';

  @override
  String get settingsRenew => 'Rinnova';

  @override
  String get settingsOff => 'Off';

  @override
  String get settingsOn => 'On';

  @override
  String get settingsAuto => 'Auto';

  @override
  String get settingsInfinite => 'Infinito';

  @override
  String get settingsDefault => 'Predefinito';

  @override
  String get settingsCoreNoScope => 'senza oscilloscopio';

  @override
  String get settingsNone => 'Nessuno';

  @override
  String get settingsLevelLow => 'Basso';

  @override
  String get settingsLevelHigh => 'Alto';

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
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeLight => 'Chiaro';

  @override
  String get settingsThemeDark => 'Scuro';

  @override
  String get settingsArtworkTintTitle => 'Colora il player con l\'artwork';

  @override
  String get settingsArtworkTintSubtitle =>
      'Il player riprende il colore dominante della copertina';

  @override
  String get settingsGlassEffectTitle => 'Effetto liquid glass';

  @override
  String get settingsGlassEffectSubtitle =>
      'Lente e sfocatura sulle barre inferiori — da disattivare sui dispositivi lenti';

  @override
  String get settingsSkipIntroTitle => 'Salta l\'intro all\'avvio';

  @override
  String get settingsSkipIntroSubtitle =>
      'Apri direttamente l\'app, senza l\'animazione';

  @override
  String get settingsResetSection => 'Ripristina questa sezione';

  @override
  String get settingsResetEngine => 'Ripristina questo motore';

  @override
  String get settingsResetChoices => 'Ripristina queste scelte';

  @override
  String get settingsResetToDefault => 'Valore predefinito';

  @override
  String get settingsStartInVizTitle => 'Avvia in modalità visualizzatore';

  @override
  String get settingsStartInVizSubtitle =>
      'Il player si apre sugli oscilloscopi anziché sull\'artwork';

  @override
  String get settingsVoiceGridTitle => 'Griglia dell\'oscilloscopio voci';

  @override
  String get settingsVoiceGridSubtitle =>
      'Mostra i bordi che separano ogni voce';

  @override
  String get settingsKeepAwakeTitle => 'Mantieni lo schermo acceso';

  @override
  String get settingsKeepAwakeSubtitle =>
      'Mentre un visualizzatore è attivo, lo schermo non si oscura né si blocca';

  @override
  String get settingsVoiceNamesTitle => 'Nomi delle voci';

  @override
  String get settingsVoiceNamesSubtitle =>
      'Mostra il nome di ogni voce nel suo riquadro';

  @override
  String get settingsLineThickness => 'Spessore del tratto';

  @override
  String get settingsScopeVoiceColor => 'Oscilloscopio voci';

  @override
  String get settingsStereoColors => 'Stereo: colori';

  @override
  String get settingsStereoMono => 'Mono';

  @override
  String get settingsStereoBi => 'Bi';

  @override
  String get settingsStereoMonoColor => 'Stereo (mono)';

  @override
  String get settingsStereoLeftColor => 'Stereo sinistro';

  @override
  String get settingsStereoRightColor => 'Stereo destro';

  @override
  String get settingsNotePalette => 'Palette di colori';

  @override
  String get settingsNoteBoxStyle => 'Stile dei blocchi';

  @override
  String get settingsNoteStyleFlat => 'Flat';

  @override
  String get settingsNoteStyleBox => 'Box';

  @override
  String get settingsVizAll => 'Tutti i visualizzatori';

  @override
  String get settingsVizScopes => 'Oscilloscopi (stereo e per voce)';

  @override
  String get settingsVizFrameRate => 'Fotogrammi al secondo';

  @override
  String get settingsVizFrameRateScreen => 'Schermo';

  @override
  String settingsValueFps(int value) {
    return '$value fps';
  }

  @override
  String get settingsCrtSpeed => 'Intensità / velocità';

  @override
  String get settingsArtworkOpacity => 'Opacità dell\'artwork di sfondo';

  @override
  String get settingsProjectMTitle => 'Impostazioni projectM';

  @override
  String get settingsProjectMSubtitle => 'Preset, transizioni, qualità, mesh…';

  @override
  String get settingsNotifyTrackTitle => 'Notifiche al cambio di traccia';

  @override
  String get settingsNotifyTrackSubtitle =>
      'Notifica di sistema con il titolo della nuova traccia';

  @override
  String get settingsSilenceDetection => 'Rilevamento del silenzio';

  @override
  String get settingsCrossfade => 'Dissolvenza incrociata';

  @override
  String get localActionPlay => 'Riproduci file o una cartella';

  @override
  String get localActionImport => 'Importa file o una cartella';

  @override
  String localOpsImporting(String name) {
    return 'Importazione di $name…';
  }

  @override
  String get localOpsImportingSelection => 'Importazione dei file selezionati…';

  @override
  String localOpsDeleting(String name) {
    return 'Eliminazione di $name…';
  }

  @override
  String get localOpsPhaseCopying => 'copia';

  @override
  String get localOpsPhaseExtracting => 'estrazione';

  @override
  String get localOpsPhaseRegistering => 'aggiunta alla libreria';

  @override
  String get localOpsPhaseDeleting => 'rimozione dei file';

  @override
  String localOpsScanning(String name) {
    return 'Analisi di $name…';
  }

  @override
  String get localOpsPhaseScanning => 'elenco dei file';

  @override
  String get linkedRootsSection => 'Cartelle collegate';

  @override
  String get linkedRootAppFolder => 'Cartella Rewamp (app File)';

  @override
  String get linkedRootAppFolderHint =>
      'Metti i tuoi file nell’app File › Su iPhone › Rewamp, oppure copiali da un computer con il Finder. Vengono riprodotti da lì, non viene copiato nulla.';

  @override
  String get linkedRootsLink => 'Collega una cartella…';

  @override
  String get linkedRootsLinkSubtitle =>
      'Riprodotta da dove si trova, non viene copiato nulla';

  @override
  String linkedRootsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '$count file',
      zero: 'Nessun file elencato per ora',
    );
    return '$_temp0';
  }

  @override
  String get linkedRootUnavailable => 'Non raggiungibile al momento';

  @override
  String get linkedRootRescan => 'Aggiorna';

  @override
  String get linkedRootRename => 'Rinomina';

  @override
  String get linkedRootUnlink => 'Scollega';

  @override
  String get linkedRootUnlinkConfirmTitle => 'Scollegare questa cartella?';

  @override
  String get linkedRootUnlinkConfirmBody =>
      'Non viene eliminato nulla dal disco. I suoi preferiti e le voci nelle playlist restano, in grigio finché non viene collegata di nuovo.';

  @override
  String get linkedRootEmpty => 'Nessun file riproducibile in questa cartella.';

  @override
  String get linkedRootSearchHint => 'Cerca in questa cartella';

  @override
  String linkedRootSearchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count risultati',
      one: '$count risultato',
      zero: 'Nessun risultato',
    );
    return '$_temp0';
  }

  @override
  String get localImportFiles => 'Importa file';

  @override
  String get storageLocalImports => 'Importazioni locali';

  @override
  String get settingsVgmJapaneseTags => 'Tag giapponesi (GD3)';

  @override
  String get settingsVgmJapaneseTagsHelp =>
      'Preferisce i campi giapponesi (titolo, gioco, artista) dei tag VGM quando presenti.';

  @override
  String get settingsVgmLoopFade => 'Dissolvenza finale dei brani in loop';

  @override
  String get settingsVgmLoopFadeHelp =>
      'Il formato VGM non prevede dissolvenza: un brano in loop ripete il loop due volte, poi sfuma in questo tempo. Disattivato = stop netto. I brani senza loop finiscono così come sono.';

  @override
  String get localImportFolder => 'Importa una cartella';

  @override
  String get localLibraryTitle => 'Su questo dispositivo';

  @override
  String get libraryOnAnotherDevice => 'Su un altro dispositivo';

  @override
  String get libraryHideElsewhere =>
      'Nascondi ciò che non è su questo dispositivo';

  @override
  String get localLibraryEmpty =>
      'Nessuna importazione locale. Usa «Importa file» o «Importa una cartella» dalla Home.';

  @override
  String queueLimitReached(int count) {
    return 'Coda limitata ai primi $count brani';
  }

  @override
  String localDeleteTrackConfirm(String name) {
    return 'Eliminare «$name»? Il file e i file associati (copertina…) saranno rimossi.';
  }

  @override
  String localDeleteFolderConfirm(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminare la cartella «$name» e i suoi $count brani?',
      one: 'Eliminare la cartella «$name» e il suo $count brano?',
    );
    return '$_temp0';
  }

  @override
  String localImportDone(int count) {
    return '$count tracce importate nella libreria';
  }

  @override
  String localImportDoneAlbums(int tracks, int albums) {
    return '$tracks brano/i importato/i — $albums album';
  }

  @override
  String localImportFailed(String error) {
    return 'Importazione non riuscita: $error';
  }

  @override
  String get settingsCrossfadeHelp =>
      'Fonde la fine di ogni traccia con l\'inizio della successiva. A 0 la riproduzione resta senza pause.';

  @override
  String get settingsMinSubsongSection => 'Sottobrani troppo brevi';

  @override
  String get settingsMinSubsongTitle => 'Durata minima';

  @override
  String get settingsMinSubsongHelp =>
      'I sottobrani più brevi restano fuori dall\'elenco e dalla coda: un file di gioco contiene spesso più effetti sonori che musica. A 0 non viene escluso nulla; una durata sconosciuta non è mai considerata breve.';

  @override
  String get localNewFolder => 'Nuova cartella';

  @override
  String get localFolderName => 'Nome della cartella';

  @override
  String get localRename => 'Rinomina';

  @override
  String get localMoveTo => 'Sposta in…';

  @override
  String get localMove => 'Sposta';

  @override
  String get localMoveNothing => 'Niente è stato spostato';

  @override
  String get localNameInvalid => 'Nome non valido';

  @override
  String get localNameTaken => 'Questo nome è già in uso';

  @override
  String get localMoveIntoItself =>
      'Una cartella non può essere spostata dentro sé stessa';

  @override
  String get localManageFailed => 'Operazione non riuscita';

  @override
  String subsongSkippedShort(int seconds) {
    return 'Non messo in coda: meno di $seconds s (Impostazioni → Riproduzione)';
  }

  @override
  String get settingsAutoplaySection => 'Riproduzione automatica';

  @override
  String get settingsAutoplayTitle => 'Continua dopo la coda';

  @override
  String get settingsAutoplaySubtitle =>
      'Quando la coda sta per finire, vi vengono aggiunti brani simili. Il pulsante ∞ nella coda è la stessa impostazione.';

  @override
  String get settingsAutoplaySize => 'Brani aggiunti ogni volta';

  @override
  String get settingsAutoplayMode => 'Come vengono scelti i brani';

  @override
  String get settingsAutoplayModeAuto => 'Automatico';

  @override
  String get settingsAutoplayModeAutoHint =>
      'Prima gli stessi artisti, poi i loro gruppi, poi la stessa collezione.';

  @override
  String get settingsAutoplayModeArtist => 'Stessi artisti';

  @override
  String get settingsAutoplayModeArtistHint =>
      'Solo brani degli artisti appena riprodotti.';

  @override
  String get settingsAutoplayModeGroup => 'Stessi gruppi';

  @override
  String get settingsAutoplayModeGroupHint =>
      'Brani dei gruppi a cui appartengono quegli artisti.';

  @override
  String get settingsAutoplayModeCollection => 'Stessa collezione';

  @override
  String get settingsAutoplayModeCollectionHint =>
      'Brani casuali dalla stessa collezione, prima la stessa piattaforma.';

  @override
  String get settingsAutoplayModeRecent => 'Ascolti recenti';

  @override
  String get settingsAutoplayModeRecentHint =>
      'Scelti tra ciò che hai ascoltato di recente, non solo dalla coda.';

  @override
  String get settingsQueuePrefetchSection => 'Download della coda';

  @override
  String get settingsQueuePrefetchTitle => 'Scarica tutta la coda';

  @override
  String get settingsQueuePrefetchSubtitle =>
      'Un file alla volta; il brano mancante successivo parte appena arriva il precedente. Disattivato: solo il brano successivo.';

  @override
  String get settingsCdRipDeclickSection => 'Rip CD';

  @override
  String get settingsCdRipDeclickTitle =>
      'Rimuovi i clic all\'inizio della traccia';

  @override
  String get settingsCdRipDeclickSubtitle =>
      'I rip CD difettosi (mp3, ape, ogg, flac…) spesso iniziano con alcuni campioni corrotti. Vengono riparati fino a 200 ms di musica vera; poi il filtro si ritira.';

  @override
  String get settingsSilenceSkipTitle =>
      'Passa al brano successivo se c\'è silenzio';

  @override
  String get settingsSilenceSkipSubtitle =>
      'Avanza automaticamente quando l\'uscita resta silenziosa';

  @override
  String get settingsSilenceDelay => 'Ritardo di silenzio';

  @override
  String get settingsDefaultDuration => 'Durata predefinita';

  @override
  String get settingsDefaultDurationHelp =>
      'Usata quando un brano non fornisce alcuna durata nota (nessun tag, nessun metadato dal server) — evita che suoni o si ripeta all\'infinito. Non si applica mai ai brani Amiga (UADE), che hanno il proprio database di durate.';

  @override
  String get settingsForcedLoopHeader => 'Ripetizione / dissolvenza forzate';

  @override
  String get settingsForcedLoopHelp =>
      'Alcuni formati ripetono una sezione precisa (VGM, moduli tracker…); altri no. \"Infinito\" ignora la fine naturale del brano.';

  @override
  String get settingsForceLoopCount => 'Forza il numero di ripetizioni';

  @override
  String get settingsLoopCount => 'Numero di ripetizioni';

  @override
  String get settingsForceFadeout => 'Forza una dissolvenza in uscita';

  @override
  String get settingsFadeoutDuration => 'Durata della dissolvenza';

  @override
  String get settingsResetEnginesTitle =>
      'Ripristinare le impostazioni dei motori?';

  @override
  String get settingsResetEnginesBody =>
      'Tutte le impostazioni dei motori torneranno ai valori predefiniti.';

  @override
  String get settingsResetDefaultsTitle => 'Ripristina i valori predefiniti';

  @override
  String get settingsResetDefaultsSubtitle => 'Tutti i motori';

  @override
  String get settingsDefaultDecoders => 'Decoder predefiniti';

  @override
  String get settingsDefaultDecodersSubtitle =>
      'Formati riproducibili da più motori';

  @override
  String get settingsDecodersHelp =>
      'Alcuni formati possono essere riprodotti da più motori. Scegli quale usare come predefinito — tutti gli altri formati vengono instradati automaticamente.';

  @override
  String get settingsDecoderAmigaTrackers => 'Moduli Amiga (mod, med, okt…)';

  @override
  String get settingsEngineOpenmptSubtitle => 'Tracker — MOD, XM, S3M, IT…';

  @override
  String get settingsEngineXmpSubtitle =>
      'Moduli che libopenmpt non legge — .musx, .liq, .fnk…';

  @override
  String get settingsEngineGmeSubtitle =>
      'SPC, VGM(gme), KSS, AY… — EQ, stereo';

  @override
  String get settingsEngineNsfSubtitle =>
      'NES / NSF — qualità, filtri, opzioni per chip';

  @override
  String get settingsEngineGbsSubtitle => 'Game Boy / GBS — filtro passa-alto';

  @override
  String get settingsEngineMidiSubtitle => 'MIDI — SoundFont in uso';

  @override
  String get settingsEngineGsfSubtitle =>
      'GBA / GSF — interpolazione, passa-basso, eco';

  @override
  String get settingsEngineUadeSubtitle =>
      'Amiga — panoramica, cuffie, guadagno, LED';

  @override
  String get settingsEngineSidSubtitle =>
      'C64 / SID — clock, modello, filtri ReSIDfp';

  @override
  String get settingsEngineAdplugSubtitle =>
      'AdLib OPL — modalità armonica stereo/surround';

  @override
  String get settingsEngineHeSubtitle => 'PSF / PS1-PS2 — SPU, riverbero';

  @override
  String get settingsEngineVgmSubtitle =>
      'VGM / S98 / DRO — core YM2612, OPL3, QSound…';

  @override
  String get settingsMasterVolume => 'Volume principale';

  @override
  String get settingsAmplification => 'Amplificazione';

  @override
  String get settingsAmigaFilter => 'Filtro Amiga';

  @override
  String get settingsInterpolation => 'Interpolazione';

  @override
  String get settingsPolyphony => 'Polifonia';

  @override
  String get settingsReverb => 'Riverbero';

  @override
  String get settingsChorus => 'Chorus';

  @override
  String get playbackMt32NoRoms =>
      'Questo MIDI è scritto per un Roland MT-32. Senza le sue ROM viene suonato con la SoundFont, con gli strumenti adattati al General MIDI — importa le ROM in Impostazioni › Motori › Munt.';

  @override
  String get settingsMidiMt32ToGm => 'Adattare i file MT-32';

  @override
  String get settingsMidiMt32ToGmSubtitle =>
      'Un MIDI scritto per Roland MT-32 numera i suoi programmi secondo l\'elenco del MT-32: tradotti nell\'equivalente General MIDI più vicino, suonano con strumenti plausibili invece che casuali.';

  @override
  String get settingsInterpNone => 'Nessuna';

  @override
  String get settingsInterpLinear => 'Lineare';

  @override
  String get settingsInterpCubic => 'Cubica';

  @override
  String get settingsInterpSinc => 'Sinc (migliore)';

  @override
  String get settingsStereoSeparation => 'Separazione stereo';

  @override
  String get settingsGmeSilenceSubtitle =>
      'Termina il brano quando il motore rileva un lungo silenzio';

  @override
  String get settingsStereoDepth => 'Profondità stereo';

  @override
  String get settingsEqualizer => 'Equalizzatore';

  @override
  String get settingsGmeEqSubtitle =>
      'AY, GBS, HES, KSS, NSF, NSFe, SAP, VGM — nessun effetto su SPC';

  @override
  String get settingsBass => 'Bassi';

  @override
  String get settingsTreble => 'Alti';

  @override
  String get settingsAppliedLive =>
      'Applicato immediatamente, anche durante la riproduzione.';

  @override
  String get settingsAppliedNextTrack =>
      'Applicato al prossimo brano caricato.';

  @override
  String get settingsSidEmulation => 'Emulazione';

  @override
  String get settingsSidResidfp => 'ReSIDfp (preciso)';

  @override
  String get settingsSidLite => 'SIDLite (veloce)';

  @override
  String get settingsSidSampling => 'Campionamento';

  @override
  String get settingsSidSamplingInterp => 'Interpolazione (veloce)';

  @override
  String get settingsSidSamplingResample => 'Resample (migliore)';

  @override
  String get settingsSidClock => 'Clock';

  @override
  String get settingsSidModel => 'Modello SID';

  @override
  String get settingsSidFilter => 'Filtro SID';

  @override
  String get settingsSidForceSecond => 'Forza un 2° SID';

  @override
  String get settingsSidSecondSubtitle => 'Brani 2SID stereo';

  @override
  String get settingsSidSecondAddr => 'Indirizzo del 2° SID';

  @override
  String get settingsSidForceThird => 'Forza un 3° SID';

  @override
  String get settingsSidThirdAddr => 'Indirizzo del 3° SID';

  @override
  String get settingsSidAutoFilter => 'Intervallo filtro 6581 automatico';

  @override
  String get settingsSidAutoFilterSubtitle =>
      'Valore consigliato in base all\'autore del brano (tabelle sidplayfp)';

  @override
  String get settingsSid6581Range => 'Intervallo filtro 6581';

  @override
  String get settingsSid6581Curve => 'Curva filtro 6581';

  @override
  String get settingsSid8580Curve => 'Curva filtro 8580';

  @override
  String get settingsSidNote =>
      'Filtro SID e curve sono applicati in tempo reale; emulazione/campionamento/clock/modello/2°-3° SID hanno effetto dal brano successivo.';

  @override
  String get settingsAudioOutput => 'Uscita audio';

  @override
  String get settingsAdplugNote =>
      'Surround: due chip OPL leggermente scordati tra loro. Applicato al brano successivo.';

  @override
  String get settingsHeSpuMain => 'Voci principali (SPU)';

  @override
  String get settingsHeSpuReverb => 'Riverbero (SPU)';

  @override
  String get settingsNsfQuality => 'Qualità (nsfplay)';

  @override
  String get settingsNsfFade => 'Dissolvenza finale';

  @override
  String get settingsNsfFadeHelp =>
      'Dissolvenza alla fine del brano quando il file non ne indica una (un .m3u o un NSFe può fissare la propria). È inclusa nella durata del brano. Disattivato = taglio netto.';

  @override
  String get settingsGmeFadeHelp =>
      'Dissolvenza alla fine del brano, quando il file non ne indica una (un NSFe, un .m3u o il tag di un SPC possono fissare la propria). Arriva dopo la durata del brano; un file senza durata suona 2:30. Disattivato = taglio netto. Applicato al prossimo brano caricato.';

  @override
  String get settingsNezFadeHelp =>
      'Dissolvenza alla fine del brano. I file HES e SGC non hanno durata: un brano dura quanto indica il catalogo, altrimenti Riproduzione → Durata predefinita, dissolvenza compresa. Disattivato = taglio netto. Applicato al prossimo brano caricato.';

  @override
  String get settingsEngineNezSubtitle => 'HES, SGC — dissolvenza finale';

  @override
  String get settingsLowpassFilter => 'Filtro passa-basso';

  @override
  String get settingsHighpassFilter => 'Filtro passa-alto';

  @override
  String get settingsRegion => 'Regione';

  @override
  String get settingsNsfRegionNtscForced => 'NTSC forzato';

  @override
  String get settingsNsfRegionPalForced => 'PAL forzato';

  @override
  String get settingsNsfRegionDendyForced => 'Dendy forzato';

  @override
  String get settingsNsfForceIrq => 'Forza IRQ';

  @override
  String get settingsNsfApu1Title => '2A03 — pulses (APU1)';

  @override
  String get settingsNsfApu2Title => '2A03 — triangle / noise / DPCM (APU2)';

  @override
  String get settingsNsfUnmuteOnReset => 'Riattiva l\'audio al reset';

  @override
  String get settingsNsfPhaseRefresh => 'Aggiorna la fase';

  @override
  String get settingsNsfPhaseRefreshSubtitle =>
      'Reimposta la fase quando viene scritto il periodo';

  @override
  String get settingsNsfNonlinearMixer => 'Missaggio non lineare';

  @override
  String get settingsNsfApu1NonlinearSubtitle =>
      'Il vero mix del 2A03 (altrimenti lineare)';

  @override
  String get settingsNsfDutySwap => 'Scambia i duty cycle';

  @override
  String get settingsNsfDutySwapSubtitle => 'Ordine dei duty 25% / 50%';

  @override
  String get settingsNsfNegateSweep => 'Sweep negativo all\'init';

  @override
  String get settingsNsfEnable4011 => 'Registro \$4011 attivo';

  @override
  String get settingsNsfEnable4011Subtitle =>
      'Uscita DAC diretta (click originali)';

  @override
  String get settingsNsfPeriodicNoise => 'Rumore periodico';

  @override
  String get settingsNsfPeriodicNoiseSubtitle =>
      'Modalità corta del generatore di rumore';

  @override
  String get settingsNsfDpcmAntiClick => 'Anti-click DPCM';

  @override
  String get settingsNsfRandomizeNoise => 'Rumore casuale all\'init';

  @override
  String get settingsNsfTriangleMute => 'Disattiva il triangle';

  @override
  String get settingsNsfTriangleMuteSubtitle =>
      'Silenzia il triangle ai periodi ultrasonici';

  @override
  String get settingsNsfRandomizeTri => 'Triangle casuale all\'init';

  @override
  String get settingsNsfDpcmReverse => 'DPCM invertito';

  @override
  String get settingsNsfN163Serial => 'Multiplexing seriale';

  @override
  String get settingsNsfN163SerialSubtitle =>
      'Il vero ronzio dell\'N163 sui brani multi-voce';

  @override
  String get settingsNsfN163PhaseReadOnly => 'Fase in sola lettura';

  @override
  String get settingsNsfN163LimitWavelength => 'Limita la lunghezza d\'onda';

  @override
  String get settingsNsfFdsCutoff => 'Taglio passa-basso';

  @override
  String get settingsNsfFds4085Reset => 'Reset \$4085';

  @override
  String get settingsNsfFdsWriteProtect => 'Protezione da scrittura';

  @override
  String get settingsNsfVrc7Patch => 'Set di patch';

  @override
  String get settingsNsfVrc7Opll => 'Modalità OPLL';

  @override
  String get settingsNsfVrc7OpllSubtitle => 'Emula un YM2413 anziché il VRC7';

  @override
  String get settingsGbsHpFilter => 'Filtro passa-alto (gbsplay)';

  @override
  String get settingsEnginePsgplaySubtitle =>
      'Atari ST / SNDH — mixaggio dei canali YM2149';

  @override
  String get settingsPsgMix => 'Mixaggio dei canali PSG';

  @override
  String get settingsPsgMixEmpiric => 'Empirico (Atari ST)';

  @override
  String get settingsPsgMixLinear => 'Lineare';

  @override
  String get settingsPsgMixStereo => 'Stereo';

  @override
  String get settingsPsgMixEmpiricHint =>
      'I tre canali mixati come su un vero Atari ST (livelli misurati): un suono granuloso, in mono.';

  @override
  String get settingsPsgMixLinearHint =>
      'Somma semplice dei tre canali: un suono più pulito, in mono.';

  @override
  String get settingsPsgMixStereoHint =>
      'Mixaggio lineare, ogni canale posizionato tra sinistra e destra.';

  @override
  String settingsPsgPanVoice(String voice) {
    return 'Canale $voice';
  }

  @override
  String get settingsPsgPanCentre => 'Centro';

  @override
  String settingsPsgPanLeft(int percent) {
    return 'Sinistra $percent %';
  }

  @override
  String settingsPsgPanRight(int percent) {
    return 'Destra $percent %';
  }

  @override
  String get settingsGbsFilterDmg => 'DMG (GB classico)';

  @override
  String get settingsGbsFilterCgb => 'CGB (GB Color)';

  @override
  String get settingsEcho => 'Eco';

  @override
  String get settingsUadePostfx => 'Post-elaborazione';

  @override
  String get settingsUadePostfxSubtitle =>
      'Attiva la catena di effetti (necessaria per tutto il resto)';

  @override
  String get settingsUadePan => 'Panoramica (separazione stereo)';

  @override
  String get settingsUadePanValue => 'Valore della panoramica';

  @override
  String get settingsUadeHeadphones => 'Cuffie';

  @override
  String get settingsUadeLed => 'LED (filtro Paula)';

  @override
  String get settingsUadeLedAuto => 'Auto (per brano)';

  @override
  String get settingsUadeLedOn => 'Forzato ON';

  @override
  String get settingsUadeLedOff => 'Forzato OFF';

  @override
  String get settingsUadeFilterType => 'Tipo di filtro';

  @override
  String get settingsUadeGain => 'Guadagno';

  @override
  String get settingsUadeGainValue => 'Valore del guadagno';

  @override
  String get settingsSoundfontLoading => 'Caricamento del catalogo…';

  @override
  String settingsSoundfontCatalogueError(String error) {
    return 'Catalogo non disponibile ($error)';
  }

  @override
  String settingsSoundfontDownloadFailed(String error) {
    return 'Download non riuscito: $error';
  }

  @override
  String get settingsSoundfontImport => 'Importa una SoundFont…';

  @override
  String get settingsSoundfontImportSubtitle =>
      'Scegli un file .sf2 su questo dispositivo';

  @override
  String get settingsSoundfontImported => 'Importata';

  @override
  String get settingsSoundfontInvalid =>
      'Questo file non è una SoundFont (.sf2)';

  @override
  String settingsSoundfontImportFailed(String error) {
    return 'Importazione non riuscita — $error';
  }

  @override
  String get settingsSoundfontDelete => 'Elimina il file';

  @override
  String get settingsCreditsHeader => 'Crediti e licenze';

  @override
  String get settingsRightsNotice =>
      'Rewamp è un lettore: non ospita alcun file e non distribuisce musica. I brani provengono da archivi di preservazione online e restano di proprietà dei rispettivi titolari dei diritti. Spetta a te verificare che ascoltarli, scaricarli e conservarli sia conforme ai diritti applicabili e alla legge del tuo paese.';

  @override
  String settingsFormatsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count formati supportati',
      one: '$count formato supportato',
    );
    return '$_temp0';
  }

  @override
  String settingsFormatsEngines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Distribuiti su $count motori di riproduzione — vedi i dettagli',
      one: 'Gestiti da $count motore di riproduzione — vedi i dettagli',
    );
    return '$_temp0';
  }

  @override
  String get settingsUadeDataTitle => 'Durate e metadati Amiga';

  @override
  String get settingsUadeDataSubtitle =>
      'audacious-uade songdb di Matti Tiainen (mvtiaine), CC BY-NC-SA 4.0.';

  @override
  String get settingsGb64Title => 'Dati e copertine C64 / SID';

  @override
  String get settingsGb64Subtitle =>
      'GameBase64 (gb64.com) — metadati e immagini dei giochi C64.';

  @override
  String get settingsFt2FontTitle => 'Font FastTracker 2';

  @override
  String get settingsFt2FontSubtitle =>
      'Lo stile FastTracker II del visualizzatore di pattern usa il font FT2 di ft2-clone di 8bitbubsy (16-bits.org).';

  @override
  String settingsLinkCopied(String url) {
    return '$url copiato';
  }

  @override
  String get settingsOpenLink => 'Apri il link';

  @override
  String get settingsEnginesHeader => 'Motori di riproduzione';

  @override
  String get settingsComponentsHeader => 'Altri componenti';

  @override
  String get settingsResetAll => 'Ripristina tutte le impostazioni';

  @override
  String get settingsResetAllSubtitle =>
      'Generali, Visualizzazione, Riproduzione, Motori — non la libreria';

  @override
  String get settingsResetAllTitle => 'Ripristinare tutte le impostazioni?';

  @override
  String get settingsResetAllBody =>
      'Generali, Visualizzazione, Riproduzione e tutti i motori torneranno ai valori predefiniti. La libreria e la cronologia non vengono toccate.';

  @override
  String get settingsRenewUserId => 'Rinnova l\'identificativo anonimo';

  @override
  String get settingsRenewUserIdTitle => 'Rinnovare l\'identificativo anonimo?';

  @override
  String get settingsRenewUserIdBody =>
      'Verrà creato un nuovo identificativo anonimo per le statistiche sul server.\n\nQuello precedente non verrà più usato. La cronologia locale e i preferiti non sono interessati.';

  @override
  String get settingsRenewUserIdFailed =>
      'Non riuscito — server irraggiungibile';

  @override
  String settingsNewUserId(String id) {
    return 'Nuovo identificativo: $id';
  }

  @override
  String settingsUserIdValue(String id) {
    return 'ID: $id';
  }

  @override
  String get settingsNoUserId => 'Nessun identificativo registrato';

  @override
  String get settingsCleanDb => 'Pulisci il database locale';

  @override
  String get settingsCleanDbSubtitle =>
      'Rimuove le voci il cui file non esiste più (download eliminati, vecchi errori)';

  @override
  String settingsOrphansRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci orfane rimosse',
      one: '$count voce orfana rimossa',
    );
    return '$_temp0';
  }

  @override
  String get settingsDbClean => 'Database locale integro — niente da rimuovere';

  @override
  String get settingsClearCache => 'Svuota la cache (artwork e metadati)';

  @override
  String get settingsClearCacheSubtitle =>
      'Rimuove le copertine in cache e i metadati recuperati (STIL, durate) — riscaricati alla prossima riproduzione';

  @override
  String settingsCacheCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cache svuotata ($count copertine)',
      one: 'Cache svuotata ($count copertina)',
    );
    return '$_temp0';
  }

  @override
  String get storageTitle => 'Archiviazione';

  @override
  String get storageSubtitle =>
      'Cosa l’app conserva su disco, con eliminazione';

  @override
  String get storageDownloads => 'Download';

  @override
  String get storageArtworkCache => 'Cache copertine';

  @override
  String get storageSoundfonts => 'SoundFont';

  @override
  String get storagePresets => 'Preset del visualizzatore';

  @override
  String get storageOpenedFiles => 'File aperti';

  @override
  String get storageOpenedEmpty =>
      'I file aperti dall’esterno (condivisione, «Apri con», selettore su mobile) vengono copiati qui.';

  @override
  String get storageInUse => 'in una playlist o nella libreria';

  @override
  String get storageDeleteAll => 'Elimina tutto';

  @override
  String get storageClear => 'Svuota';

  @override
  String get storageDeleteSelection => 'Elimina la selezione';

  @override
  String get storageSelectAll => 'Seleziona tutto';

  @override
  String get storageFilterHint => 'Filtra per nome';

  @override
  String get storageNoMatch => 'Nessun file corrisponde a questo filtro.';

  @override
  String storageSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionati',
      one: '$count selezionato',
    );
    return '$_temp0';
  }

  @override
  String storageDeleteSelectionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminare $count file?',
      one: 'Eliminare $count file?',
    );
    return '$_temp0';
  }

  @override
  String storageDeleteSelectionInUseBody(int count, int inUse) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Eliminare $count file? $inUse sono usati da una playlist o dalla libreria — quelle voci resteranno senza file.',
    );
    return '$_temp0';
  }

  @override
  String get storageDownloadsClearBody =>
      'Eliminare tutti i file scaricati e le loro righe di libreria? Preferiti e playlist mantengono le voci, ma i file andranno scaricati di nuovo.';

  @override
  String get storageSoundfontsClearBody =>
      'Eliminare tutte le SoundFont, incluse quelle importate? Quelle del catalogo si riscaricano; le importate vanno perse.';

  @override
  String get storagePresetsClearBody =>
      'Eliminare i pack di preset scaricati e i preset importati? I preset integrati restano; i pack si riscaricano, gli importati vanno persi.';

  @override
  String get storageOpenedDeleteAllTitle => 'Elimina i file aperti';

  @override
  String get storageInUseDeleteTitle => 'File in uso';

  @override
  String get storageInUseDeleteBody =>
      'Una playlist o la libreria punta ancora a questo file. Eliminandolo, quelle voci resteranno senza file.';

  @override
  String storageCategoryStat(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file — $size',
      one: '$count file — $size',
    );
    return '$_temp0';
  }

  @override
  String storageDownloadsSubtitle(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file — $size · gestito da album e brani',
      one: '$count file — $size · gestito da album e brani',
    );
    return '$_temp0';
  }

  @override
  String storageOpenedDeleteAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Eliminare $count file? Quelli usati da una playlist o dalla libreria vengono conservati.',
      one:
          'Eliminare $count file? Quelli usati da una playlist o dalla libreria vengono conservati.',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetStats => 'Ripristina le statistiche';

  @override
  String get settingsResetStatsSubtitle =>
      'Rimuove la cronologia di ascolto e i contatori di riproduzione';

  @override
  String get settingsClearStatsTitle => 'Ripristinare le statistiche?';

  @override
  String get settingsClearStatsBody =>
      'Questa azione eliminerà definitivamente:\n• tutta la cronologia di ascolto\n• i contatori di riproduzione\n\nI preferiti e la libreria non vengono interessati.';

  @override
  String get settingsStatsCleared => 'Statistiche eliminate';

  @override
  String get settingsResetDatabase => 'Ripristina il database';

  @override
  String get settingsResetDatabaseSubtitle =>
      'Elimina tutto: cronologia, preferiti, playlist, cache';

  @override
  String get settingsResetDbTitle => 'Ripristinare il database?';

  @override
  String get settingsCleanLocalTitle =>
      'Pulisci le voci locali non riproducibili';

  @override
  String get cleanStageScan => 'Analisi delle voci…';

  @override
  String get cleanStageSync => 'Sincronizzazione con il tuo account…';

  @override
  String get cleanStagePurge => 'Rimozione dall’account…';

  @override
  String get cleanStageDelete => 'Rimozione locale…';

  @override
  String get settingsCleanLocalBody =>
      'Voci della libreria che nominano un file non più presente su questo dispositivo. Vengono rimosse anche dal tuo account, quindi dagli altri dispositivi.';

  @override
  String settingsCleanLocalDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci rimosse',
      one: '$count voce rimossa',
      zero: 'Niente da pulire',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetDbBody =>
      'Questa azione eliminerà definitivamente:\n• tutta la cronologia di ascolto\n• tutti i contatori\n• tutti i preferiti\n• tutte le playlist\n• tutti i metadati in cache\n\nI file audio non vengono eliminati.';

  @override
  String get settingsDbReset => 'Database ripristinato';

  @override
  String get settingsDeleteDownloads => 'Elimina i download';

  @override
  String get settingsDeleteDownloadsSubtitle =>
      'Elimina tutti i file della cartella online (brani, artwork)';

  @override
  String get settingsCleanAll => 'Pulire il database locale e la cache';

  @override
  String get settingsCleanAllSubtitle =>
      'Rimuove le voci il cui file è sparito, le voci di libreria che puntano a file su un altro dispositivo, e svuota la cache di copertine e metadati';

  @override
  String get settingsCleanAllConfirmBody =>
      'Le voci di libreria che puntano a file su un altro dispositivo vengono rimosse anche dal tuo account, quindi dagli altri dispositivi. Copertine e metadati verranno riscaricati alla prossima riproduzione.';

  @override
  String get settingsDataAdvanced => 'Avanzate';

  @override
  String get settingsDataAdvancedSubtitle =>
      'Ogni passo della pulizia separatamente, la cache e i ripristini';

  @override
  String get settingsDataGroupDb => 'Database';

  @override
  String get settingsDataGroupCache => 'Cache';

  @override
  String get settingsDataGroupReset => 'Ripristina';

  @override
  String get settingsDeleteDownloadsTitle => 'Eliminare i download?';

  @override
  String get settingsDeleteDownloadsBody =>
      'Questa azione eliminerà definitivamente tutti i file scaricati (brani, album, artwork) dalla cartella online.\n\nLe voci nel database rimarranno ma punteranno a file che non esistono più.';

  @override
  String get settingsDownloadsDeleted => 'Download eliminati';

  @override
  String get settingsColor => 'Colore';

  @override
  String get settingsPmPresets => 'Preset';

  @override
  String get settingsPmRandomNext => 'Preset successivo casuale';

  @override
  String get settingsPmRandomNextSubtitle =>
      'Off: riproduce i preset in ordine';

  @override
  String get settingsPmLockPreset => 'Blocca il preset';

  @override
  String get settingsPmLockPresetSubtitle => 'Nessun cambio automatico';

  @override
  String get settingsPmPresetDuration => 'Tempo tra i preset';

  @override
  String get settingsPmTransitions => 'Transizioni';

  @override
  String get settingsPmBlend => 'Transizione in dissolvenza';

  @override
  String get settingsPmBlendSubtitle => 'Off: cambio di preset istantaneo';

  @override
  String get settingsPmTransitionStyle => 'Stile di transizione';

  @override
  String get settingsPmTransitionStyleSubtitle =>
      'Il motivo usato dalla dissolvenza';

  @override
  String get settingsPmTransitionRandom => 'Casuale';

  @override
  String get settingsPmHardcut => 'Hardcut';

  @override
  String get settingsPmShowPresetName =>
      'Mostra il nome del preset quando cambia';

  @override
  String get settingsPmHardcutSubtitle =>
      'Cambio di preset sincronizzato sui beat';

  @override
  String get settingsPmHardcutTime => 'Hardcut: tempo minimo';

  @override
  String get settingsPmHardcutSensitivity => 'Hardcut: sensibilità';

  @override
  String get settingsPmRendering => 'Rendering';

  @override
  String get settingsPmQuality => 'Qualità';

  @override
  String get settingsPmQualitySubtitle =>
      'Risoluzione di rendering (Max = risoluzione nativa)';

  @override
  String get settingsPmBeatSensitivity => 'Sensibilità ai beat';

  @override
  String get settingsPmAspectRatio => 'Rispetta le proporzioni';

  @override
  String get settingsPmAspectRatioSubtitle =>
      'Per gli shader che lo supportano';

  @override
  String get settingsPmPermissive => 'Modalità permissiva';

  @override
  String get settingsPmPermissiveSubtitle =>
      'Carica i file .milk con errori di script';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountSubtitle => 'Salva e sincronizza la tua libreria';

  @override
  String get accountAnonymous => 'Account anonimo';

  @override
  String get accountAnonymousExplain =>
      'I tuoi preferiti e la cronologia sono salvati sul server, ma solo questo dispositivo può raggiungerli. Aggiungi un indirizzo e-mail per ritrovarli altrove.';

  @override
  String get accountEmailAttached =>
      'Indirizzo confermato — questo account può essere ripristinato';

  @override
  String get accountEmailPending => 'Indirizzo non ancora confermato';

  @override
  String get accountInsecureStorage =>
      'L\'archivio sicuro di questo dispositivo non è disponibile: l\'identificatore dell\'account è salvato in chiaro.';

  @override
  String get accountSaveCta => 'Salva il mio account';

  @override
  String get accountStatSongs => 'Brani preferiti';

  @override
  String get accountStatAlbums => 'Album preferiti';

  @override
  String get accountStatPlays => 'Ascolti';

  @override
  String get accountCreatedLabel => 'Creato';

  @override
  String get accountSignOut => 'Disconnetti';

  @override
  String get accountRevoke => 'Disconnetti ovunque';

  @override
  String get accountRevokeSubtitle => 'Disconnette tutti gli altri dispositivi';

  @override
  String get accountRevokeBody =>
      'Tutti gli altri dispositivi vengono disconnessi. Questo resta connesso.';

  @override
  String get accountRevokeDone => 'Altri dispositivi disconnessi';

  @override
  String get accountDelete => 'Elimina il mio account';

  @override
  String get accountDeleteSubtitle =>
      'Cancella l\'account e i suoi dati sul server. Irreversibile.';

  @override
  String accountDeleteBody(int items, int lists) {
    return '$items preferiti e $lists playlist saranno eliminati dal server. L\'operazione è irreversibile.';
  }

  @override
  String get accountDeleteKeepsLocal =>
      'I tuoi download e la libreria di questo dispositivo non sono toccati.';

  @override
  String get accountDeleteDone => 'Account eliminato';

  @override
  String get accountSignOutSubtitle =>
      'Questo dispositivo riparte da un account nuovo e vuoto';

  @override
  String get accountSignOutTitle => 'Disconnettersi?';

  @override
  String accountSignOutBody(String email) {
    return 'Potrai tornare a questo account con un codice inviato a $email.';
  }

  @override
  String get accountSignedOut => 'Disconnesso';

  @override
  String get accountNoSignOut => 'Disconnessione non disponibile';

  @override
  String get accountNoSignOutSubtitle =>
      'Senza un indirizzo e-mail questo account andrebbe perso per sempre.';

  @override
  String get accountDetach => 'Scollega l\'indirizzo';

  @override
  String get accountDetachSubtitle =>
      'L\'account torna anonimo, nessun dato viene eliminato';

  @override
  String get accountDetachBody =>
      'Senza indirizzo, questo account non potrà più essere recuperato da un altro dispositivo.';

  @override
  String get accountDetachDone => 'Indirizzo scollegato';

  @override
  String get accountOffline => 'Account non disponibile offline';

  @override
  String get accountEmailTitle => 'Indirizzo e-mail';

  @override
  String get accountEmailExplain =>
      'Ti inviamo un codice di 6 cifre per confermare l\'indirizzo. Serve solo a recuperare il tuo account.';

  @override
  String get accountEmailLabel => 'Indirizzo e-mail';

  @override
  String get accountCodeTitle => 'Codice di conferma';

  @override
  String accountCodeExplain(String email) {
    return 'Codice inviato a $email. È valido per 10 minuti.';
  }

  @override
  String get accountCodeLabel => 'Codice di 6 cifre';

  @override
  String get accountSendCode => 'Invia il codice';

  @override
  String get accountVerify => 'Conferma';

  @override
  String get accountResend => 'Invia di nuovo il codice';

  @override
  String accountResendIn(int n) {
    return 'Nuovo invio tra $n s';
  }

  @override
  String get accountCheckSpam =>
      'L\'e-mail può metterci un minuto — controlla anche la posta indesiderata.';

  @override
  String get accountErrorInvalidEmail => 'Indirizzo non valido';

  @override
  String get accountErrorTooMany =>
      'Troppe richieste, riprova tra qualche minuto';

  @override
  String get accountErrorInvalidCode => 'Codice errato o scaduto';

  @override
  String get accountErrorCodeLength => 'Il codice ha 6 cifre';

  @override
  String get albumOfflinePartial =>
      'Offline — ecco ciò che è già su questo dispositivo';

  @override
  String get accountErrorNetwork => 'Connessione non riuscita, riprova';

  @override
  String get accountMergeTitle => 'Unire questa libreria?';

  @override
  String accountMergeBody(String email) {
    return 'I preferiti e la cronologia di questo dispositivo verranno aggiunti all\'account $email. L\'operazione è definitiva.';
  }

  @override
  String get accountMergeConfirm => 'Unisci';

  @override
  String get accountCarryLocal => 'Mantenere i preferiti di questo dispositivo';

  @override
  String accountCarryLocalOn(int n) {
    return 'I $n preferiti e le playlist di questo dispositivo vengono aggiunti all\'account.';
  }

  @override
  String get accountCarryLocalOff =>
      'Vengono eliminati da questo dispositivo e sostituiti da quelli dell\'account. I file scaricati restano.';

  @override
  String get accountDropLocalTitle => 'Eliminare i dati di questo dispositivo?';

  @override
  String get accountCreatedOk => 'Account salvato, la tua libreria è al sicuro';

  @override
  String get accountMergedOk =>
      'Connesso — i tuoi preferiti locali sono stati aggiunti';

  @override
  String get accountSignedInOk => 'Connesso';

  @override
  String get playlistEntryMissing => 'File assente da questo dispositivo';

  @override
  String get playlistEntryMissingRestorable =>
      'File assente — si può riscaricare';

  @override
  String playlistMissingCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n mancanti',
      one: '$n mancante',
    );
    return '$_temp0';
  }

  @override
  String get playlistBackupToAccount => 'Salva nel mio account';

  @override
  String get playlistBackupSubtitle =>
      'Conserva questa playlist anche dopo una reinstallazione';

  @override
  String get playlistBackupUpdate => 'Aggiorna la copia';

  @override
  String get playlistBackupUpdateSubtitle =>
      'Sostituisce la copia dell\'account con questa versione';

  @override
  String get playlistBackupStop => 'Non salvare più';

  @override
  String get playlistBackupStopped => 'Copia rimossa';

  @override
  String get playlistBackupDone => 'Playlist salvata';

  @override
  String get playlistBackupFailed => 'Salvataggio non riuscito';

  @override
  String get playlistBackupNoAccount => 'Nessun account su questo dispositivo';

  @override
  String get playlistSyncTooltip => 'Sincronizza con il mio account';

  @override
  String get playlistSyncRunning => 'Sincronizzazione…';

  @override
  String get playlistSyncDone => 'Playlist sincronizzate';

  @override
  String get playlistSyncPartial => 'Alcune playlist non sono state salvate';

  @override
  String get playlistFetchMissing => 'Scarica i brani mancanti';

  @override
  String get playlistFetchDone => 'Brani mancanti scaricati';

  @override
  String get playlistFetchPartial => 'Alcuni brani non sono stati scaricati';

  @override
  String get playlistEntryFetchFailed => 'Impossibile scaricare questo brano';

  @override
  String get accountStatPlaylists => 'Playlist';

  @override
  String get accountSyncNow => 'Sincronizza ora';

  @override
  String get accountSyncAuto => 'Avviene da sola in background';

  @override
  String get accountSyncAnonymous =>
      'Salvato sul server. Aggiungi un\'email per sincronizzare un altro dispositivo.';

  @override
  String get accountSyncPending => 'Modifiche in attesa di invio';

  @override
  String accountSyncLast(String when) {
    return 'Ultima sincronizzazione: $when';
  }

  @override
  String get accountSyncDone => 'Sincronizzazione completata';

  @override
  String get accountSyncFailed =>
      'Sincronizzazione non riuscita, verrà ritentata';

  @override
  String get podiumFirst => '1º';

  @override
  String get podiumSecond => '2º';

  @override
  String get podiumThird => '3º';

  @override
  String podiumMusicOf(String production, String place, String compo) {
    return 'musica di $production, $place — $compo';
  }

  @override
  String podiumContains(String place, String compo) {
    return 'contiene il $place di $compo';
  }

  @override
  String get podiumBrowserTitle => 'Podi';

  @override
  String get podiumHubBias =>
      'Ogni brano conta una volta, per il suo miglior piazzamento.';

  @override
  String get podiumRecentWinners => 'Vincitori recenti';

  @override
  String get podiumRecentWinnersSubtitle =>
      'Ori degli ultimi due anni, compo più recenti prima';

  @override
  String get podiumViaSelf => 'Compo musicali';

  @override
  String get podiumViaSelfSubtitle => 'Il brano stesso ha gareggiato';

  @override
  String get podiumViaProduction => 'Colonne sonore di demo';

  @override
  String get podiumViaProductionSubtitle =>
      'La demo o il gioco che musica si è piazzato';

  @override
  String get podiumByKind => 'Per tipo di compo';

  @override
  String get podiumByEra => 'Per epoca';

  @override
  String get podiumByParty => 'Per party';

  @override
  String get podiumByPartySubtitle => 'Serie di party ordinate per medaglie';

  @override
  String get podiumTopArtists => 'Artisti più premiati';

  @override
  String get podiumAll => 'Tutti i podi';

  @override
  String get podiumAllSubtitle => 'Compo più recenti prima, poi per posizione';

  @override
  String get podiumChipVia => 'Natura';

  @override
  String get podiumChipKind => 'Tipo di compo';

  @override
  String get podiumChipSeries => 'Party';

  @override
  String get podiumChipEra => 'Epoca';

  @override
  String get compoKindTracked => 'Tracked';

  @override
  String get compoKindChip => 'Chip';

  @override
  String get compoKindStreaming => 'Streaming';

  @override
  String get compoKindExecutable => 'Eseguibile';

  @override
  String get compoKindOldskool => 'Oldskool';

  @override
  String get compoKindCombined => 'Combinata';

  @override
  String get compoKindSoundtrack => 'Colonna sonora';

  @override
  String get compoKindTrackedHint => 'Moduli tracker: MOD, XM, IT…';

  @override
  String get compoKindChipHint => 'Musica chip: SID, AY, NES, Game Boy…';

  @override
  String get compoKindStreamingHint => 'Audio in streaming: MP3, OGG, WAV…';

  @override
  String get compoKindExecutableHint =>
      'Musica generata da un programma minuscolo';

  @override
  String get compoKindOldskoolHint =>
      'Hardware d\'epoca o tracked, senza streaming';

  @override
  String get compoKindCombinedHint => 'Compo senza restrizioni di formato';

  @override
  String get compoKindSoundtrackHint =>
      'Musica di una demo o di un gioco piazzato';

  @override
  String podiumDecadeLabel(String decade) {
    return 'Anni $decade';
  }

  @override
  String get podiumSortPodium => 'Compo più recenti prima';

  @override
  String get competitionEmpty => 'Questa competizione non ha voci';

  @override
  String get competitionEntryNoMusic =>
      'Nessuna musica in catalogo per questa voce';

  @override
  String competitionEntryTunes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n brani',
      one: '$n brano',
    );
    return '$_temp0';
  }

  @override
  String get onboardingSkip => 'Salta';

  @override
  String get onboardingNext => 'Avanti';

  @override
  String get onboardingStart => 'Iniziamo';

  @override
  String get onboardingWelcomeTitle => 'Benvenuto in Rewamp';

  @override
  String get onboardingWelcomeBody =>
      'Un lettore di chiptune, moduli tracker e musica dei videogiochi — Amiga, Atari, C64, console, arcade e PC. Ascolta dai grandi archivi online o apri i tuoi file.';

  @override
  String onboardingVersion(String version, String build) {
    return 'Versione $version (build $build)';
  }

  @override
  String get onboardingExploreTitle => 'Esplora';

  @override
  String get onboardingExploreBody =>
      'Sfoglia e cerca decine di migliaia di chiptune e moduli dai grandi archivi online, per artista, album, piattaforma o party. Tocca per ascoltare, scarica per conservare.';

  @override
  String get onboardingLibraryTitle => 'La tua libreria';

  @override
  String get onboardingLibraryBody =>
      'Salva ciò che ti piace, crea playlist e organizzale in cartelle. Ciò che scarichi si ascolta offline e la libreria ti segue tra i dispositivi una volta effettuato l\'accesso.';

  @override
  String get onboardingPlayerTitle => 'Il player';

  @override
  String get onboardingPlayerBody =>
      'Scorri per cambiare brano e apri i visualizzatori: oscilloscopio, canali, note scorrevoli, griglia tracker. I file multi-traccia mostrano i sottobrani e ogni voce si può silenziare da sola.';

  @override
  String get onboardingReplayTitle => 'Presentazione';

  @override
  String get onboardingReplaySubtitle =>
      'Rivedi la presentazione e il tour delle funzioni';

  @override
  String get settingsPatternTitle => 'Pattern';

  @override
  String get settingsPatternSubtitle =>
      'Griglia tracker: colori, colonne, scorrimento';

  @override
  String get patternOpaqueBg => 'Sfondo opaco';

  @override
  String get patternOpaqueBgSubtitle =>
      'Nasconde la copertina dietro la griglia';

  @override
  String get commonSave => 'Salva';

  @override
  String get commonImport => 'Importa';

  @override
  String get accountDisplayName => 'Nome pubblico';

  @override
  String get accountDisplayNameNotSet =>
      'Non impostato — serve per pubblicare una playlist';

  @override
  String get accountDisplayNameHint =>
      'Il nome con cui vuoi essere accreditato.';

  @override
  String get accountDisplayNameChangeWarning =>
      'Cambiarlo rimanda in revisione tutte le playlist che hai pubblicato.';

  @override
  String get accountDisplayNameTaken =>
      'Questo nome è già preso. Scegline un altro.';

  @override
  String get accountDisplayNameLength => 'Tra 2 e 40 caratteri.';

  @override
  String get accountDisplayNameSaved => 'Nome pubblico salvato';

  @override
  String accountDisplayNameBackInReview(int n) {
    return 'Playlist rimandate in revisione: $n';
  }

  @override
  String get playlistPublish => 'Rendi pubblica';

  @override
  String get playlistPublishSubtitle =>
      'Chiedi la pubblicazione (previa revisione)';

  @override
  String get playlistPublishTitle => 'Pubblicare questa playlist?';

  @override
  String get playlistPublishBody =>
      'Sarà visibile a tutti una volta approvata, accreditata al tuo nome pubblico. La copertina viene dai suoi brani.';

  @override
  String get playlistPublishCta => 'Chiedi';

  @override
  String get playlistPublishSubmitted => 'Inviata in revisione';

  @override
  String get playlistPublishPending => 'In attesa di approvazione';

  @override
  String get playlistPublishApproved => 'Pubblica';

  @override
  String playlistPublishRejected(String reason) {
    return 'Rifiutata: $reason';
  }

  @override
  String get playlistPublishRejectedShort => 'Rifiutata';

  @override
  String get playlistPublishNeedName =>
      'Scegli il nome con cui vuoi essere accreditato';

  @override
  String get playlistPublishNeedTracks =>
      'Servono almeno 5 brani per pubblicare';

  @override
  String get playlistPublishHasLocal =>
      'I file del tuo dispositivo non si possono pubblicare — gli altri non possono ascoltarli';

  @override
  String get playlistPublishTooManyPending =>
      'Hai già 3 playlist in attesa di approvazione';

  @override
  String get playlistPublishRefused =>
      'Pubblicazione rifiutata: controlla i brani e le richieste in sospeso';

  @override
  String get playlistPublishFailed => 'Pubblicazione non riuscita';

  @override
  String get playlistPublishWithdrawn => 'La playlist è di nuovo privata';

  @override
  String get playlistUnpublish => 'Rendi privata';

  @override
  String get playlistUnpublishSubtitle => 'La toglie dalle playlist pubbliche';

  @override
  String get playlistRenamePublishedTitle =>
      'Rinominare una playlist pubblicata?';

  @override
  String get playlistRenamePublishedBody =>
      'Ciò che viene revisionato è il nome: rinominarla la rimanda in revisione e nel frattempo la toglie dal pubblico. Aggiungere o riordinare brani, no.';

  @override
  String playlistByAuthor(String author) {
    return 'di $author';
  }

  @override
  String get settingsSpectrumMode => 'Modalità spettro';

  @override
  String get settingsSpectrumModeStandard => 'Standard';

  @override
  String get settingsSpectrumModeColored => 'Colorato';

  @override
  String get settingsSpectrumModeBeam => 'Fascio';

  @override
  String get settingsSpectrumModeLine => 'Linea';

  @override
  String get settingsSpectrumModeRing => 'Anello';

  @override
  String get settingsPianoMode => 'Aspetto del piano';

  @override
  String get settingsPianoModeRoll => 'Tastiere';

  @override
  String get settingsPianoModeFalling => 'Note in caduta';

  @override
  String get settingsPianoColor => 'Colori';

  @override
  String get settingsPianoColorVoice => 'Per voce';

  @override
  String get settingsPianoColorInstrument => 'Per strumento';

  @override
  String get settingsPianoGlow => 'Bagliore sui tasti premuti';

  @override
  String get settingsPianoLighting => 'Luce e ombre sui tasti';

  @override
  String get settingsPianoVoiceNames => 'Nomi delle voci';

  @override
  String get featuredAdditionsHeader => 'Novità nel catalogo';

  @override
  String get featuredAdditionsCard => 'Appena aggiunto';

  @override
  String get featuredAdditionsPlaylist => 'I brani appena aggiunti';

  @override
  String get releaseNotesTitle => 'Novità';

  @override
  String get releaseNotesDataReset =>
      'I dati locali sono stati azzerati per questa versione. Libreria e playlist si ricostruiscono dall\'account; i download sono da rifare.';

  @override
  String get releaseNotesDismiss => 'Continua';

  @override
  String get pmManagePresets => 'Gestisci i preset';

  @override
  String get pmPickTooltip => 'Scegli un preset';

  @override
  String get pmPickFilter => 'Filtra i preset';

  @override
  String get pmSourceTooltip => 'Origine dei preset';

  @override
  String get pmAddToPlaylistTooltip => 'Aggiungi il preset a una playlist';

  @override
  String pmSlowPresetDropped(String name) {
    return '«$name» è troppo pesante per questo dispositivo ed è stato messo da parte.';
  }

  @override
  String get pmSlowDeviceTitle => 'Questo dispositivo è troppo lento';

  @override
  String get pmSlowDeviceOff =>
      'Il visualizzatore è stato disattivato: questo dispositivo non regge i preset Milkdrop.';

  @override
  String settingsPmSlowPresets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preset messi da parte',
      one: '$count preset messo da parte',
    );
    return '$_temp0';
  }

  @override
  String get settingsPmSlowPresetsSubtitle =>
      'Troppo lenti su questo dispositivo. La riproduzione li salta.';

  @override
  String get settingsPmSlowPresetsRestore => 'Ripristina';

  @override
  String get pmSourceBundled => 'Preset integrati';

  @override
  String get pmSourceImports => 'Le mie importazioni';

  @override
  String get pmSourceAll => 'Tutti i preset';

  @override
  String pmPresetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preset',
      one: '$count preset',
    );
    return '$_temp0';
  }

  @override
  String get pmNewPlaylist => 'Nuova playlist…';

  @override
  String get pmPlaylistName => 'Nome della playlist';

  @override
  String get pmAddedToPlaylist => 'Aggiunto alla playlist';

  @override
  String get pmAlreadyInPlaylist => 'Già in questa playlist';

  @override
  String get pmTabPacks => 'Pack';

  @override
  String get pmTabBrowse => 'Sfoglia';

  @override
  String get pmTabPlaylists => 'Playlist';

  @override
  String get pmTabPopular => 'Popolari';

  @override
  String get pmTabSetAside => 'Messi da parte';

  @override
  String get pmSetAsideEmpty =>
      'Niente da parte. Qui finiscono i preset che fanno scendere questo dispositivo sotto i 6 fps.';

  @override
  String get pmSetAsideRestoreAll => 'Ripristina tutto';

  @override
  String get pmInstall => 'Installa';

  @override
  String get pmInstallQueued => 'Installazione in coda';

  @override
  String get pmUninstall => 'Disinstalla';

  @override
  String get pmUninstalled => 'Pack rimosso';

  @override
  String get pmUse => 'Usa';

  @override
  String get pmDefaultPackBanner => 'Pack iniziale consigliato';

  @override
  String pmLicense(String license) {
    return 'Licenza: $license';
  }

  @override
  String get pmPacksOffline => 'Server non raggiungibile';

  @override
  String get pmSearchPresets => 'Cerca preset…';

  @override
  String get pmPlayNow => 'Riproduci ora';

  @override
  String get pmDownloadAction => 'Scarica';

  @override
  String get pmDownloaded => 'Preset scaricato';

  @override
  String get pmDownloadFailed => 'Download non riuscito';

  @override
  String pmPreviewing(String name) {
    return 'In riproduzione: $name';
  }

  @override
  String get pmLocalSection => 'Le mie playlist';

  @override
  String get pmCuratedSection => 'Playlist Rewamp';

  @override
  String get pmImportPlaylist => 'Scarica e usa';

  @override
  String get pmPlaylistImported => 'Playlist pronta';

  @override
  String get pmImportFiles => 'Importa file…';

  @override
  String pmImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preset importati',
      one: '$count preset importato',
      zero: 'Nessun preset importato',
    );
    return '$_temp0';
  }

  @override
  String get pmPresetsImported => 'Preset aggiunti alla libreria projectM';

  @override
  String get pmNoPlaylists => 'Ancora nessuna playlist di preset';

  @override
  String get pmSourceApplied => 'Origine dei preset applicata';

  @override
  String get pmPlaylistEmpty => 'Questa playlist è vuota';

  @override
  String get pmDays7 => '7 giorni';

  @override
  String get pmDays30 => '30 giorni';

  @override
  String get pmDays365 => '1 anno';

  @override
  String pmUsesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count riproduzioni',
      one: '$count riproduzione',
    );
    return '$_temp0';
  }

  @override
  String get pmInstallFailed => 'Installazione non riuscita';

  @override
  String get pmSingleDownloads => 'Download singoli';

  @override
  String pmAvailableIn(String pack) {
    return 'Disponibile in $pack';
  }

  @override
  String get pmCleanUp => 'Pulisci';

  @override
  String pmCleanedUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preset eliminati',
      one: '$count preset eliminato',
      zero: 'Niente da pulire',
    );
    return '$_temp0';
  }

  @override
  String get pmLockAction => 'Blocca questo preset';

  @override
  String get pmUnlockAction => 'Sblocca il preset';

  @override
  String get pmOrderRandom => 'Preset casuali';

  @override
  String get pmOrderSequential => 'Preset in ordine';

  @override
  String get pmUpdateAvailable => 'Aggiornamento disponibile';

  @override
  String get pmUpdate => 'Aggiorna';

  @override
  String get pmSelectAll => 'Seleziona tutto';

  @override
  String get pmSelectNone => 'Deseleziona tutto';

  @override
  String pmSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionati',
      one: '$count selezionato',
      zero: 'Nessuna selezione',
    );
    return '$_temp0';
  }

  @override
  String get pmUnusedTextures => 'Texture inutilizzate';

  @override
  String pmTexturesFreed(String size) {
    return '$size liberati';
  }

  @override
  String pmTexturesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count texture',
      one: '$count texture',
    );
    return '$_temp0';
  }

  @override
  String get browseCharts => 'Classifiche';

  @override
  String get chartsGlobal => 'Globale';

  @override
  String get chartsByCollection => 'Per collezione';

  @override
  String get chartsTopSongs => 'Top brani';

  @override
  String get chartsTopAlbums => 'Top album';

  @override
  String get chartsRewampSection => 'Top rewamp';

  @override
  String get chartsPublishedSection => 'Classifiche pubblicate';

  @override
  String chartsUpdated(String date) {
    return 'Aggiornato il $date';
  }

  @override
  String get chartsSource => 'Fonte';

  @override
  String get settingsMidiSynth => 'Sintetizzatore MIDI';

  @override
  String get settingsMidiSynthAuto =>
      'Automatico (MT-32 quando il file lo richiede)';

  @override
  String get settingsMidiSynthSoundfont => 'SoundFont (FluidLite)';

  @override
  String get settingsMidiSynthMt32 => 'Roland MT-32 (emulazione)';

  @override
  String get settingsMt32Section => 'Emulazione Roland MT-32';

  @override
  String get settingsMt32RomsTitle => 'ROM MT-32';

  @override
  String get settingsMt32RomsMissing =>
      'Nessun set di ROM utilizzabile: importa le ROM di controllo e PCM di un MT-32 o CM-32L';

  @override
  String settingsMt32RomsActive(String set) {
    return 'Set attivo: $set';
  }

  @override
  String get settingsMt32Import => 'Importa file ROM…';

  @override
  String get settingsMt32ImportSubtitle =>
      'ROM di controllo + ROM PCM (.rom/.bin); metà MAME accettate. Le ROM non sono distribuite con l\'app.';

  @override
  String settingsMt32ImportRejected(String name) {
    return '$name non è una ROM MT-32 / CM-32L conosciuta';
  }

  @override
  String settingsMt32ImportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file ROM importati',
      one: '$count file ROM importato',
    );
    return '$_temp0';
  }

  @override
  String get settingsMt32Model => 'Modello';

  @override
  String get settingsMt32ModelAuto => 'Automatico (CM-32L se disponibile)';

  @override
  String get settingsMt32Reverb => 'Riverbero';

  @override
  String get engineDescMt32 =>
      'Emulazione Roland MT-32 / CM-32L per MIDI (.mid/.midi/.kar/.rmi)';

  @override
  String get miniWindowEnter => 'Mini lettore';

  @override
  String get miniWindowExit => 'Torna alla finestra principale';

  @override
  String get miniWindowIdle => 'Niente in riproduzione';

  @override
  String get settingsAlwaysOnTopTitle => 'Sempre in primo piano';

  @override
  String get settingsAlwaysOnTopSubtitle =>
      'Mantiene la finestra sopra le altre — finestra principale e mini lettore';

  @override
  String get windowAlwaysOnTopOn => 'Sempre in primo piano: attivo';

  @override
  String get miniWindowCoverFill => 'Ingrandisci la copertina per riempire';

  @override
  String get miniWindowCoverFit => 'Mostra la copertina intera';

  @override
  String get libraryFileMissing => 'File mancante';

  @override
  String get settingsPlayStartSection => 'Avvio della riproduzione';

  @override
  String get settingsPlayStartInApp => 'Toccare un brano nell\'app';

  @override
  String get settingsPlayStartInAppHint =>
      'Una pressione prolungata (clic destro) offre sempre la scelta.';

  @override
  String get settingsPlayStartExternal => 'File aperto dal sistema';

  @override
  String get settingsPlayStartExternalHint =>
      'Doppio clic, «Apri con», trascinamento sull\'icona dell\'app.';

  @override
  String get settingsPlayStartAsk => 'Chiedi';

  @override
  String get settingsLaunchWindow => 'All\'avvio';

  @override
  String get settingsLaunchWindowNormal => 'Finestra normale';

  @override
  String get settingsLaunchWindowMini => 'Mini lettore';

  @override
  String get settingsLaunchWindowLast => 'Come alla chiusura';

  @override
  String get miniWindowQuit => 'Esci da Rewamp';

  @override
  String get miniWindowCompact => 'Mini lettore compatto';

  @override
  String get settingsMidiSynthOpl3 => 'OPL3 FM (AdLib / Sound Blaster)';

  @override
  String get settingsMidiSynthOpn2 => 'OPN2 FM (Mega Drive / Genesis)';

  @override
  String get settingsEngineAdlmidiSubtitle =>
      'MIDI e musica dei giochi DOS su un chip OPL3 emulato';

  @override
  String get settingsEngineOpnmidiSubtitle =>
      'MIDI su un chip OPN2 / OPNA emulato (Mega Drive, PC-98)';

  @override
  String get settingsAdlBank => 'Banco di strumenti';

  @override
  String get settingsAdlEmulator => 'Emulatore';

  @override
  String get settingsAdlChips => 'Chip emulati';

  @override
  String get settingsAdlVolumeModel => 'Modello di volume';

  @override
  String get settingsAdlVolumeGeneric => 'Generico';

  @override
  String get settingsAdlSoftPan => 'Panning morbido';

  @override
  String get engineDescAdlmidi =>
      'MIDI, XMI, MUS DMX, HMI/HMP su un chip OPL3 emulato (AdLib / Sound Blaster)';

  @override
  String get engineDescOpnmidi =>
      'MIDI su un chip OPN2 (Mega Drive) o OPNA (PC-98) emulato';

  @override
  String get fmBanksBuiltIn => 'Integrati';

  @override
  String get fmBanksImported => 'Importati';

  @override
  String get fmBanksFilterHint => 'Filtra per nome';

  @override
  String get fmBanksNoMatch => 'Nessun banco corrisponde';

  @override
  String get fmBanksImportedEmpty =>
      'Nessun banco importato. Trascina un file .wopl o .wopn sulla finestra, aprilo con Rewamp o importalo qui.';

  @override
  String fmBankImported(String name, String engine) {
    return 'Banco «$name» importato e selezionato per $engine';
  }

  @override
  String fmBankImportInvalid(String name) {
    return '«$name» non è un banco WOPL o WOPN';
  }

  @override
  String fmBankDeleteConfirm(String name) {
    return 'Eliminare il banco «$name»?';
  }

  @override
  String get fmBanksImportTile => 'Importa banchi…';

  @override
  String fmBanksImportSubtitle(String ext) {
    return 'File $ext (dagli editor di banchi o dalle raccolte di Wohlstand). Decide l\'intestazione del file; i banchi importati si rimuovono dall\'elenco dei banchi.';
  }

  @override
  String get fmEmuAccuracyVeryHigh => 'Molto fedele';

  @override
  String get fmEmuAccuracyGood => 'Fedele';

  @override
  String get fmEmuAccuracyApproximate => 'Approssimativo';

  @override
  String get fmEmuCpuLight => 'Veloce';

  @override
  String get fmEmuCpuMedium => 'CPU moderata';

  @override
  String get fmEmuCpuHeavy => 'Pesante per la CPU';

  @override
  String settingsDefaultFor(String format) {
    return 'Lettore predefinito per $format';
  }

  @override
  String get settingsDefaultForActive =>
      'Questo motore riproduce questo formato';

  @override
  String settingsDefaultForSet(String section) {
    return 'Tocca per riprodurre questo formato con questo motore — tutte le scelte sono anche in «$section»';
  }

  @override
  String get settingsDecoderDosMidi => 'MIDI dei giochi DOS (XMI, MUS, HMI…)';

  @override
  String get playWithTitle => 'Riproduci con…';

  @override
  String playWithAuto(String engine) {
    return 'Automatico ($engine)';
  }

  @override
  String get playWithPlayingNow => 'In riproduzione';

  @override
  String get playWithRemember => 'Ricorda questa scelta';

  @override
  String get playWithRememberOn =>
      'Ogni volta che questo file (o l\'album) viene riprodotto';

  @override
  String get playWithRememberOff => 'Solo per questa riproduzione';

  @override
  String get playWithScopeFile => 'Questo file';

  @override
  String get playWithScopeAlbum => 'Tutto l\'album';

  @override
  String get playWithApply => 'Riproduci';

  @override
  String playWithCurrent(String engine) {
    return 'Motore: $engine';
  }

  @override
  String get settingsForgetPlayWith =>
      'Dimentica le scelte di «Riproduci con…»';

  @override
  String settingsForgetPlayWithSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scelte memorizzate',
      one: '$count scelta memorizzata',
      zero: 'Nessuna scelta memorizzata',
    );
    return '$_temp0';
  }

  @override
  String get settingsForgetPlayWithBody =>
      'Tutto ciò che è memorizzato per un file o un album (motore, banco, SoundFont, modello) viene dimenticato: tornano a suonare con le impostazioni predefinite.';

  @override
  String get playWithBank => 'Banco di strumenti';

  @override
  String playWithBankDefault(String name) {
    return 'Banco delle impostazioni ($name)';
  }

  @override
  String get fmBankInUseTitle => 'Banco in uso';

  @override
  String fmBankInUseIntro(String name) {
    return '«$name» è scelto per:';
  }

  @override
  String fmBankInUseFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '$count file',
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
      'Torneranno a suonare con il banco delle impostazioni del motore. Eliminare comunque?';

  @override
  String playWithSoundfontDefault(String name) {
    return 'SoundFont delle impostazioni ($name)';
  }

  @override
  String playWithMt32Default(String model) {
    return 'Impostazione: $model';
  }

  @override
  String get playWithOptionSetting => 'Impostazione';

  @override
  String get soundfontInUseTitle => 'SoundFont in uso';

  @override
  String get soundfontInUseOutro =>
      'Torneranno a suonare con la SoundFont delle impostazioni. Eliminare comunque?';

  @override
  String get playWithTitleAlbum => 'Riproduci l\'album con…';

  @override
  String get playWithSave => 'Salva';

  @override
  String get shortcutsTitle => 'Scorciatoie da tastiera';

  @override
  String get shortcutsSubtitle =>
      'Tasti di riproduzione, visualizzatore e finestra';

  @override
  String get shortcutsHint =>
      'I tasti singoli vengono ignorati quando un campo di testo ha il focus. I tasti del visualizzatore agiscono solo quando è visibile.';

  @override
  String get shortcutsGroupTransport => 'Riproduzione';

  @override
  String get shortcutsGroupVisualizer => 'Visualizzatore';

  @override
  String get shortcutsGroupWindow => 'Finestra e navigazione';

  @override
  String get shortcutsKeySpace => 'Spazio';

  @override
  String get shortcutsKeyEscape => 'Esc';

  @override
  String get shortcutPlayPause => 'Riproduci / pausa';

  @override
  String get shortcutPrevTrack => 'Brano precedente';

  @override
  String get shortcutNextTrack => 'Brano successivo';

  @override
  String get shortcutSeekBack10 => 'Indietro di 10 secondi';

  @override
  String get shortcutSeekForward10 => 'Avanti di 10 secondi';

  @override
  String get shortcutSeekBack60 => 'Indietro di 1 minuto';

  @override
  String get shortcutSeekForward60 => 'Avanti di 1 minuto';

  @override
  String get shortcutSeekPercent => 'Vai allo 0 %…90 % del brano';

  @override
  String get shortcutRepeat => 'Modalità di ripetizione';

  @override
  String get shortcutShuffle => 'Casuale';

  @override
  String get shortcutFavorite => 'Preferito';

  @override
  String get shortcutSpeedDown => 'Più lento';

  @override
  String get shortcutSpeedUp => 'Più veloce';

  @override
  String get shortcutSpeedReset => 'Velocità normale';

  @override
  String get shortcutVizNext => 'Visualizzatore successivo';

  @override
  String get shortcutVizPrev => 'Visualizzatore precedente';

  @override
  String get shortcutVizControls => 'Mostra i controlli del visualizzatore';

  @override
  String get shortcutPmNext => 'projectM: preset successivo';

  @override
  String get shortcutPmPrev => 'projectM: preset precedente';

  @override
  String get shortcutPmLock => 'projectM: blocca il preset';

  @override
  String get shortcutPmRandom => 'projectM: ordine casuale';

  @override
  String get shortcutPmPicker => 'projectM: elenco dei preset';

  @override
  String get shortcutMiniWindow => 'Mini player';

  @override
  String get shortcutMiniViz => 'Mini player con visualizzatore';

  @override
  String get shortcutAlwaysOnTop => 'Sempre in primo piano';

  @override
  String get shortcutPlayer => 'Apri / chiudi il lettore';

  @override
  String get shortcutEscape => 'Chiudi il pannello in alto';

  @override
  String get shortcutQueue => 'Pannello della coda';

  @override
  String get shortcutSearch => 'Cerca';

  @override
  String get shortcutTabs => 'Schede, nell\'ordine della barra laterale';

  @override
  String get shortcutOpenFiles => 'Apri file…';

  @override
  String get shortcutLinkFolder => 'Collega una cartella…';

  @override
  String get shortcutInfo => 'Info sul brano';

  @override
  String get shortcutSettings => 'Impostazioni';

  @override
  String get shortcutFullscreen => 'Schermo intero';

  @override
  String get shortcutHelp => 'Questo elenco';

  @override
  String get navHelp => 'Aiuto';

  @override
  String get helpTitle => 'Aiuto';

  @override
  String get helpDocsTitle => 'Documentazione online';

  @override
  String get helpDocsSubtitle =>
      'Guide passo passo con schermate su rewamp.app (in inglese)';

  @override
  String get sleepTimerTitle => 'Timer di spegnimento';

  @override
  String get sleepTimerExplain =>
      'La riproduzione va in pausa dopo il tempo scelto, con dissolvenza negli ultimi 30 secondi.';

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuti',
      one: '$count minuto',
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
    return 'Tempo rimanente: $time';
  }

  @override
  String get sleepTimerOff => 'Disattiva';

  @override
  String get sleepTimerEnded => 'Timer scaduto — riproduzione in pausa';

  @override
  String get sleepTimerNothingToPlay => 'Nessun ascolto recente da cui partire';

  @override
  String get releaseNotesV15Famitracker =>
      'I moduli FamiTracker (.ftm, .0cc, .dnm) ora suonano con il motore di Dn-FamiTracker stesso — il suono che sentiva il compositore — con brani, voci, pattern e velocità nativa. Furnace resta disponibile da «Riproduci con…».';

  @override
  String get releaseNotesV15Radio =>
      'Playlist: pulsanti Radio e Sorpresa su ogni playlist e nella schermata delle playlist, per ascoltare da tutte insieme.';

  @override
  String get releaseNotesV15Fades =>
      'Impostazioni → Motori: scegli la durata della dissolvenza della musica NSF con Game Music Emu, e la musica HES/SGC con NEZplug ora sfuma invece di interrompersi di colpo.';

  @override
  String get releaseNotesV15Notes =>
      'Visualizzatori: una nota ribattuta alla stessa altezza ora appare come una nuova nota in notazione, piano e pattern (NES e i suoi chip di espansione).';

  @override
  String get releaseNotesV15Playlists =>
      'Playlist M3U: si aprono direttamente dal browser dei file; vengono mostrati album, artista e compositore indicati nell\'intestazione, e una playlist di un solo brano GBS riproduce quello giusto.';

  @override
  String get releaseNotesV15Intro =>
      'Impostazioni → Generali: una nuova opzione salta l\'intro all\'avvio.';

  @override
  String get releaseNotesV15Fixes =>
      'Corretti: i preferiti che si annullavano da soli dopo una sincronizzazione, l\'oscilloscopio Square 2 della musica GBA (GSF), che mostrava anche il canale Wave, il filtro SID che tornava attivo dopo il riavvolgimento, le lettere accentate nei titoli e negli autori AdLib e l\'artista mancante nel player per i file di musica chiptune che lo indicano.';

  @override
  String get releaseNotesV15EngineFixes =>
      'Corretti anche: gli oscilloscopi GBA ora a tempo con il suono, i campioni NES (DPCM) non più tagliati nell\'oscilloscopio dei file VGM, e i brani Furnace non più troppo lenti o con slide di intonazione sbagliati quando il tracker Furnace è installato sullo stesso computer.';

  @override
  String get releaseNotesV15Platforms =>
      'Android: note e oscilloscopi in sincrono con il suono e di nuovo fluidi con Dolby Atmos; nelle cartelle collegate i file NSF e GBS mostrano tutte le loro tracce, i .vgz si aprono e i brani provenienti da archivi restano nelle playlist dopo lo svuotamento della cache. Android e Linux: ora si riproducono i set PSF la cui libreria ha maiuscole e minuscole diverse.';

  @override
  String get settingsRenderBackend => 'Motore di rendering';

  @override
  String get settingsRenderBackendAuto => 'Automatico';

  @override
  String get settingsRenderBackendAutoHint =>
      'Impeller sui Mac Apple Silicon, Skia sui Mac Intel';

  @override
  String get settingsRenderBackendImpellerHint =>
      'Rendering moderno, effetto vetro completo. Può corrompere il testo su alcuni Mac Intel.';

  @override
  String get settingsRenderBackendSkiaHint =>
      'Rendering classico, più sicuro sui Mac Intel. Effetto vetro semplificato.';

  @override
  String settingsRenderBackendActive(String name) {
    return 'Attivo: $name';
  }

  @override
  String get settingsRenderBackendRestart => 'Effettivo al prossimo avvio';

  @override
  String get carPlayNext => 'Brano successivo';

  @override
  String get carPlayPrevious => 'Brano precedente';

  @override
  String get settingsCarPlayCreditTitle => 'CarPlay & Siri';

  @override
  String get settingsCarPlayCreditSubtitle =>
      'Contributo originale: Heine Kastbjerg (bstrr)';

  @override
  String get liveTitle => 'In diretta';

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
      other: '$count persone su Rewamp in questo momento',
      one: '$count persona su Rewamp in questo momento',
    );
    return '$_temp0';
  }

  @override
  String liveSubListening(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in ascolto',
      one: '$count in ascolto',
    );
    return '$_temp0';
  }

  @override
  String get liveBucketNow => 'In ascolto ora';

  @override
  String get liveBucketHour => 'In quest’ora';

  @override
  String get liveBucketToday => 'Prima, oggi';

  @override
  String liveNListening(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in ascolto',
      one: '$count in ascolto',
    );
    return '$_temp0';
  }

  @override
  String liveNPlays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ascolti',
      one: '$count ascolto',
    );
    return '$_temp0';
  }

  @override
  String get liveEmpty => 'Ancora niente da mostrare.';

  @override
  String get livePrivacy => 'Anonimo: solo brani, mai chi ascolta.';

  @override
  String get liveUnavailable => 'Non ancora disponibile.';

  @override
  String get settingsShareListeningTitle =>
      'Mostra i miei ascolti in In diretta';

  @override
  String get settingsShareListeningSubtitle =>
      'I tuoi ascolti contano sempre per le statistiche e le classifiche; semplicemente non vengono mai elencati in In diretta.';

  @override
  String get settingsLiveShowSelfTitle =>
      'Vedi anche i miei ascolti in In diretta';

  @override
  String get settingsLiveShowSelfSubtitle =>
      'In diretta di norma esclude ciò che ascolti tu. Cambia solo ciò che vedi tu, non ciò che vedono gli altri.';

  @override
  String get shortcutVizInfo => 'Mostra il nome del brano e del preset';

  @override
  String get handoffTitle => 'Riprendi da dove eri rimasto';

  @override
  String get handoffResume => 'Riprendi qui';

  @override
  String get handoffDismiss => 'Ignora';

  @override
  String get handoffGone => 'Questi brani non sono più disponibili.';

  @override
  String get statsRhythm => 'Ritmo di ascolto';

  @override
  String get statsFavHour => 'Ora preferita';

  @override
  String get statsFavDay => 'Giorno preferito';

  @override
  String get statsRecordDay => 'Giorno record';

  @override
  String get statsStreakCurrent => 'Serie in corso';

  @override
  String get statsStreakLongest => 'Serie più lunga';

  @override
  String statsDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '$count giorno',
    );
    return '$_temp0';
  }

  @override
  String get statsDiscovery => 'Scoperte';

  @override
  String get statsNewTracks => 'Brani nuovi';

  @override
  String get statsNewArtists => 'Artisti nuovi';

  @override
  String get statsNewAlbums => 'Album nuovi';

  @override
  String get statsDiscoveryShare => 'Ascolti di brani nuovi';

  @override
  String get statsByPlatform => 'Per piattaforma';

  @override
  String get statsVsPrevious => 'rispetto al periodo precedente';

  @override
  String get statsHabits => 'Come ascolti';

  @override
  String get statsAvgPlay => 'Ascolto medio';

  @override
  String get statsCompleted => 'Ascoltati fino alla fine';

  @override
  String get statsOnRepeat => 'In loop';

  @override
  String get statsTop10Share => 'Quota dei tuoi 10 artisti principali';

  @override
  String get statsByEra => 'Per epoca';

  @override
  String get statsByDevice => 'Per dispositivo';

  @override
  String get statsPodiumPlays => 'Ascolti di brani premiati';

  @override
  String get liveOnlyYou => 'sei tu';

  @override
  String get liveIncludingYou => 'te compreso';

  @override
  String get vizLayoutSolo => 'Mostra solo questo visualizzatore';

  @override
  String get vizLayoutShowAll => 'Mostra tutti i visualizzatori';

  @override
  String get settingsVizLayoutReset =>
      'Ripristina la disposizione dei visualizzatori';

  @override
  String get settingsVizLayoutHint =>
      'Combina più visualizzatori: trascina un pulsante di visualizzatore sulla vista. Tieni premuto un visualizzatore per spostarlo, trascinalo fuori dalla vista per rimuoverlo.';

  @override
  String get quizTitle => 'Blind test';

  @override
  String get quizPlay => 'Gioca';

  @override
  String get quizStart => 'Inizia';

  @override
  String get quizNext => 'Avanti';

  @override
  String get quizSeeResult => 'Vedi il risultato';

  @override
  String quizRules(int count, int seconds) {
    return '$count estratti. Hai $seconds s per estratto: più rispondi in fretta, più punti fai. I tasti da 1 a 4 rispondono, Invio passa al successivo.';
  }

  @override
  String quizIntroShort(int count, int seconds) {
    return '$count estratti da $seconds s, quattro risposte ciascuno. Più rispondi in fretta, più punti fai.';
  }

  @override
  String get quizSeriesGames => 'Retro gaming';

  @override
  String get quizSeriesScene => 'Demoscene e tracker';

  @override
  String get quizSeriesMicro8 => 'Computer a 8 bit';

  @override
  String get quizSeriesMicro16 => 'Computer a 16 bit';

  @override
  String get quizSeriesHintGames => 'Console e arcade: indovina il gioco';

  @override
  String get quizSeriesHintScene =>
      'Brani premiati ai demoparty: indovina il brano, il compositore o la demo';

  @override
  String get quizSeriesHintMicro8 =>
      'C64, Atari XL, ZX Spectrum: indovina il brano o il compositore';

  @override
  String get quizSeriesHintMicro16 =>
      'Atari ST e Amiga: indovina il gioco, il brano o il compositore';

  @override
  String get quizNoStats =>
      'Gioca una serie del giorno per iniziare le tue statistiche.';

  @override
  String quizStGood(int correct, int total) {
    return 'risposte esatte ($correct / $total)';
  }

  @override
  String get quizStPoints => 'punti';

  @override
  String get quizStDone => 'serie del giorno giocate';

  @override
  String quizStStreak(int best) {
    return 'giorni di fila (record: $best)';
  }

  @override
  String get quizStPerfect => 'partite perfette';

  @override
  String quizNGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partite',
      one: '$count partita',
    );
    return '$_temp0';
  }

  @override
  String get quizPreparing => 'Preparazione degli estratti…';

  @override
  String get quizReady =>
      'Gli estratti sono pronti. Il tempo parte con il primo.';

  @override
  String quizPrepStep(int done, int total, String mb) {
    return '$done / $total · $mb MB';
  }

  @override
  String get quizJudgeFail => 'Il server non ha risposto.';

  @override
  String get quizRetry => 'Riprova';

  @override
  String get quizRankedNote => 'Questa partita conta per la classifica.';

  @override
  String get quizUnranked =>
      'Non in classifica: questa serie non è stata valutata dal server.';

  @override
  String get quizToday => 'Oggi';

  @override
  String get quizBackToday => 'Oggi';

  @override
  String quizNum(int number) {
    return 'n. $number';
  }

  @override
  String get quizPrevDay => 'Giorno precedente';

  @override
  String get quizNextDay => 'Giorno successivo';

  @override
  String quizDayDone(int done, int total) {
    return '$done / $total giocate';
  }

  @override
  String quizRankOf(int rank, int players) {
    return '$rankº posto su $players';
  }

  @override
  String quizCrowd(int players, int pct) {
    String _temp0 = intl.Intl.pluralLogic(
      players,
      locale: localeName,
      other: '$players giocatori · media $pct %',
      one: '$players giocatore · media $pct %',
    );
    return '$_temp0';
  }

  @override
  String get quizBoard => 'Classifica';

  @override
  String get quizTabToday => 'Oggi';

  @override
  String get quizTabDay => 'Quel giorno';

  @override
  String get quizTabWeek => '7 giorni';

  @override
  String get quizTabAll => 'Da sempre';

  @override
  String get quizBoardSoon => 'La classifica arriverà presto.';

  @override
  String get quizBoardEmpty => 'Nessuno ha ancora giocato. Sii il primo!';

  @override
  String quizBoardFoot(int players, int pct) {
    String _temp0 = intl.Intl.pluralLogic(
      players,
      locale: localeName,
      other: '$players giocatori · media $pct %',
      one: '$players giocatore · media $pct %',
    );
    return '$_temp0';
  }

  @override
  String quizBetterThan(int pct) {
    return 'hai superato il $pct % dei giocatori';
  }

  @override
  String get quizAnonPlayer => 'Giocatore anonimo';

  @override
  String get quizYou => '(tu)';

  @override
  String quizShadowRank(int rank) {
    return 'Saresti al posto n. $rank. Accedi per entrare in classifica.';
  }

  @override
  String get quizSignInBoard => 'Accedi per comparire in classifica.';

  @override
  String get quizMyStats => 'I miei risultati';

  @override
  String get quizTraining => 'Allenamento';

  @override
  String get quizTrainingHint =>
      'Un\'estrazione a caso nel tema che scegli. Non viene registrato nulla.';

  @override
  String quizDaily(int number) {
    return 'Serie del giorno n. $number';
  }

  @override
  String get quizFree => 'Gioco libero';

  @override
  String get quizAllSeries => 'Tutte le serie';

  @override
  String get quizAskAlbum => 'Da quale gioco o album viene?';

  @override
  String get quizAskArtist => 'Chi l\'ha composto?';

  @override
  String get quizAskTitle => 'Che brano è?';

  @override
  String get quizAskProduction => 'Di quale demo è la colonna sonora?';

  @override
  String quizRight(int points) {
    return 'Esatto! +$points';
  }

  @override
  String get quizWrong => 'Sbagliato';

  @override
  String get quizTimeUp => 'Tempo scaduto';

  @override
  String get quizPts => 'pt';

  @override
  String quizScore(int correct, int total) {
    return '$correct / $total esatte';
  }

  @override
  String get quizAlreadyDone => 'Già giocata: conta questo punteggio.';

  @override
  String get quizPractice => 'Gioca di nuovo (allenamento)';

  @override
  String get quizPracticeNote =>
      'Partita di allenamento: resta valido il punteggio del tuo primo tentativo.';

  @override
  String get quizShare => 'Condividi';

  @override
  String get quizCopied => 'Risultato copiato';

  @override
  String get quizSkipped => 'Estratto non disponibile, saltato';

  @override
  String get quizTooFew =>
      'Al momento non ci sono abbastanza estratti riproducibili per questa serie.';

  @override
  String get quizSignInHint =>
      'Accedi per conservare i tuoi punteggi nel tuo account, su tutti i dispositivi.';

  @override
  String quizNudge(int count) {
    return 'Blind test di oggi: $count serie da giocare';
  }

  @override
  String get quizSetHome => 'Promemoria giornaliero nella Home';

  @override
  String get quizSetHomeHelp =>
      'Un piccolo link nella pagina Home finché resta una serie del giorno da giocare. La voce Blind test resta nella barra di navigazione.';

  @override
  String get quizPrevMonth => 'Mese precedente';

  @override
  String get quizNextMonth => 'Mese successivo';

  @override
  String get quizCalAllDone => 'Tutto giocato questo mese';

  @override
  String quizCalTodo(int count) {
    return '$count serie da giocare questo mese';
  }

  @override
  String get quizLegendTodo => 'da giocare';

  @override
  String get quizLegendDone => 'giocata (punteggio)';

  @override
  String get quizCustom => 'Quiz personalizzato';

  @override
  String get quizCustomHint =>
      'Scegli la serie, la piattaforma, gli anni e i tipi di domanda, poi condividi il link: lo stesso quiz per tutti.';

  @override
  String get quizCreate => 'Crea il quiz';

  @override
  String get quizAnother => 'Un\'altra estrazione';

  @override
  String get quizEditCriteria => 'Cambia i criteri';

  @override
  String get quizWholeCatalogue => 'Tutto il catalogo';

  @override
  String get quizPodiumOnly => 'Solo brani premiati';

  @override
  String get quizAnyPlatform => 'Nessuna selezionata = tutte le piattaforme.';

  @override
  String get quizFSeries => 'Serie';

  @override
  String get quizFSeriesHint => 'Nessuna selezionata = tutto il catalogo.';

  @override
  String get quizFPlatform => 'Piattaforme';

  @override
  String get quizFYears => 'Anni';

  @override
  String get quizFPodium => 'Competizioni';

  @override
  String get quizFKinds => 'Domande';

  @override
  String get quizFLength => 'Durata';

  @override
  String get quizKindNameAlbum => 'Gioco o album';

  @override
  String get quizKindNameArtist => 'Compositore';

  @override
  String get quizKindNameTitle => 'Brano';

  @override
  String get quizKindNameProduction => 'Demo';

  @override
  String quizNClips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estratti',
      one: '$count estratto',
    );
    return '$_temp0';
  }

  @override
  String get quizFCollections => 'Oppure scegli le collezioni una per una';

  @override
  String get quizPickArtists => 'Artisti';

  @override
  String get quizPickAlbums => 'Giochi / album';

  @override
  String get quizPickGroups => 'Gruppi';

  @override
  String get quizPickParties => 'Party';

  @override
  String get quizPickChips => 'Chip sonori';

  @override
  String get quizPickPublishers => 'Editori';

  @override
  String get quizPickGenres => 'Generi di gioco';

  @override
  String get quizPickSearch => 'Cerca… (Invio: aggiungi tutto)';

  @override
  String quizPickAdded(int count) {
    return 'Aggiunti: $count';
  }

  @override
  String quizPickCapped(int max) {
    return 'limite di $max per elenco raggiunto';
  }

  @override
  String get quizPickNone => 'Nessun risultato';

  @override
  String get quizPickHint =>
      'In un elenco: uno qualsiasi. Tra elenchi: devono corrispondere tutti. Gli album scelti vengono aggiunti così come sono.';

  @override
  String get quizCounting => 'Conteggio…';

  @override
  String quizPoolSize(int count) {
    return '$count brani corrispondono: varietà in abbondanza. Il quiz pesca tra i più ascoltati.';
  }

  @override
  String quizPoolThin(int count) {
    return 'Solo $count brani corrispondono: poca varietà, gli stessi estratti torneranno spesso.';
  }

  @override
  String quizTooNarrow(int count) {
    return '$count brani corrispondono: non bastano per un quiz.';
  }

  @override
  String get quizTooMany =>
      'Troppe combinazioni: accorcia gli elenchi (12 combinazioni al massimo).';

  @override
  String get quizSave => 'Salva';

  @override
  String get quizQuizName => 'Nome del quiz';

  @override
  String quizSavedAs(String name) {
    return 'Salvato come «$name»';
  }

  @override
  String get quizSavedToast => 'Quiz salvato';

  @override
  String get quizShareLink => 'Condividi il link';

  @override
  String get quizLinkCopied => 'Link copiato';

  @override
  String get quizMyQuizzes => 'I miei quiz';

  @override
  String get quizRemove => 'Rimuovi';

  @override
  String get quizFSize => 'Dimensione dei download';

  @override
  String get quizFSizeHint =>
      'Download massimo consentito per estratto (file o archivio del gioco). I brani più pesanti vengono esclusi.';

  @override
  String quizSizeMax(int size) {
    return 'max $size MB per estratto';
  }

  @override
  String get quizSizeNoLimit => 'Nessun limite';

  @override
  String quizSizeConfirm(int count, String mb) {
    return 'Questo quiz scarica $mb MB per $count estratti. Tutto viene caricato prima della prima domanda.';
  }

  @override
  String quizSizeUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Dimensione sconosciuta per $count estratti: si saprà durante il caricamento.',
      one:
          'Dimensione sconosciuta per un estratto: si saprà durante il caricamento.',
    );
    return '$_temp0';
  }

  @override
  String get quizMbUnit => 'MB';

  @override
  String get quizMakeTitle => 'Crea un blind test';

  @override
  String get searchCategoryMusicGenre => 'Generi musicali';

  @override
  String get searchCategoryGameGenre => 'Generi di gioco';

  @override
  String get songViewOnSite => 'Vedi sul sito di origine';

  @override
  String songAfterComposers(String names) {
    return 'Dall\'opera di $names';
  }

  @override
  String get songListenOriginal => 'Ascolta l\'originale';

  @override
  String get songOriginalProduction => 'Produzione originale';

  @override
  String get songOriginalSoundtrack => 'Colonna sonora originale';

  @override
  String get albumInfo => 'Info sull\'album';

  @override
  String get albumCreditArrangers => 'Arrangiatori';

  @override
  String get albumCreditComposers => 'Compositori';

  @override
  String get albumCreditDirectors => 'Direzione';

  @override
  String get albumCreditAssistantDirectors => 'Vicedirezione';

  @override
  String get albumCreditPerformers => 'Interpreti';

  @override
  String get albumCreditArtwork => 'Illustrazioni';

  @override
  String get albumCreditLyrics => 'Testi';

  @override
  String get albumCreditAudioEngineers => 'Tecnici del suono';

  @override
  String songGuessedArtists(String names) {
    return 'Attribuzione probabile: $names';
  }

  @override
  String get songGuessedArtistsNote =>
      'Dedotta da The Mod Archive dal nome del file o dai testi del modulo.';

  @override
  String modarchiveChartRank(int rank) {
    return 'N. $rank su The Mod Archive';
  }

  @override
  String modarchiveDownloads(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString download',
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
      other: '$countString preferiti',
      one: '$countString preferito',
    );
    return '$_temp0';
  }

  @override
  String modarchiveMemberRating(String rating) {
    return 'Membri: $rating/10';
  }

  @override
  String modarchiveReviewerRating(String rating) {
    return 'Critici: $rating/10';
  }

  @override
  String modarchiveReviewCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString recensioni',
      one: '$countString recensione',
    );
    return '$_temp0';
  }

  @override
  String get modarchiveFeatured => 'Selezione dello staff del sito';

  @override
  String modarchiveLicense(String license) {
    return 'Licenza: $license';
  }

  @override
  String get quizCmpOpen => 'Confronta con le tue statistiche';

  @override
  String get quizCmpTitle => 'Confronta';

  @override
  String get quizCmpYou => 'Tu';

  @override
  String get quizCmpVs => 'contro';

  @override
  String get quizCmpNone => 'Non giocato';

  @override
  String get quizCmpHidden =>
      'Questo giocatore non condivide le sue statistiche.';

  @override
  String get quizCmpEmpty => 'Niente da confrontare in questo periodo.';

  @override
  String get quizCmpOnlyThem =>
      'Gioca una serie del giorno per vedere qui i tuoi numeri.';

  @override
  String get quizCmpNeedPublic =>
      'Rendi visibili le tue statistiche per confrontarti con gli altri giocatori.';

  @override
  String get quizCmpPublicLabel =>
      'Le mie statistiche del blind test sono visibili';

  @override
  String get quizCmpPublicHelp =>
      'Gli altri giocatori possono confrontarle con le loro, e tu puoi confrontarti con loro. Se deselezioni, le tue partite restano in classifica.';

  @override
  String get quizCmpPoints => 'Punti';

  @override
  String get quizCmpAccuracy => 'Risposte corrette';

  @override
  String get quizCmpGames => 'Partite giocate';

  @override
  String get quizCmpSpeed => 'Tempo medio di risposta';

  @override
  String get quizCmpBest => 'Partita migliore';

  @override
  String get quizCmpDuel => 'Testa a testa';

  @override
  String get quizCmpDuelWins => 'Partite vinte';

  @override
  String get quizCmpMetric => 'Misura';

  @override
  String get quizCmpSeconds => 's';

  @override
  String get quizCmpMetricCumul => 'Punti cumulati';

  @override
  String get quizCmpMetricPoints => 'Punti al giorno';

  @override
  String get quizCmpMetricAccuracy => 'Risposte corrette (%)';

  @override
  String get quizCmpTabOverview => 'Riepilogo';

  @override
  String get quizCmpTabSeries => 'Per serie';

  @override
  String get quizCmpTabKinds => 'Per tipo di domanda';

  @override
  String get quizCmpTabPlatforms => 'Per piattaforma';

  @override
  String get quizCmpTabDays => 'Per giorno';

  @override
  String quizCmpDuelFoot(int games, int ties) {
    return 'Partite giocate da entrambi: $games · pareggi: $ties';
  }

  @override
  String get quizCmpSaveFailed =>
      'Impossibile salvare l\'impostazione. Riprova.';

  @override
  String get quizCmpToSetting => 'Apri l\'impostazione';

  @override
  String get iosDocumentsHint => 'Metti la tua musica nella cartella My Music';

  @override
  String get artistNoCovers => 'Senza cover';

  @override
  String get artistCovers => 'Cover';

  @override
  String get artistCoversOnly => 'Solo cover';
}
