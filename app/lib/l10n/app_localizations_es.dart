// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get navHome => 'Inicio';

  @override
  String get navSearch => 'Buscar';

  @override
  String get navLocal => 'Local';

  @override
  String get settingsTabsOrderTitle => 'Orden de las pestañas';

  @override
  String get settingsTabsOrderSubtitle =>
      'Arrastra para ordenar. Las cuatro primeras van en la barra inferior; el resto, en «Más».';

  @override
  String get settingsTabsInBar => 'En la barra';

  @override
  String get settingsTabsInMore => 'En «Más»';

  @override
  String get settingsLaunchTab => 'Pestaña al iniciar';

  @override
  String get settingsLaunchTabSubtitle => 'Con qué pestaña se abre la app';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get noFileSelected => 'Ningún archivo seleccionado';

  @override
  String get openFile => 'Abrir archivo';

  @override
  String get pickerLabelAudio => 'Audio';

  @override
  String get formatNotSupported => 'Formato no compatible';

  @override
  String playbackFormatUnsupported(String file, String ext) {
    return 'Formato no compatible: $file (.$ext)';
  }

  @override
  String playbackFileMissing(String file) {
    return 'No está en este dispositivo: $file';
  }

  @override
  String playbackFileGone(String file) {
    return 'El archivo ya no está en el servidor: $file';
  }

  @override
  String playbackTrackNotInArchive(String file) {
    return '$file no está en el archivo del álbum: el rip la anuncia pero no la incluye.';
  }

  @override
  String playbackSourceTimeout(String host) {
    return '$host no ha respondido. Comprueba tu conexión y vuelve a intentarlo.';
  }

  @override
  String get failedToLoadFile => 'No se ha podido cargar el archivo';

  @override
  String get libraryEmptyHint =>
      'Tus artistas, álbumes y listas de reproducción\naparecerán aquí.';

  @override
  String get libraryPlaylists => 'Listas de reproducción';

  @override
  String get libraryArtists => 'Artistas';

  @override
  String get libraryAlbums => 'Álbumes';

  @override
  String get libraryTracks => 'Pistas';

  @override
  String get libraryFavorites => 'Favoritos';

  @override
  String get libraryFavoritesSubtitle =>
      'Lista automática con tus pistas favoritas';

  @override
  String get libraryRecentlyAdded => 'Añadido recientemente';

  @override
  String get libraryEmpty => 'Aquí no hay nada todavía';

  @override
  String get libraryRemoved => 'Eliminado de la biblioteca';

  @override
  String get searchHint => 'Buscar…';

  @override
  String get searchTypePlaceholder => 'Escribe un título, artista o álbum…';

  @override
  String get searchNoResults => 'Sin resultados';

  @override
  String get searchDownloading => 'Descargando…';

  @override
  String searchError(String message) {
    return 'Error: $message';
  }

  @override
  String get tabAll => 'Pistas';

  @override
  String get tabArtists => 'Artistas';

  @override
  String get tabAlbums => 'Álbumes';

  @override
  String get tabProductions => 'Producciones';

  @override
  String get filterWithVideo => 'Con vídeo';

  @override
  String get videoUnavailable => 'Este vídeo no está disponible';

  @override
  String get noItems => 'Ningún elemento';

  @override
  String get sortRelevance => 'Relevancia';

  @override
  String get sortAZ => 'A–Z';

  @override
  String get recentlyPlayed => 'Reproducido recientemente';

  @override
  String get noRecentTracks => 'Ninguna pista reproducida recientemente';

  @override
  String get playerSourceLocal => 'local';

  @override
  String get homePlayFiles => 'Reproducir archivos';

  @override
  String get homePlayFolder => 'Reproducir una carpeta';

  @override
  String get homeSectionsOrderTitle => 'Orden de las secciones';

  @override
  String get homeSectionsOrderSubtitle =>
      'Arrastra para ordenar la pantalla de inicio a tu gusto.';

  @override
  String get homeSectionsOrderReset => 'Orden predeterminado';

  @override
  String get homeSectionsOrderSettings => 'Orden de las secciones de inicio';

  @override
  String countTotal(int loaded, String total) {
    return '$loaded / $total resultados';
  }

  @override
  String countLoadingMore(int loaded) {
    return '$loaded cargados…';
  }

  @override
  String countComplete(int loaded) {
    return '$loaded resultados';
  }

  @override
  String countScrollMore(int loaded) {
    return '$loaded cargados — desplázate para ver más';
  }

  @override
  String countNLoaded(int n) {
    return '$n cargados';
  }

  @override
  String countFilesLoaded(int n) {
    return '$n archivo(s)';
  }

  @override
  String get browseFilterByTitle => 'Filtrar por título…';

  @override
  String get browseNoSongs => 'No hay canciones disponibles';

  @override
  String get browseByFormat => 'Por formato';

  @override
  String get browseByFormatSubtitle => 'MOD, XM, S3M, IT…';

  @override
  String get browseFilterByFormat => 'Filtrar por formato…';

  @override
  String get browseByPlatform => 'Por plataforma';

  @override
  String get browseByPlatformSubtitle => 'NES, SNES, Mega Drive, PlayStation…';

  @override
  String get browsePlatformNameHint => 'Nombre de la plataforma…';

  @override
  String get browseByChip => 'Por chip de sonido';

  @override
  String get browseByChipSubtitle => 'YM2612, SPC700, APU…';

  @override
  String get browseChipHint => 'p. ej. YM2612, SPC700…';

  @override
  String get browseOk => 'OK';

  @override
  String get browseByArtist => 'Por artista';

  @override
  String get browseByArtistSubtitle => 'Explorar los compositores';

  @override
  String get browseFilterByName => 'Filtrar por nombre…';

  @override
  String get browseNoArtistFound => 'No se ha encontrado ningún artista';

  @override
  String get browseNoArtistsAvailable => 'No hay artistas disponibles';

  @override
  String get browseNoArtist => 'Ningún artista';

  @override
  String get browseNoAlbum => 'Ningún álbum';

  @override
  String get browseTopPacks => 'Packs destacados';

  @override
  String get browseTopPacksSubtitle => 'Los packs mejor valorados';

  @override
  String browseTopPacksLabel(String collection) {
    return 'Packs destacados — $collection';
  }

  @override
  String get browseLatestPacks => 'Últimos packs';

  @override
  String get browseLatestPacksSubtitle => 'Las incorporaciones más recientes';

  @override
  String browseLatestPacksLabel(String collection) {
    return 'Últimos packs — $collection';
  }

  @override
  String get browseAllSongs => 'Todas las canciones';

  @override
  String get browseAllSongsSubtitleAlpha => 'Explorar por orden alfabético';

  @override
  String get browseAlphabetical => 'Por orden alfabético';

  @override
  String browseAllLabel(String collection) {
    return 'Todo — $collection';
  }

  @override
  String get browseCollections => 'Colecciones';

  @override
  String browseFilesCount(String count) {
    return '$count archivos';
  }

  @override
  String get browseIndexing => 'Indexación en curso';

  @override
  String browseFilterFacet(String name) {
    return 'Filtrar $name…';
  }

  @override
  String get browseAllYears => 'Todos los años';

  @override
  String get browseAllYearsSubtitle => 'Todas las canciones de la party';

  @override
  String get browseNoCompo => 'No hay ninguna compo indexada para esta party.';

  @override
  String get browseOthers => 'Otros';

  @override
  String browseCompoEntries(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n entradas — clasificación',
      one: '$n entrada — clasificación',
    );
    return '$_temp0';
  }

  @override
  String get browsePlayPlaylist => 'Reproducir la lista';

  @override
  String get browsePlayAllRanked =>
      'Reproducir todo (por orden de clasificación)';

  @override
  String browsePlaylistTracksRanked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pistas — orden de clasificación',
      one: '$n pista — orden de clasificación',
    );
    return '$_temp0';
  }

  @override
  String get browseByAlbums => 'Explorar por álbum';

  @override
  String get browsePlayAll => 'Reproducir todo';

  @override
  String get browseShuffle => 'Reproducción aleatoria';

  @override
  String get browseSearchInFolder => 'Buscar en esta carpeta…';

  @override
  String get browseFilterThisList => 'Filtrar esta lista…';

  @override
  String get browseSearchSubfolders => 'Buscar en subcarpetas';

  @override
  String get browseEmptyFolder => 'Carpeta vacía';

  @override
  String browsePlaybackError(String message) {
    return 'No se ha podido reproducir: $message';
  }

  @override
  String browseTracksCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pistas',
      one: '$n pista',
    );
    return '$_temp0';
  }

  @override
  String get browseViewMode => 'Vista';

  @override
  String get browseViewList => 'Lista';

  @override
  String get browseViewGrid => 'Cuadrícula';

  @override
  String get browseViewGridCompact => 'Cuadrícula compacta';

  @override
  String get browseSearchAlbum => 'Buscar un álbum…';

  @override
  String get browseSearchArtist => 'Buscar un artista…';

  @override
  String get browsePlayAlbum => 'Reproducir el álbum';

  @override
  String get searchDownloadingAlbum => 'Descargando el álbum…';

  @override
  String get searchCategoryChip => 'Chips';

  @override
  String get searchCategoryGroup => 'Grupos';

  @override
  String get artistRealName => 'Nombre real';

  @override
  String get artistAliases => 'Alias';

  @override
  String get artistBorn => 'Nacimiento';

  @override
  String get artistInterview => 'Entrevista';

  @override
  String get audioOutput => 'Salida de audio';

  @override
  String get audioOutputSystemDefault => 'Predeterminada del sistema';

  @override
  String get vizRangeAuto => 'Auto';

  @override
  String get contextNotes => 'Notas';

  @override
  String get notePlacedBadge => 'Clasificada en competición';

  @override
  String groupMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miembros',
      one: '$count miembro',
    );
    return '$_temp0';
  }

  @override
  String get groupViewSongs => 'Ver canciones';

  @override
  String artistModules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count módulos',
      one: '$count módulo',
    );
    return '$_temp0';
  }

  @override
  String get searchCategoryParty => 'Demoparties';

  @override
  String get searchCategoryYear => 'Año';

  @override
  String get searchCategoryOrigin => 'Origen';

  @override
  String get searchCategoryProduction => 'Producción';

  @override
  String get searchCategoryProductionType => 'Tipos de prod';

  @override
  String get searchCategoryPublisher => 'Editores';

  @override
  String get searchCategoryDeveloper => 'Desarrolladores';

  @override
  String get searchCategoryArcadeBoard => 'Placas arcade';

  @override
  String get searchCategorySaga => 'Saga';

  @override
  String get searchCategoryGenre => 'Género';

  @override
  String get searchViaArtist => 'vía artista';

  @override
  String get searchViaAlbum => 'vía un álbum';

  @override
  String get searchViaSong => 'vía una canción';

  @override
  String get searchSortPopular => 'Popular';

  @override
  String get searchSortYear => 'Año';

  @override
  String get searchSortRandom => 'Aleatorio';

  @override
  String get searchSortRating => 'Valoración';

  @override
  String statsTopPercent(int percent) {
    return 'Top $percent %';
  }

  @override
  String ratingVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votos',
      one: '$count voto',
    );
    return '$_temp0';
  }

  @override
  String get searchSortAsc => 'Ascendente';

  @override
  String get searchSortDesc => 'Descendente';

  @override
  String get searchFilters => 'Filtros';

  @override
  String get searchExactSearch => 'Búsqueda exacta';

  @override
  String get searchExactSearchSubtitle =>
      'Desactiva la búsqueda aproximada (fuzzy)';

  @override
  String get searchTags => 'Etiquetas';

  @override
  String searchTagSearchHint(String category) {
    return 'Buscar una etiqueta en « $category »…';
  }

  @override
  String get searchTagTypeToSearch => 'Escribe para buscar etiquetas.';

  @override
  String get searchTagsAndLogic => 'Varias etiquetas = Y lógico.';

  @override
  String get searchFilterYear => 'Año';

  @override
  String get searchFilterAll => 'todos';

  @override
  String searchYearRange(int min, int max) {
    return '$min – $max';
  }

  @override
  String get searchYearFilterNote =>
      'Filtrar por año excluye las canciones sin fecha.';

  @override
  String get searchMinRating => 'Valoración ≥';

  @override
  String get searchPodium => 'Podio';

  @override
  String get searchPodiumAny => 'Cualquier podio';

  @override
  String get searchPodiumUnavailable =>
      'El filtro de podio aún no está disponible en el servidor';

  @override
  String searchRatingValue(String value) {
    return '★ $value';
  }

  @override
  String get searchCancel => 'Cancelar';

  @override
  String get searchReset => 'Restablecer';

  @override
  String get searchApply => 'Aplicar';

  @override
  String get searchClearRecent => 'Borrar las búsquedas recientes';

  @override
  String get searchBrowse => 'Explorar';

  @override
  String get searchBrowseHint =>
      'Elige una faceta (grupo, chip, año…) para explorar el catálogo, o inicia Radio/Sorpresa arriba.';

  @override
  String get searchDidYouMean =>
      'Pocos resultados: ¿probar una búsqueda aproximada?';

  @override
  String get searchYes => 'Sí';

  @override
  String get featuredCommunityTitle => 'Novedades de la comunidad';

  @override
  String get searchPlaylistSourceAll => 'Todas';

  @override
  String get searchPlaylistSourceUser => 'Comunidad';

  @override
  String get searchPlaylistSourceServer => 'Rewamp';

  @override
  String get searchFormat => 'Formato';

  @override
  String get searchPlatform => 'Plataforma';

  @override
  String get filterCollection => 'Colección';

  @override
  String get videoWatchDemo => 'Ver la demo';

  @override
  String get albumVideo => 'Vídeo';

  @override
  String searchFacetSelected(String label, String value) {
    return '$label: $value';
  }

  @override
  String searchCollectionLabel(String name) {
    return 'Colección: $name';
  }

  @override
  String get searchCollectionAll => 'Todas';

  @override
  String get searchRadio => 'Radio';

  @override
  String get searchRadioTooltip => 'Cola aleatoria con los filtros actuales';

  @override
  String get searchSurprise => 'Sorpresa';

  @override
  String get searchSurpriseTooltip => 'Una canción al azar';

  @override
  String searchTabWithCount(String label, String count) {
    return '$label ($count)';
  }

  @override
  String get searchNoSongs => 'Ninguna canción';

  @override
  String searchSongsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n canciones',
      one: '$n canción',
    );
    return '$_temp0';
  }

  @override
  String searchAlbumsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n álbumes',
      one: '$n álbum',
    );
    return '$_temp0';
  }

  @override
  String searchAka(String name) {
    return 'aka $name';
  }

  @override
  String get searchChooseCollection => 'Elegir una colección';

  @override
  String get searchFilterCollections => 'Filtrar las colecciones…';

  @override
  String get searchFilterPlaceholder => 'Filtrar…';

  @override
  String searchAllOf(String label) {
    return 'Todos ($label)';
  }

  @override
  String get searchNoMatch => 'Ninguna coincidencia';

  @override
  String get searchNoPlaylist => 'Ninguna lista de reproducción';

  @override
  String get engineDescOpenmpt => 'Módulos tracker (MOD/XM/S3M/IT/…)';

  @override
  String get engineDescXmp =>
      'Módulos que libopenmpt no lee (.musx, .liq, .fnk…)';

  @override
  String get engineDescVgm =>
      'VGM/S98/GYM/DRO — chips de sonido, osciloscopio por canal';

  @override
  String get engineDescGme =>
      'NES/GB/SNES/PC-Engine/AY/HES/KSS/SAP + archivos RSN';

  @override
  String get engineDescNsfplay => 'NES NSF/NSFe — voces por canal';

  @override
  String get engineDescGbsplay => 'Game Boy GBS/GBR';

  @override
  String get engineDescCpc =>
      'Amstrad CPC — discos .dsk ejecutados en un CPC 6128 emulado';

  @override
  String get engineDescZxSpectrum =>
      'ZX Spectrum — cintas .tap ejecutadas en un Spectrum 48K/128K emulado';

  @override
  String get engineDescSidplayfp => 'Commodore 64 SID (motor reSIDfp)';

  @override
  String get engineDescNez => 'PC-Engine HES + Sega SGC (SN76489/YM2413)';

  @override
  String get engineDescKss => 'Chiptunes de MSX (KSS/MGS/BGM/MPK/MBM/OPX)';

  @override
  String get engineDescFurnace => 'Chiptunes multichip .fur / DefleMask .dmf';

  @override
  String get engineDescDnft =>
      'FamiTracker .ftm / .0cc / .dnm — el motor del propio tracker';

  @override
  String get engineDescZxtune =>
      'ZX Spectrum / AY (.ay/.vtx/.pt3/.stc/…) + .chp';

  @override
  String get engineDescUade =>
      'Formatos Amiga de chips propios mediante emulación 68k (~320 ext.)';

  @override
  String get engineDescHively => 'AHX / Hively Tracker (.ahx/.hvl/.thx)';

  @override
  String get engineDescAsap => 'Atari 8-bit POKEY (.sap/.rmt/.cmc/.tmc/…)';

  @override
  String get engineDescAdplug => 'AdLib OPL2/OPL3 (.d00/.hsc/.cmf/.a2m/.rol/…)';

  @override
  String get engineDescMidi =>
      'MIDI estándar + SoundFont (.mid/.midi/.kar/.rmi)';

  @override
  String get engineDescHighlyExp => 'PlayStation PSF/PSF2';

  @override
  String get engineDescGsf => 'Game Boy Advance .gsf/.minigsf';

  @override
  String get engineDescVio2sf => 'Nintendo DS .2sf/.mini2sf';

  @override
  String get engineDescNcsf =>
      'Nintendo DS .ncsf/.minincsf — sintetizador SDAT/SSEQ (16 voces)';

  @override
  String get engineDescV2m => 'Sintetizador V2M (.v2m/.v2mz)';

  @override
  String get engineDescSndh =>
      'Atari ST .sndh — emulación real del 68000 + YM2149 + DAC STE · .ym (YM2–YM6, digidrums, SID)';

  @override
  String get engineDescLazyusf =>
      'Nintendo 64 .usf — emulación R4300 + audio RSP';

  @override
  String get engineDescWonderswan => 'WonderSwan .wsr — emulación NEC V30MZ';

  @override
  String get engineDescQsf => 'Capcom QSound .qsf — Z80 + chip QSound';

  @override
  String get engineDescHighlyTheoritical =>
      'Saturn .ssf / Dreamcast .dsf — 68000/ARM7 + SCSP';

  @override
  String get engineDescPt3 =>
      'ZX Spectrum .pt3 — sintetizador real AY-3-8910/YM2149';

  @override
  String get engineDescOrganya => 'Cave Story .org — motor propio de Pixel';

  @override
  String get engineDescMinibae =>
      'Beatnik .rmf — Beatnik Audio Engine, música web y de juegos de finales de los 90';

  @override
  String get engineDescNtgs =>
      'Apple IIGS (Ensoniq 5503) — módulos NoiseTracker GS';

  @override
  String get engineDescRonKlaren => 'Amiga — módulos Ron Klaren (.rk)';

  @override
  String get engineDescSamCop =>
      'SAM Coupé — programas Z80 que controlan el SAA1099 (.cop)';

  @override
  String get engineDescPxtone => 'El tracker de Pixel — .ptcop/.pttune';

  @override
  String get engineDescSc68 =>
      'Atari ST (YM2149/STE) + Amiga (Paula) — 68000 real vía emu68';

  @override
  String get engineDescPmd =>
      'Professional Music Driver de PC-98 — FM OPNA + SSG + muestras PPZ8';

  @override
  String get engineDescMdx =>
      'Sharp X68000 — .mdx (+ muestras .pdx), FM YM2151';

  @override
  String get engineDescFmp =>
      'Controlador FMP de PC-98 — OPNA + PPZ8 (.opi/.ovi/.ozi)';

  @override
  String get engineDescEup => 'EUPHONY de FM Towns — FM YM2612 + PCM (.eup)';

  @override
  String get engineDescMac => 'Lossless .ape';

  @override
  String get engineDescVgmstream =>
      'Formatos de audio de videojuegos en streaming (más de 700, incl. .rrds)';

  @override
  String get engineDescMiniaudio =>
      'PCM/MP3/FLAC/OGG — decodificador de reserva';

  @override
  String browseCountSongs(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$loaded / $total canciones',
      one: '$loaded / 1 canción',
    );
    return '$_temp0';
  }

  @override
  String browseCountAlbums(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$loaded / $total álbumes',
      one: '$loaded / 1 álbum',
    );
    return '$_temp0';
  }

  @override
  String browseCountArtists(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$loaded / $total artistas',
      one: '$loaded / 1 artista',
    );
    return '$_temp0';
  }

  @override
  String browseLoadedSongs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n canciones',
      one: '$n canción',
    );
    return '$_temp0';
  }

  @override
  String browseLoadedAlbums(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n álbumes',
      one: '$n álbum',
    );
    return '$_temp0';
  }

  @override
  String browseLoadedArtists(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n artistas',
      one: '$n artista',
    );
    return '$_temp0';
  }

  @override
  String browseGroupsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n grupos',
      one: '$n grupo',
    );
    return '$_temp0';
  }

  @override
  String get browseCountries => 'Países';

  @override
  String browseCountriesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n países',
      one: '$n país',
    );
    return '$_temp0';
  }

  @override
  String get browseFoldersCard => 'Carpetas';

  @override
  String get featuredTitle => 'Destacado hoy';

  @override
  String featuredPartyNow(String party) {
    return '$party se está celebrando ahora mismo — podios de ediciones anteriores';
  }

  @override
  String featuredPartyStartsIn(int days, String party) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          '$party empieza dentro de $days días — podios de ediciones anteriores',
      one: '$party empieza mañana — podios de ediciones anteriores',
    );
    return '$_temp0';
  }

  @override
  String featuredPartySeason(String series) {
    return 'Temporada de $series — podios de ediciones anteriores';
  }

  @override
  String featuredMonthReleased(String month, String year) {
    return 'Publicado en $month de $year';
  }

  @override
  String featuredAnniversaryYearsAgo(int age, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: 'Hace $age años: los juegos de $year',
      one: 'Hace un año: los juegos de $year',
    );
    return '$_temp0';
  }

  @override
  String featuredMonthDecade(String decade) {
    return 'Los años $decade';
  }

  @override
  String featuredAnniversaryAge(int age, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: 'Hace $age años: los juegos de $year',
      one: 'Hace un año: los juegos de $year',
    );
    return '$_temp0';
  }

  @override
  String featuredMonthHeader(String month) {
    return 'Lanzados en $month';
  }

  @override
  String get featuredAnniversaryHeader => 'Aniversarios';

  @override
  String get featuredBirthdayHeader => 'Cumpleaños de hoy';

  @override
  String get featuredBirthdayWeekHeader => 'Cumpleaños de la semana';

  @override
  String featuredBirthdayWeekHeaderRange(
      String header, String start, String end) {
    return '$header ($start – $end)';
  }

  @override
  String featuredBirthdayWeekArtist(String artist) {
    return 'Cumpleaños de $artist esta semana';
  }

  @override
  String featuredGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listas',
      one: '$count lista',
    );
    return '$_temp0';
  }

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get netErrorOffline =>
      'Estás sin conexión. La música descargada sigue sonando; el contenido en línea volverá con la conexión.';

  @override
  String get netErrorSlow =>
      'El servidor tarda demasiado en responder: la red puede ser inestable o el servidor estar saturado. Se recargará solo en cuanto responda.';

  @override
  String get netErrorServer =>
      'El servidor tiene problemas en este momento. Inténtalo de nuevo en un momento.';

  @override
  String get netErrorGeneric =>
      'No se pudo cargar este contenido. Inténtalo de nuevo en un momento.';

  @override
  String get netBannerOffline =>
      'Sin conexión: la música descargada sigue disponible';

  @override
  String get netBannerSlow => 'El servidor no responde: reintento automático';

  @override
  String get commonOptions => 'Opciones';

  @override
  String get commonDownload => 'Descargar';

  @override
  String get commonDeleteDownload => 'Eliminar la descarga';

  @override
  String get commonAddToPlaylist => 'Añadir a la lista de reproducción';

  @override
  String get commonPlayNext => 'Reproducir a continuación';

  @override
  String get commonAddToQueueEnd => 'Añadir al final de la cola';

  @override
  String get commonAddToFavorites => 'Añadir a favoritos';

  @override
  String get commonRemoveFromFavorites => 'Quitar de favoritos';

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
  String get subsongDeleteDownloadTitle => '¿Eliminar esta descarga?';

  @override
  String subsongDeleteDownloadBody(String path) {
    return 'Se eliminarán el archivo y sus entradas locales (historial, pistas).\n\n$path';
  }

  @override
  String get subsongReadTracksFailed => 'No se han podido leer las pistas';

  @override
  String subsongTrackNumber(int number) {
    return 'Pista $number';
  }

  @override
  String get subsongDefaultTrack => 'Pista predeterminada';

  @override
  String subsongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subcanciones',
      one: '$count subcanción',
    );
    return '$_temp0';
  }

  @override
  String get subsongPlayAll => 'Reproducir todo';

  @override
  String get albumDownloading => 'Descargando el álbum…';

  @override
  String albumDownloadingProgress(int done, int total) {
    return 'Descargando el álbum… ($done/$total)';
  }

  @override
  String get albumDownloadToSeeTracks =>
      'Descarga el álbum para ver sus pistas';

  @override
  String get albumNotDownloadedHint =>
      'Álbum no descargado — inicia la reproducción para descargarlo';

  @override
  String albumTrackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas',
      one: '$count pista',
    );
    return '$_temp0';
  }

  @override
  String playChoiceSkippedShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cortas omitidas',
      one: '$count corta omitida',
    );
    return '$_temp0';
  }

  @override
  String get albumLoadingInfo => 'Cargando los detalles…';

  @override
  String albumAka(String label) {
    return 'aka $label';
  }

  @override
  String get albumPlayAlbum => 'Reproducir el álbum';

  @override
  String libraryItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '$count elemento',
    );
    return '$_temp0';
  }

  @override
  String get libraryDownloadFromSearchFirst =>
      'Reproduce esta pista desde la búsqueda para descargarla primero';

  @override
  String get libraryAddedTrack => 'Pista añadida a tu biblioteca';

  @override
  String get libraryAddedAlbum => 'Álbum añadido a tu biblioteca';

  @override
  String get libraryAddedArtist => 'Artista añadido a tu biblioteca';

  @override
  String get libraryRemovedTrack => 'Pista quitada de tu biblioteca';

  @override
  String get libraryRemovedAlbum => 'Álbum quitado de tu biblioteca';

  @override
  String get libraryRemovedArtist => 'Artista quitado de tu biblioteca';

  @override
  String get libraryImportBeforeAddTitle => '¿Importar primero?';

  @override
  String get libraryImportBeforeAddBody =>
      'Este archivo se reproduce desde una ubicación temporal que el sistema puede vaciar. ¿Importarlo a tu biblioteca local para que la entrada perdure?';

  @override
  String get libraryImportBeforeAddArchiveBody =>
      'Esta pista viene de un archivo comprimido abierto en una caché temporal. Se importará el archivo completo a tu biblioteca local, con sus archivos acompañantes.';

  @override
  String get libraryAddNeedsCatalogueId =>
      'No se puede añadir esta pista: su identificador de catálogo se desconoce en este dispositivo.';

  @override
  String songTilePlayFailed(String message) {
    return 'No se ha podido reproducir: $message';
  }

  @override
  String downloadFailed(String label) {
    return 'Descarga fallida — $label';
  }

  @override
  String downloadInProgress(String label) {
    return 'Descargando — $label';
  }

  @override
  String get downloadsTitle => 'Descargas';

  @override
  String get downloadsEmpty => 'No hay descargas pendientes';

  @override
  String get downloadsPause => 'Pausar';

  @override
  String get downloadsResume => 'Reanudar';

  @override
  String get downloadsCancel => 'Cancelar la descarga';

  @override
  String get downloadsClear => 'Quitar todo';

  @override
  String get downloadsPausedBanner =>
      'Descargas en pausa — el archivo actual termina primero';

  @override
  String downloadInProgressPct(String label, int percent) {
    return 'Descargando — $label $percent %';
  }

  @override
  String get miniPlayerQueue => 'Lista de reproducción';

  @override
  String get miniPlayerHideQueue => 'Ocultar la lista de reproducción';

  @override
  String get transportShuffle => 'Reproducción aleatoria';

  @override
  String get transportShuffleOn => 'Reproducción aleatoria activada';

  @override
  String get transportLoopOff => 'Repetición desactivada';

  @override
  String get transportLoopQueue => 'Repetición: cola';

  @override
  String get transportLoopTrack => 'Repetición: pista actual';

  @override
  String get vizStereo => 'Estéreo';

  @override
  String get vizSpectrum => 'Espectro';

  @override
  String get vizVoices => 'Voces';

  @override
  String get vizNotes => 'Notas';

  @override
  String get vizPiano => 'Piano';

  @override
  String get vizPatterns => 'Patrones';

  @override
  String get patternScrollMode => 'Modo de desplazamiento';

  @override
  String get patternSmoothScroll => 'Desplazamiento suave';

  @override
  String get patternPinnedRow => 'Fila activa fijada';

  @override
  String get patternVolumeBars => 'Barras de volumen';

  @override
  String get patternColorScheme => 'Esquema de color';

  @override
  String get patternSize => 'Tamaño';

  @override
  String get patternColumns => 'Columnas';

  @override
  String get patternColumnsAll => 'Completo';

  @override
  String get patternColumnsNoteInstr => 'Reducido';

  @override
  String get patternColumnsNote => 'Mínimo';

  @override
  String get vizClose => 'Cerrar el visualizador';

  @override
  String get vizFullscreen => 'Pantalla completa';

  @override
  String get vizExitFullscreen => 'Salir de la pantalla completa';

  @override
  String get vizPrevPreset => 'Preset anterior';

  @override
  String get vizNextPreset => 'Preset siguiente';

  @override
  String get vizProjectmUnavailable => 'projectM no disponible';

  @override
  String get voicesTitle => 'Voces';

  @override
  String get voicesSpeed => 'Velocidad';

  @override
  String get voicesSpeedNormal => 'Velocidad normal';

  @override
  String get voicesSpeedNative => 'Tempo del motor — tono sin cambios';

  @override
  String get voicesSpeedResampled => 'Remuestreado — el tono también cambia';

  @override
  String get voicesNone => 'No hay voces para esta pista.';

  @override
  String get voicesLongPressSolo => 'pulsación larga = solo';

  @override
  String get voicesMuteAll => 'Silenciar todo';

  @override
  String get voicesUnmuteAll => 'Activar todo';

  @override
  String get voicesStereoOutput => 'Salida estéreo';

  @override
  String get voicesLeft => 'Izquierda';

  @override
  String get voicesRight => 'Derecha';

  @override
  String get enginesFormatsTitle => 'Formatos reproducibles';

  @override
  String enginesFormatsSummary(int formats, int engines) {
    return '$formats formatos reproducibles, repartidos en $engines motores de reproducción.';
  }

  @override
  String enginesLicenseFormats(String license, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count formatos',
      one: '$count formato',
    );
    return '$license · $_temp0';
  }

  @override
  String stilCoverOf(String title, String artist) {
    return 'Versión de $title de $artist';
  }

  @override
  String stilCover(String work) {
    return 'Versión de $work';
  }

  @override
  String get playerQueue => 'Cola';

  @override
  String get queueEdit => 'Editar';

  @override
  String get queueEditDone => 'Listo';

  @override
  String get queueClear => 'Vaciar la cola';

  @override
  String get queueAutoplayOn =>
      'Reproducción automática activada: pistas similares siguen a la cola';

  @override
  String get queueAutoplayOff => 'Reproducción automática desactivada';

  @override
  String get queueAutoplayRow => 'Añadida por la reproducción automática';

  @override
  String get queueRadioRow => 'Añadida por la radio';

  @override
  String get queueClearConfirmTitle => '¿Vaciar la cola?';

  @override
  String get queueClearConfirmBody =>
      'Se vaciará la cola y se detendrá la reproducción.';

  @override
  String get queueClearConfirm => 'Vaciar';

  @override
  String get queueRemoveSelected => 'Quitar selección';

  @override
  String get queueRemoveTrack => 'Quitar de la cola';

  @override
  String get queueReorder => 'Reordenar';

  @override
  String get playerArtwork => 'Portada';

  @override
  String get playerVisualizer => 'Visualizador';

  @override
  String get playerVoices => 'Voces';

  @override
  String get playerTrackInfo => 'Info de la pista';

  @override
  String get playerShowQueue => 'Lista de reproducción';

  @override
  String get playerHideQueue => 'Ocultar la lista de reproducción';

  @override
  String get playerNoTrackInfo => 'No hay información disponible.';

  @override
  String get playerViewSubsongs => 'Ver las subcanciones';

  @override
  String get playerViewAlbum => 'Ver el álbum';

  @override
  String get playerViewArtist => 'Ver el artista';

  @override
  String get playerAddToPlaylist => 'Añadir a la lista de reproducción';

  @override
  String get playerEngineSettings => 'Ajustes del motor';

  @override
  String get queueAddToPlaylist => 'Añadir la cola a una lista';

  @override
  String get playerMoreOptions => 'Más opciones';

  @override
  String get playerClose => 'Cerrar';

  @override
  String get playerCancel => 'Cancelar';

  @override
  String get playerDelete => 'Eliminar';

  @override
  String get playerAddFavorite => 'Añadir a favoritos';

  @override
  String get playerRemoveFavorite => 'Quitar de favoritos';

  @override
  String get playerAddToLibrary => 'Añadir a la biblioteca';

  @override
  String get playerRemoveFromLibrary => 'Quitar de la biblioteca';

  @override
  String get playerAddedToLibrary => 'Pista añadida a la biblioteca';

  @override
  String get playerRemovedFromLibrary => 'Pista quitada de la biblioteca';

  @override
  String get playerDeleteDownload => 'Eliminar la descarga';

  @override
  String get playerRedownload => 'Volver a descargar el archivo';

  @override
  String get playerRedownloadUnavailable =>
      'Volver a descargar no disponible para este archivo';

  @override
  String get playerDeleteDownloadTitle => '¿Eliminar la descarga?';

  @override
  String playerDeleteDownloadBody(String path) {
    return 'Se eliminarán el archivo y sus entradas locales (historial, pistas).\n\n$path';
  }

  @override
  String get homeYourTrends => 'Tus tendencias';

  @override
  String get homeYourAllTimeTop => 'Tu top de todos los tiempos';

  @override
  String get homeTrending => 'Tendencias';

  @override
  String get homeFeaturedPlaylists => 'Listas destacadas';

  @override
  String get homeAllTimeTop => 'Top de todos los tiempos';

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
      other: '$n reproducciones',
      one: '$n reproducción',
    );
    return '$_temp0';
  }

  @override
  String homeTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pistas',
      one: '$n pista',
    );
    return '$_temp0';
  }

  @override
  String get homePlaylistUnreadable => 'Lista vacía o ilegible';

  @override
  String get homeExtractingArchive => 'Extrayendo el archivo…';

  @override
  String get homeArchiveEmpty => 'No hay archivos reproducibles en el archivo';

  @override
  String get homeNothingPlayable => 'Nada reproducible en la selección';

  @override
  String get homeAlbumLoadFailed => 'No se ha podido cargar este álbum';

  @override
  String get homeSongLoadFailed => 'No se ha podido cargar esta pista';

  @override
  String get navStats => 'Estadísticas';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get playlistMoveUp => 'Mover a la carpeta superior';

  @override
  String playlistFolderPlaylistCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n listas',
      one: '$n lista',
    );
    return '$_temp0';
  }

  @override
  String playlistFolderSubfolderCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n subcarpetas',
      one: '$n subcarpeta',
    );
    return '$_temp0';
  }

  @override
  String get playlistDeleteFolderContentsHeader =>
      'Esta carpeta y todo su contenido se eliminarán permanentemente:';

  @override
  String get playlistDeleteFolderEmptyBody => 'Esta carpeta se eliminará.';

  @override
  String get playlistFolderRoot => 'Raíz';

  @override
  String get playlistMoveToFolder => 'Mover a una carpeta';

  @override
  String playlistDeleteTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get playlistDeleteBody => 'Esta lista se eliminará permanentemente.';

  @override
  String get playlistRenameFolderTitle => 'Renombrar carpeta';

  @override
  String get playlistClearFavorites => 'Eliminar todos los favoritos';

  @override
  String get playlistClearFavoritesTitle => '¿Eliminar todos los favoritos?';

  @override
  String get playlistClearFavoritesBody =>
      'Perderás todos tus temas favoritos. No se puede deshacer.';

  @override
  String get playlistRemoveFromLibrary => 'Quitar de la biblioteca';

  @override
  String get playlistServerReadOnly => 'Lista del servidor · solo lectura';

  @override
  String get navAbout => 'Acerca de';

  @override
  String get navMore => 'Más';

  @override
  String get shellAlbumQueuedAtEnd => 'Álbum añadido al final de la cola';

  @override
  String get shellAlbumQueuedNext => 'El álbum se reproducirá a continuación';

  @override
  String get shellAddingToQueue => 'Añadiendo a la cola…';

  @override
  String get shellAddingNext => 'Añadiendo para reproducir a continuación…';

  @override
  String shellDownloadFailed(String error) {
    return 'Error en la descarga: $error';
  }

  @override
  String shellTracksQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas añadidas a la cola',
      one: '$count pista añadida a la cola',
    );
    return '$_temp0';
  }

  @override
  String shellTrackQueuedAtEnd(String title) {
    return '\"$title\" añadido al final de la cola';
  }

  @override
  String shellTrackQueuedNext(String title) {
    return '\"$title\" se reproducirá a continuación';
  }

  @override
  String shellDownloadFailedSkipping(String title) {
    return 'Descarga fallida: $title — pasando a la pista siguiente';
  }

  @override
  String get shellNetworkUnavailable =>
      'Reproducción detenida: la red parece no estar disponible.';

  @override
  String get statsTitle => 'Estadísticas';

  @override
  String statsPeriodDays(int n) {
    return '$n días';
  }

  @override
  String get statsPeriodThisYear => 'Este año';

  @override
  String get statsPeriodAll => 'Todo';

  @override
  String get statsByMonthOrYear => 'Por mes / año…';

  @override
  String get statsByYear => 'Por año';

  @override
  String get statsByMonth => 'Por mes';

  @override
  String get statsPlaysLabel => 'Reproducciones';

  @override
  String get statsTracksLabel => 'Pistas';

  @override
  String get statsArtistsLabel => 'Artistas';

  @override
  String get statsAlbumsLabel => 'Álbumes';

  @override
  String get statsListenTime => 'Tiempo de escucha';

  @override
  String get statsByCollection => 'Por colección';

  @override
  String get statsByFormat => 'Por formato';

  @override
  String get statsByEngine => 'Por motor';

  @override
  String get statsPlaylistsLabel => 'Listas';

  @override
  String get statsLocalFilesSection => 'Archivos descargados';

  @override
  String get statsFilesLabel => 'Archivos';

  @override
  String get statsSpaceLabel => 'Espacio en disco';

  @override
  String get statsNoPlaysInPeriod => 'Ninguna reproducción en este periodo';

  @override
  String get statsNoPlays => 'Ninguna reproducción';

  @override
  String get statsTopTracks => 'Top de pistas';

  @override
  String get statsTopAlbums => 'Top de álbumes';

  @override
  String get statsTopArtists => 'Top de artistas';

  @override
  String statsTopTracksIn(String period) {
    return 'Top de pistas — $period';
  }

  @override
  String statsTopAlbumsIn(String period) {
    return 'Top de álbumes — $period';
  }

  @override
  String statsTopArtistsIn(String period) {
    return 'Top de artistas — $period';
  }

  @override
  String get statsSeeAll => 'Ver todo';

  @override
  String statsPlays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reproducciones',
      one: '$n reproducción',
    );
    return '$_temp0';
  }

  @override
  String statsTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pistas',
      one: '$n pista',
    );
    return '$_temp0';
  }

  @override
  String statsChartMax(int n) {
    return 'máx. $n';
  }

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonCreate => 'Crear';

  @override
  String get commonOk => 'OK';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonRename => 'Renombrar';

  @override
  String get commonSort => 'Ordenar';

  @override
  String get commonPlayAll => 'Reproducir todo';

  @override
  String get sortName => 'Nombre';

  @override
  String get sortTitle => 'Título';

  @override
  String get sortArtist => 'Artista';

  @override
  String get sortAlbum => 'Álbum';

  @override
  String get sortDateAdded => 'Fecha de adición';

  @override
  String get sortDateModified => 'Fecha de modificación';

  @override
  String get commonClear => 'Borrar';

  @override
  String get sortRecentlyModified => 'Modificadas recientemente';

  @override
  String get sortCreationDate => 'Fecha de creación';

  @override
  String get playlistNameHint => 'Nombre';

  @override
  String get playlistNew => 'Nueva lista de reproducción';

  @override
  String get playlistNewFolder => 'Nueva carpeta';

  @override
  String get playlistNewTooltip => 'Nueva lista / carpeta';

  @override
  String get playlistAddTo => 'Añadir a la lista de reproducción';

  @override
  String playlistAddToN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Añadir a $n listas',
      one: 'Añadir a $n lista',
    );
    return '$_temp0';
  }

  @override
  String get playlistSelectOne => 'Selecciona una lista de reproducción';

  @override
  String get playlistFilterHint => 'Filtrar las listas…';

  @override
  String get playlistSearchHint => 'Buscar una lista…';

  @override
  String get playlistNoMatch => 'Ninguna lista coincide';

  @override
  String get playlistNoneCreateHint => 'Ninguna lista — crea una con +';

  @override
  String playlistTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pistas',
      one: '$n pista',
      zero: 'Ninguna pista',
    );
    return '$_temp0';
  }

  @override
  String get playlistDuplicatesTitle => 'Ya están';

  @override
  String playlistDuplicatesBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n elementos ya están en las listas seleccionadas.',
      one: '$n elemento ya está en las listas seleccionadas.',
    );
    return '$_temp0';
  }

  @override
  String get playlistSkipDuplicates => 'Ignorar los duplicados';

  @override
  String get playlistAddAgain => 'Añadir de nuevo';

  @override
  String playlistTracksAdded(int n, int m) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pistas añadidas',
      one: '$n pista añadida',
    );
    String _temp1 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m listas',
      one: '$n lista',
    );
    return '$_temp0 a $_temp1';
  }

  @override
  String playlistAddFailed(String error) {
    return 'No se ha podido añadir: $error';
  }

  @override
  String get playlistRenameTitle => 'Renombrar la lista de reproducción';

  @override
  String playlistDeleteFolderTitle(String name) {
    return '¿Eliminar la carpeta “$name”?';
  }

  @override
  String get playlistDeleteFolderBody => 'Su contenido pasa al nivel superior.';

  @override
  String get playlistEmpty => 'Lista vacía';

  @override
  String get trackOptionsAddToLibrary => 'Añadir a la biblioteca';

  @override
  String get trackOptionsRemoveFromLibrary => 'Quitar de la biblioteca';

  @override
  String get trackOptionsAddedToLibrary => 'Pista añadida a la biblioteca';

  @override
  String get trackOptionsRemovedFromLibrary => 'Pista quitada de la biblioteca';

  @override
  String get trackOptionsViewAlbum => 'Ver el álbum';

  @override
  String get trackOptionsViewArtist => 'Ver el artista';

  @override
  String get trackOptionsPlayNow => 'Reproducir ahora';

  @override
  String get trackOptionsPlayNext => 'Reproducir a continuación';

  @override
  String get trackOptionsAddToQueueEnd => 'Añadir al final de la cola';

  @override
  String get trackOptionsPlayLast => 'Reproducir al final';

  @override
  String get trackOptionsDeleteDownload => 'Eliminar la descarga';

  @override
  String get trackOptionsDeleteDownloadTitle => '¿Eliminar esta descarga?';

  @override
  String trackOptionsDeleteDownloadBody(String path) {
    return 'Se eliminarán el archivo y sus entradas locales (historial, pistas).\n\n$path';
  }

  @override
  String get trackOptionsDownloadDeleted => 'Descarga eliminada';

  @override
  String get trackOptionsAddToFavorites => 'Añadir a favoritos';

  @override
  String get trackOptionsRemoveFromFavorites => 'Quitar de favoritos';

  @override
  String get trackOptionsAlbumAddedToFavorites => 'Álbum añadido a favoritos';

  @override
  String get trackOptionsAlbumRemovedFromFavorites =>
      'Álbum quitado de favoritos';

  @override
  String get trackOptionsAlbumNotDownloaded =>
      'Álbum no descargado — no hay nada que eliminar';

  @override
  String get trackOptionsDeleteAlbumTitle => '¿Eliminar el álbum descargado?';

  @override
  String trackOptionsDeleteAlbumBody(String dir) {
    return 'Se eliminarán la carpeta y todas sus entradas locales (pistas, historial).\n\n$dir';
  }

  @override
  String get trackOptionsAlbumDeleted =>
      'Álbum eliminado del almacenamiento local';

  @override
  String get trackOptionsRedownloadAlbum => 'Volver a descargar el álbum';

  @override
  String get trackOptionsRedownloadAlbumSubtitle =>
      'Reescribe los archivos Y las entradas locales';

  @override
  String get trackOptionsDeleteAlbumFiles => 'Eliminar los archivos del álbum';

  @override
  String get trackOptionsDeleteAlbumFilesSubtitle =>
      'Carpeta descargada + entradas locales (historial)';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsGeneralSubtitle => 'Tema';

  @override
  String get settingsVisualisation => 'Visualización';

  @override
  String get settingsVisualisationSubtitle => 'Osciloscopios, portada de fondo';

  @override
  String get settingsPlayback => 'Reproducción';

  @override
  String get settingsPlaybackSubtitle => 'Bucles, fundido, silencio';

  @override
  String get settingsEngines => 'Motores';

  @override
  String get settingsEnginesSubtitle => 'libopenmpt, NSF, GBS, MIDI';

  @override
  String get settingsData => 'Datos';

  @override
  String get settingsDataSubtitle => 'Identificador, historial, restablecer';

  @override
  String get settingsBackupExport => 'Exportar una copia de seguridad';

  @override
  String get settingsBackupExportSubtitle =>
      'Guarda tu biblioteca, listas y ajustes en un archivo';

  @override
  String get settingsBackupImport => 'Importar una copia de seguridad';

  @override
  String get settingsBackupImportSubtitle =>
      'Restaura tus datos desde un archivo de copia de seguridad';

  @override
  String get settingsBackupExportFailed =>
      'Error al exportar la copia de seguridad';

  @override
  String get settingsBackupImportConfirmTitle =>
      '¿Importar la copia de seguridad?';

  @override
  String get settingsBackupImportConfirmBody =>
      'Esto reemplaza tu biblioteca, listas y ajustes en este dispositivo. Los archivos descargados se conservan.';

  @override
  String get settingsBackupImportConfirm => 'Importar';

  @override
  String get settingsBackupImportedTitle => 'Copia de seguridad importada';

  @override
  String get settingsBackupImportedBody =>
      'Tus datos se han restaurado. Reinicia la app para aplicarlo todo.';

  @override
  String get settingsBackupTooNew =>
      'Esta copia se creó con una versión más reciente de la app';

  @override
  String get settingsBackupInvalid =>
      'No es una copia de seguridad de Rewamp válida';

  @override
  String get settingsBackupImportFailed =>
      'Error al importar la copia de seguridad';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsAboutSubtitle => 'Créditos y licencias';

  @override
  String get settingsCreditsSubtitle => 'Bibliotecas, datos y componentes';

  @override
  String get settingsSupport => 'Contacto y soporte';

  @override
  String get settingsSupportSubtitle => 'Contáctanos, sitio web';

  @override
  String get settingsSupportEmail => 'Enviar un correo';

  @override
  String get settingsSupportEmailSubtitle => 'Pregunta, error o sugerencia';

  @override
  String get settingsSupportEmailSubject => 'Rewamp — soporte';

  @override
  String get settingsSupportEmailIntro =>
      'Describe arriba tu pregunta, error o sugerencia. La información de abajo nos ayuda a ayudarte.';

  @override
  String get settingsSupportWebsite => 'Sitio web';

  @override
  String get settingsDonation => 'Apoyar Rewamp';

  @override
  String get settingsDonationSubtitle => 'Una propina, si te apetece';

  @override
  String get settingsDonationBlurb =>
      'Rewamp es gratis y sin anuncios — un trabajo hecho con pasión dedicado a preservar la cultura demoscene y retro. Las propinas ayudan a financiar el desarrollo de la app y a cubrir los costes de alojamiento de la base de datos. Sin obligación: si la app te gusta, un pequeño gesto siempre se agradece.';

  @override
  String get settingsDonationFloppy => 'Un disquete';

  @override
  String get settingsDonationCartridge => 'Un cartucho';

  @override
  String get settingsDonationBox => 'Un juego en caja';

  @override
  String get settingsDonationCustom => 'Elegir un importe';

  @override
  String get settingsCancel => 'Cancelar';

  @override
  String get settingsOk => 'OK';

  @override
  String get settingsDelete => 'Eliminar';

  @override
  String get settingsReset => 'Restablecer';

  @override
  String get settingsRenew => 'Renovar';

  @override
  String get settingsOff => 'Off';

  @override
  String get settingsOn => 'On';

  @override
  String get settingsAuto => 'Auto';

  @override
  String get settingsInfinite => 'Infinito';

  @override
  String get settingsDefault => 'Por defecto';

  @override
  String get settingsCoreNoScope => 'sin osciloscopio';

  @override
  String get settingsNone => 'Ninguno';

  @override
  String get settingsLevelLow => 'Bajo';

  @override
  String get settingsLevelHigh => 'Alto';

  @override
  String get settingsStereo => 'Estéreo';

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
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsArtworkTintTitle => 'Teñir el reproductor con la portada';

  @override
  String get settingsArtworkTintSubtitle =>
      'El reproductor adopta el color dominante de la portada';

  @override
  String get settingsGlassEffectTitle => 'Efecto liquid glass';

  @override
  String get settingsGlassEffectSubtitle =>
      'Lente y desenfoque en las barras inferiores — desactívalo en dispositivos lentos';

  @override
  String get settingsSkipIntroTitle => 'Omitir la intro al iniciar';

  @override
  String get settingsSkipIntroSubtitle =>
      'Abrir la app directamente, sin la animación';

  @override
  String get settingsResetSection => 'Restablecer esta sección';

  @override
  String get settingsResetEngine => 'Restablecer este motor';

  @override
  String get settingsResetChoices => 'Restablecer estas opciones';

  @override
  String get settingsResetToDefault => 'Valor por defecto';

  @override
  String get settingsStartInVizTitle => 'Iniciar en modo visualizador';

  @override
  String get settingsStartInVizSubtitle =>
      'El reproductor se abre en los osciloscopios en lugar de la portada';

  @override
  String get settingsVoiceGridTitle => 'Cuadrícula del osciloscopio de voces';

  @override
  String get settingsVoiceGridSubtitle =>
      'Muestra los bordes que separan cada voz';

  @override
  String get settingsKeepAwakeTitle => 'Mantener la pantalla encendida';

  @override
  String get settingsKeepAwakeSubtitle =>
      'Mientras se muestra un visualizador, la pantalla no se atenúa ni se bloquea';

  @override
  String get settingsVoiceNamesTitle => 'Nombre de las voces';

  @override
  String get settingsVoiceNamesSubtitle =>
      'Muestra el nombre de cada voz dentro de su marco';

  @override
  String get settingsLineThickness => 'Grosor del trazo';

  @override
  String get settingsScopeVoiceColor => 'Osciloscopio de voces';

  @override
  String get settingsStereoColors => 'Estéreo: colores';

  @override
  String get settingsStereoMono => 'Mono';

  @override
  String get settingsStereoBi => 'Bi';

  @override
  String get settingsStereoMonoColor => 'Estéreo (mono)';

  @override
  String get settingsStereoLeftColor => 'Estéreo izquierda';

  @override
  String get settingsStereoRightColor => 'Estéreo derecha';

  @override
  String get settingsNotePalette => 'Paleta de colores';

  @override
  String get settingsNoteBoxStyle => 'Estilo de los bloques';

  @override
  String get settingsNoteStyleFlat => 'Flat';

  @override
  String get settingsNoteStyleBox => 'Box';

  @override
  String get settingsVizAll => 'Todos los visualizadores';

  @override
  String get settingsVizScopes => 'Osciloscopios (estéreo y por voz)';

  @override
  String get settingsVizFrameRate => 'Fotogramas por segundo';

  @override
  String get settingsVizFrameRateScreen => 'Pantalla';

  @override
  String settingsValueFps(int value) {
    return '$value fps';
  }

  @override
  String get settingsCrtSpeed => 'Intensidad / velocidad';

  @override
  String get settingsArtworkOpacity => 'Opacidad de la portada de fondo';

  @override
  String get settingsProjectMTitle => 'Ajustes de projectM';

  @override
  String get settingsProjectMSubtitle =>
      'Presets, transiciones, calidad, mesh…';

  @override
  String get settingsNotifyTrackTitle => 'Notificaciones al cambiar de pista';

  @override
  String get settingsNotifyTrackSubtitle =>
      'Notificación del sistema con el título de la nueva pista';

  @override
  String get settingsSilenceDetection => 'Detección de silencio';

  @override
  String get settingsCrossfade => 'Fundido cruzado';

  @override
  String get localActionPlay => 'Reproducir archivos o una carpeta';

  @override
  String get localActionImport => 'Importar archivos o una carpeta';

  @override
  String localOpsImporting(String name) {
    return 'Importando $name…';
  }

  @override
  String get localOpsImportingSelection =>
      'Importando los archivos seleccionados…';

  @override
  String localOpsDeleting(String name) {
    return 'Eliminando $name…';
  }

  @override
  String get localOpsPhaseCopying => 'copiando';

  @override
  String get localOpsPhaseExtracting => 'extrayendo';

  @override
  String get localOpsPhaseRegistering => 'añadiendo a la biblioteca';

  @override
  String get localOpsPhaseDeleting => 'eliminando archivos';

  @override
  String localOpsScanning(String name) {
    return 'Analizando $name…';
  }

  @override
  String get localOpsPhaseScanning => 'listando archivos';

  @override
  String get linkedRootsSection => 'Carpetas vinculadas';

  @override
  String get linkedRootAppFolder => 'Carpeta de Rewamp (app Archivos)';

  @override
  String get linkedRootAppFolderHint =>
      'Pon tus archivos en la app Archivos › En mi iPhone › Rewamp, o cópialos desde un ordenador con el Finder. Se reproducen desde ahí, no se copia nada.';

  @override
  String get linkedRootsLink => 'Vincular una carpeta…';

  @override
  String get linkedRootsLinkSubtitle =>
      'Se reproduce desde donde está, no se copia nada';

  @override
  String linkedRootsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '$count archivo',
      zero: 'Ningún archivo listado todavía',
    );
    return '$_temp0';
  }

  @override
  String get linkedRootUnavailable => 'No disponible ahora mismo';

  @override
  String get linkedRootRescan => 'Actualizar';

  @override
  String get linkedRootRename => 'Cambiar nombre';

  @override
  String get linkedRootUnlink => 'Desvincular';

  @override
  String get linkedRootUnlinkConfirmTitle => '¿Desvincular esta carpeta?';

  @override
  String get linkedRootUnlinkConfirmBody =>
      'No se elimina nada del disco. Sus favoritos y entradas de playlist se conservan, atenuados hasta que se vuelva a vincular.';

  @override
  String get linkedRootEmpty =>
      'No hay archivos reproducibles en esta carpeta.';

  @override
  String get linkedRootSearchHint => 'Buscar en esta carpeta';

  @override
  String linkedRootSearchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coincidencias',
      one: '$count coincidencia',
      zero: 'Sin coincidencias',
    );
    return '$_temp0';
  }

  @override
  String get localImportFiles => 'Importar archivos';

  @override
  String get storageLocalImports => 'Importaciones locales';

  @override
  String get settingsVgmJapaneseTags => 'Etiquetas japonesas (GD3)';

  @override
  String get settingsVgmJapaneseTagsHelp =>
      'Prefiere los campos japoneses (título, juego, artista) de las etiquetas VGM cuando existen.';

  @override
  String get settingsVgmLoopFade => 'Fundido final en pistas con bucle';

  @override
  String get settingsVgmLoopFadeHelp =>
      'El formato VGM no prevé fundido: una pista con bucle lo reproduce dos veces y luego se desvanece durante este tiempo. Desactivado = corte seco. Las pistas sin bucle terminan tal cual.';

  @override
  String get localImportFolder => 'Importar una carpeta';

  @override
  String get localLibraryTitle => 'En este dispositivo';

  @override
  String get libraryOnAnotherDevice => 'En otro dispositivo';

  @override
  String get libraryHideElsewhere =>
      'Ocultar lo que no está en este dispositivo';

  @override
  String get localLibraryEmpty =>
      'Aún no hay importaciones locales. Usa «Importar archivos» o «Importar una carpeta» desde Inicio.';

  @override
  String queueLimitReached(int count) {
    return 'Cola limitada a los primeros $count temas';
  }

  @override
  String localDeleteTrackConfirm(String name) {
    return '¿Eliminar «$name»? Se borrarán el archivo y sus archivos asociados (carátula…).';
  }

  @override
  String localDeleteFolderConfirm(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Eliminar la carpeta «$name» y sus $count temas?',
      one: '¿Eliminar la carpeta «$name» y su $count tema?',
    );
    return '$_temp0';
  }

  @override
  String localImportDone(int count) {
    return '$count pista(s) importada(s) a la biblioteca';
  }

  @override
  String localImportDoneAlbums(int tracks, int albums) {
    return '$tracks pista(s) importada(s) — $albums álbum(es)';
  }

  @override
  String localImportFailed(String error) {
    return 'Error al importar: $error';
  }

  @override
  String get settingsCrossfadeHelp =>
      'Funde el final de cada pista con el inicio de la siguiente. En 0, la reproducción sigue sin pausas.';

  @override
  String get settingsMinSubsongSection => 'Subcanciones demasiado cortas';

  @override
  String get settingsMinSubsongTitle => 'Duración mínima';

  @override
  String get settingsMinSubsongHelp =>
      'Las subcanciones más cortas quedan fuera de la lista y de la cola: un archivo de juego suele tener más efectos de sonido que música. En 0 no se descarta nada; una duración desconocida nunca se considera corta.';

  @override
  String get localNewFolder => 'Nueva carpeta';

  @override
  String get localFolderName => 'Nombre de la carpeta';

  @override
  String get localRename => 'Renombrar';

  @override
  String get localMoveTo => 'Mover a…';

  @override
  String get localMove => 'Mover';

  @override
  String get localMoveNothing => 'No se movió nada';

  @override
  String get localNameInvalid => 'Nombre no válido';

  @override
  String get localNameTaken => 'Ese nombre ya está en uso';

  @override
  String get localMoveIntoItself =>
      'Una carpeta no se puede mover dentro de sí misma';

  @override
  String get localManageFailed => 'La operación falló';

  @override
  String subsongSkippedShort(int seconds) {
    return 'No se añade a la cola: menos de $seconds s (Ajustes → Reproducción)';
  }

  @override
  String get settingsAutoplaySection => 'Reproducción automática';

  @override
  String get settingsAutoplayTitle => 'Seguir reproduciendo tras la cola';

  @override
  String get settingsAutoplaySubtitle =>
      'Cuando la cola está por terminar, se le añaden pistas similares. El botón ∞ de la cola es el mismo ajuste.';

  @override
  String get settingsAutoplaySize => 'Pistas añadidas cada vez';

  @override
  String get settingsAutoplayMode => 'Cómo se eligen las pistas';

  @override
  String get settingsAutoplayModeAuto => 'Automático';

  @override
  String get settingsAutoplayModeAutoHint =>
      'Primero los mismos artistas, luego sus grupos, luego la misma colección.';

  @override
  String get settingsAutoplayModeArtist => 'Mismos artistas';

  @override
  String get settingsAutoplayModeArtistHint =>
      'Solo pistas de los artistas que acaban de sonar.';

  @override
  String get settingsAutoplayModeGroup => 'Mismos grupos';

  @override
  String get settingsAutoplayModeGroupHint =>
      'Pistas de los grupos a los que pertenecen esos artistas.';

  @override
  String get settingsAutoplayModeCollection => 'Misma colección';

  @override
  String get settingsAutoplayModeCollectionHint =>
      'Pistas al azar de la misma colección, primero la misma plataforma.';

  @override
  String get settingsAutoplayModeRecent => 'Escuchas recientes';

  @override
  String get settingsAutoplayModeRecentHint =>
      'Elegidas entre lo que has escuchado últimamente, no solo de la cola.';

  @override
  String get settingsQueuePrefetchSection => 'Descargas de la cola';

  @override
  String get settingsQueuePrefetchTitle => 'Descargar toda la cola';

  @override
  String get settingsQueuePrefetchSubtitle =>
      'Un archivo cada vez; la siguiente pista que falte empieza en cuanto llega la anterior. Desactivado: solo la pista siguiente.';

  @override
  String get settingsCdRipDeclickSection => 'Rips de CD';

  @override
  String get settingsCdRipDeclickTitle =>
      'Eliminar chasquidos al inicio de la pista';

  @override
  String get settingsCdRipDeclickSubtitle =>
      'Los rips de CD defectuosos (mp3, ape, ogg, flac…) suelen empezar con unas muestras corruptas. Se reparan hasta que suenan 200 ms de música real; después el filtro se aparta.';

  @override
  String get settingsSilenceSkipTitle =>
      'Pasar a la pista siguiente si hay silencio';

  @override
  String get settingsSilenceSkipSubtitle =>
      'Avanza automáticamente cuando la salida permanece en silencio';

  @override
  String get settingsSilenceDelay => 'Retardo de silencio';

  @override
  String get settingsDefaultDuration => 'Duración por defecto';

  @override
  String get settingsDefaultDurationHelp =>
      'Se aplica cuando una pista no indica ninguna duración conocida (sin etiqueta, sin metadatos del servidor) — evita que suene o se repita indefinidamente. Nunca se aplica a las pistas de Amiga (UADE), que tienen su propia base de datos de duraciones.';

  @override
  String get settingsForcedLoopHeader => 'Bucle / fundido forzados';

  @override
  String get settingsForcedLoopHelp =>
      'Algunos formatos repiten una sección concreta (VGM, módulos tracker…); otros no. \"Infinito\" ignora el final natural de la pista.';

  @override
  String get settingsForceLoopCount => 'Forzar el número de bucles';

  @override
  String get settingsLoopCount => 'Número de bucles';

  @override
  String get settingsForceFadeout => 'Forzar un fundido de salida';

  @override
  String get settingsFadeoutDuration => 'Duración del fundido';

  @override
  String get settingsResetEnginesTitle =>
      '¿Restablecer los ajustes de los motores?';

  @override
  String get settingsResetEnginesBody =>
      'Todos los ajustes de los motores volverán a sus valores por defecto.';

  @override
  String get settingsResetDefaultsTitle =>
      'Restablecer los valores por defecto';

  @override
  String get settingsResetDefaultsSubtitle => 'Todos los motores';

  @override
  String get settingsDefaultDecoders => 'Decodificadores por defecto';

  @override
  String get settingsDefaultDecodersSubtitle =>
      'Formatos que pueden reproducir varios motores';

  @override
  String get settingsDecodersHelp =>
      'Algunos formatos pueden reproducirse con varios motores. Elige cuál usar por defecto — los demás formatos se enrutan automáticamente.';

  @override
  String get settingsDecoderAmigaTrackers =>
      'Módulos de Amiga (mod, med, okt…)';

  @override
  String get settingsEngineOpenmptSubtitle => 'Trackers — MOD, XM, S3M, IT…';

  @override
  String get settingsEngineXmpSubtitle =>
      'Módulos que libopenmpt no lee — .musx, .liq, .fnk…';

  @override
  String get settingsEngineGmeSubtitle =>
      'SPC, VGM(gme), KSS, AY… — EQ, estéreo';

  @override
  String get settingsEngineNsfSubtitle =>
      'NES / NSF — calidad, filtros, opciones por chip';

  @override
  String get settingsEngineGbsSubtitle => 'Game Boy / GBS — filtro paso alto';

  @override
  String get settingsEngineMidiSubtitle => 'MIDI — SoundFont en uso';

  @override
  String get settingsEngineGsfSubtitle =>
      'GBA / GSF — interpolación, paso bajo, eco';

  @override
  String get settingsEngineUadeSubtitle =>
      'Amiga — panorámica, auriculares, ganancia, LED';

  @override
  String get settingsEngineSidSubtitle =>
      'C64 / SID — reloj, modelo, filtros ReSIDfp';

  @override
  String get settingsEngineAdplugSubtitle =>
      'AdLib OPL — modo armónico estéreo/surround';

  @override
  String get settingsEngineHeSubtitle => 'PSF / PS1-PS2 — SPU, reverb';

  @override
  String get settingsEngineVgmSubtitle =>
      'VGM / S98 / DRO — cores YM2612, OPL3, QSound…';

  @override
  String get settingsMasterVolume => 'Volumen maestro';

  @override
  String get settingsAmplification => 'Amplificación';

  @override
  String get settingsAmigaFilter => 'Filtro Amiga';

  @override
  String get settingsInterpolation => 'Interpolación';

  @override
  String get settingsPolyphony => 'Polifonía';

  @override
  String get settingsReverb => 'Reverberación';

  @override
  String get settingsChorus => 'Chorus';

  @override
  String get playbackMt32NoRoms =>
      'Este MIDI se escribió para un Roland MT-32. Sin sus ROM suena con la SoundFont, con los instrumentos adaptados a General MIDI — importa las ROM en Ajustes › Motores › Munt.';

  @override
  String get settingsMidiMt32ToGm => 'Adaptar los archivos MT-32';

  @override
  String get settingsMidiMt32ToGmSubtitle =>
      'Un MIDI escrito para Roland MT-32 numera sus programas según la lista del MT-32: traducidos a su equivalente General MIDI más cercano, suenan con instrumentos plausibles en vez de al azar.';

  @override
  String get settingsInterpNone => 'Ninguna';

  @override
  String get settingsInterpLinear => 'Lineal';

  @override
  String get settingsInterpCubic => 'Cúbica';

  @override
  String get settingsInterpSinc => 'Sinc (la mejor)';

  @override
  String get settingsStereoSeparation => 'Separación estéreo';

  @override
  String get settingsGmeSilenceSubtitle =>
      'Termina la pista cuando el motor detecta un silencio largo';

  @override
  String get settingsStereoDepth => 'Profundidad estéreo';

  @override
  String get settingsEqualizer => 'Ecualizador';

  @override
  String get settingsGmeEqSubtitle =>
      'AY, GBS, HES, KSS, NSF, NSFe, SAP, VGM — sin efecto en SPC';

  @override
  String get settingsBass => 'Graves';

  @override
  String get settingsTreble => 'Agudos';

  @override
  String get settingsAppliedLive =>
      'Se aplica de inmediato, incluso durante la reproducción.';

  @override
  String get settingsAppliedNextTrack =>
      'Se aplica a la siguiente pista cargada.';

  @override
  String get settingsSidEmulation => 'Emulación';

  @override
  String get settingsSidResidfp => 'ReSIDfp (preciso)';

  @override
  String get settingsSidLite => 'SIDLite (rápido)';

  @override
  String get settingsSidSampling => 'Muestreo';

  @override
  String get settingsSidSamplingInterp => 'Interpolación (rápida)';

  @override
  String get settingsSidSamplingResample => 'Resample (la mejor)';

  @override
  String get settingsSidClock => 'Reloj';

  @override
  String get settingsSidModel => 'Modelo de SID';

  @override
  String get settingsSidFilter => 'Filtro SID';

  @override
  String get settingsSidForceSecond => 'Forzar un 2.º SID';

  @override
  String get settingsSidSecondSubtitle => 'Temas 2SID en estéreo';

  @override
  String get settingsSidSecondAddr => 'Dirección del 2.º SID';

  @override
  String get settingsSidForceThird => 'Forzar un 3.er SID';

  @override
  String get settingsSidThirdAddr => 'Dirección del 3.er SID';

  @override
  String get settingsSidAutoFilter => 'Rango del filtro 6581 automático';

  @override
  String get settingsSidAutoFilterSubtitle =>
      'Valor recomendado según el autor del tema (tablas de sidplayfp)';

  @override
  String get settingsSid6581Range => 'Rango del filtro 6581';

  @override
  String get settingsSid6581Curve => 'Curva del filtro 6581';

  @override
  String get settingsSid8580Curve => 'Curva del filtro 8580';

  @override
  String get settingsSidNote =>
      'El filtro SID y las curvas se aplican en directo; emulación/muestreo/reloj/modelo/2.º-3.er SID en la siguiente pista.';

  @override
  String get settingsAudioOutput => 'Salida de audio';

  @override
  String get settingsAdplugNote =>
      'Surround: dos chips OPL ligeramente desafinados. Se aplica a la siguiente pista.';

  @override
  String get settingsHeSpuMain => 'Voces principales (SPU)';

  @override
  String get settingsHeSpuReverb => 'Reverb (SPU)';

  @override
  String get settingsNsfQuality => 'Calidad (nsfplay)';

  @override
  String get settingsNsfFade => 'Fundido final';

  @override
  String get settingsNsfFadeHelp =>
      'Fundido al final de la pista cuando el archivo no indica ninguno (un .m3u o un NSFe puede fijar el suyo). Cuenta en la duración de la pista. Desactivado = corte seco.';

  @override
  String get settingsGmeFadeHelp =>
      'Fundido al final de la pista, cuando el archivo no indica ninguno (un NSFe, un .m3u o la etiqueta de un SPC pueden fijar el suyo). Va después de la duración de la pista; un archivo sin duración suena 2:30. Desactivado = corte seco. Se aplica a la siguiente pista cargada.';

  @override
  String get settingsNezFadeHelp =>
      'Fundido al final de la pista. Los archivos HES y SGC no tienen duración: una pista dura lo que indica el catálogo, si no Reproducción → Duración por defecto, fundido incluido. Desactivado = corte seco. Se aplica a la siguiente pista cargada.';

  @override
  String get settingsEngineNezSubtitle => 'HES, SGC — fundido final';

  @override
  String get settingsLowpassFilter => 'Filtro paso bajo';

  @override
  String get settingsHighpassFilter => 'Filtro paso alto';

  @override
  String get settingsRegion => 'Región';

  @override
  String get settingsNsfRegionNtscForced => 'NTSC forzado';

  @override
  String get settingsNsfRegionPalForced => 'PAL forzado';

  @override
  String get settingsNsfRegionDendyForced => 'Dendy forzado';

  @override
  String get settingsNsfForceIrq => 'Forzar IRQ';

  @override
  String get settingsNsfApu1Title => '2A03 — pulses (APU1)';

  @override
  String get settingsNsfApu2Title => '2A03 — triangle / ruido / DPCM (APU2)';

  @override
  String get settingsNsfUnmuteOnReset => 'Reactivar el sonido al reiniciar';

  @override
  String get settingsNsfPhaseRefresh => 'Refrescar la fase';

  @override
  String get settingsNsfPhaseRefreshSubtitle =>
      'Reinicia la fase al escribir el periodo';

  @override
  String get settingsNsfNonlinearMixer => 'Mezcla no lineal';

  @override
  String get settingsNsfApu1NonlinearSubtitle =>
      'La mezcla real del 2A03 (si no, lineal)';

  @override
  String get settingsNsfDutySwap => 'Intercambiar los duty cycles';

  @override
  String get settingsNsfDutySwapSubtitle => 'Orden de los duty 25 % / 50 %';

  @override
  String get settingsNsfNegateSweep => 'Sweep negativo al iniciar';

  @override
  String get settingsNsfEnable4011 => 'Registro \$4011 activo';

  @override
  String get settingsNsfEnable4011Subtitle =>
      'Salida DAC directa (clics originales)';

  @override
  String get settingsNsfPeriodicNoise => 'Ruido periódico';

  @override
  String get settingsNsfPeriodicNoiseSubtitle =>
      'Modo corto del generador de ruido';

  @override
  String get settingsNsfDpcmAntiClick => 'Anticlic DPCM';

  @override
  String get settingsNsfRandomizeNoise => 'Ruido aleatorio al iniciar';

  @override
  String get settingsNsfTriangleMute => 'Silenciar el triangle';

  @override
  String get settingsNsfTriangleMuteSubtitle =>
      'Silencia el triangle en los periodos ultrasónicos';

  @override
  String get settingsNsfRandomizeTri => 'Triangle aleatorio al iniciar';

  @override
  String get settingsNsfDpcmReverse => 'DPCM invertido';

  @override
  String get settingsNsfN163Serial => 'Multiplexado serie';

  @override
  String get settingsNsfN163SerialSubtitle =>
      'El zumbido real del N163 en temas multivoz';

  @override
  String get settingsNsfN163PhaseReadOnly => 'Fase de solo lectura';

  @override
  String get settingsNsfN163LimitWavelength => 'Limitar la longitud de onda';

  @override
  String get settingsNsfFdsCutoff => 'Corte del paso bajo';

  @override
  String get settingsNsfFds4085Reset => 'Reset de \$4085';

  @override
  String get settingsNsfFdsWriteProtect => 'Protección contra escritura';

  @override
  String get settingsNsfVrc7Patch => 'Juego de patches';

  @override
  String get settingsNsfVrc7Opll => 'Modo OPLL';

  @override
  String get settingsNsfVrc7OpllSubtitle => 'Emula un YM2413 en lugar del VRC7';

  @override
  String get settingsGbsHpFilter => 'Filtro paso alto (gbsplay)';

  @override
  String get settingsEnginePsgplaySubtitle =>
      'Atari ST / SNDH — mezcla de canales del YM2149';

  @override
  String get settingsPsgMix => 'Mezcla de canales PSG';

  @override
  String get settingsPsgMixEmpiric => 'Empírica (Atari ST)';

  @override
  String get settingsPsgMixLinear => 'Lineal';

  @override
  String get settingsPsgMixStereo => 'Estéreo';

  @override
  String get settingsPsgMixEmpiricHint =>
      'Los tres canales mezclados como en un Atari ST real (niveles medidos): un sonido granuloso, en mono.';

  @override
  String get settingsPsgMixLinearHint =>
      'Suma simple de los tres canales: un sonido más limpio, en mono.';

  @override
  String get settingsPsgMixStereoHint =>
      'Mezcla lineal, cada canal situado entre izquierda y derecha.';

  @override
  String settingsPsgPanVoice(String voice) {
    return 'Canal $voice';
  }

  @override
  String get settingsPsgPanCentre => 'Centro';

  @override
  String settingsPsgPanLeft(int percent) {
    return 'Izquierda $percent %';
  }

  @override
  String settingsPsgPanRight(int percent) {
    return 'Derecha $percent %';
  }

  @override
  String get settingsGbsFilterDmg => 'DMG (GB clásica)';

  @override
  String get settingsGbsFilterCgb => 'CGB (GB Color)';

  @override
  String get settingsEcho => 'Eco';

  @override
  String get settingsUadePostfx => 'Posprocesado';

  @override
  String get settingsUadePostfxSubtitle =>
      'Activa la cadena de efectos (necesario para todo lo demás)';

  @override
  String get settingsUadePan => 'Panorámica (separación estéreo)';

  @override
  String get settingsUadePanValue => 'Valor de la panorámica';

  @override
  String get settingsUadeHeadphones => 'Auriculares';

  @override
  String get settingsUadeLed => 'LED (filtro Paula)';

  @override
  String get settingsUadeLedAuto => 'Auto (según el tema)';

  @override
  String get settingsUadeLedOn => 'Forzado ON';

  @override
  String get settingsUadeLedOff => 'Forzado OFF';

  @override
  String get settingsUadeFilterType => 'Tipo de filtro';

  @override
  String get settingsUadeGain => 'Ganancia';

  @override
  String get settingsUadeGainValue => 'Valor de la ganancia';

  @override
  String get settingsSoundfontLoading => 'Cargando el catálogo…';

  @override
  String settingsSoundfontCatalogueError(String error) {
    return 'Catálogo no disponible ($error)';
  }

  @override
  String settingsSoundfontDownloadFailed(String error) {
    return 'Error en la descarga: $error';
  }

  @override
  String get settingsSoundfontImport => 'Importar una SoundFont…';

  @override
  String get settingsSoundfontImportSubtitle =>
      'Elegir un archivo .sf2 en este dispositivo';

  @override
  String get settingsSoundfontImported => 'Importada';

  @override
  String get settingsSoundfontInvalid =>
      'Ese archivo no es una SoundFont (.sf2)';

  @override
  String settingsSoundfontImportFailed(String error) {
    return 'Error al importar — $error';
  }

  @override
  String get settingsSoundfontDelete => 'Eliminar el archivo';

  @override
  String get settingsCreditsHeader => 'Créditos y licencias';

  @override
  String get settingsRightsNotice =>
      'Rewamp es un reproductor: no aloja ningún archivo ni distribuye música. Las pistas provienen de archivos de preservación en línea y siguen siendo propiedad de sus titulares de derechos. Es responsabilidad suya comprobar que escucharlas, descargarlas y conservarlas cumple con los derechos aplicables y con la legislación de su país.';

  @override
  String settingsFormatsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count formatos compatibles',
      one: '$count formato compatible',
    );
    return '$_temp0';
  }

  @override
  String settingsFormatsEngines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Repartidos en $count motores de reproducción — ver el detalle',
      one: 'Gestionados por $count motor de reproducción — ver el detalle',
    );
    return '$_temp0';
  }

  @override
  String get settingsUadeDataTitle => 'Duraciones y metadatos de Amiga';

  @override
  String get settingsUadeDataSubtitle =>
      'audacious-uade songdb de Matti Tiainen (mvtiaine), CC BY-NC-SA 4.0.';

  @override
  String get settingsGb64Title => 'Datos y carátulas de C64 / SID';

  @override
  String get settingsGb64Subtitle =>
      'GameBase64 (gb64.com) — metadatos y material visual de los juegos de C64.';

  @override
  String get settingsFt2FontTitle => 'Fuente FastTracker 2';

  @override
  String get settingsFt2FontSubtitle =>
      'El estilo FastTracker II del visualizador de patrones usa la fuente FT2 de ft2-clone por 8bitbubsy (16-bits.org).';

  @override
  String settingsLinkCopied(String url) {
    return '$url copiado';
  }

  @override
  String get settingsOpenLink => 'Abrir el enlace';

  @override
  String get settingsEnginesHeader => 'Motores de reproducción';

  @override
  String get settingsComponentsHeader => 'Otros componentes';

  @override
  String get settingsResetAll => 'Restablecer todos los ajustes';

  @override
  String get settingsResetAllSubtitle =>
      'General, Visualización, Reproducción, Motores — no la biblioteca';

  @override
  String get settingsResetAllTitle => '¿Restablecer todos los ajustes?';

  @override
  String get settingsResetAllBody =>
      'General, Visualización, Reproducción y todos los motores volverán a sus valores por defecto. Tu biblioteca y tu historial no se ven afectados.';

  @override
  String get settingsRenewUserId => 'Renovar el identificador anónimo';

  @override
  String get settingsRenewUserIdTitle => '¿Renovar el identificador anónimo?';

  @override
  String get settingsRenewUserIdBody =>
      'Se creará un nuevo identificador anónimo para las estadísticas del servidor.\n\nEl anterior dejará de usarse. Tu historial local y tus favoritos no se ven afectados.';

  @override
  String get settingsRenewUserIdFailed => 'Error — servidor inaccesible';

  @override
  String settingsNewUserId(String id) {
    return 'Nuevo identificador: $id';
  }

  @override
  String settingsUserIdValue(String id) {
    return 'ID: $id';
  }

  @override
  String get settingsNoUserId => 'Ningún identificador registrado';

  @override
  String get settingsCleanDb => 'Limpiar la base de datos local';

  @override
  String get settingsCleanDbSubtitle =>
      'Elimina las entradas cuyo archivo ya no existe (descargas borradas, errores antiguos)';

  @override
  String settingsOrphansRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas huérfanas eliminadas',
      one: '$count entrada huérfana eliminada',
    );
    return '$_temp0';
  }

  @override
  String get settingsDbClean =>
      'La base de datos local está limpia — no hay nada que eliminar';

  @override
  String get settingsClearCache => 'Vaciar la caché (portadas y metadatos)';

  @override
  String get settingsClearCacheSubtitle =>
      'Elimina las portadas en caché y los metadatos recuperados (STIL, duraciones) — se vuelven a descargar en la siguiente reproducción';

  @override
  String settingsCacheCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Caché vaciada ($count portadas)',
      one: 'Caché vaciada ($count portada)',
    );
    return '$_temp0';
  }

  @override
  String get storageTitle => 'Almacenamiento';

  @override
  String get storageSubtitle =>
      'Lo que la app guarda en disco, con eliminación';

  @override
  String get storageDownloads => 'Descargas';

  @override
  String get storageArtworkCache => 'Caché de carátulas';

  @override
  String get storageSoundfonts => 'SoundFonts';

  @override
  String get storagePresets => 'Presets del visualizador';

  @override
  String get storageOpenedFiles => 'Archivos abiertos';

  @override
  String get storageOpenedEmpty =>
      'Los archivos abiertos desde fuera (compartir, «Abrir con», selector en móvil) se copian aquí.';

  @override
  String get storageInUse => 'en una playlist o la biblioteca';

  @override
  String get storageDeleteAll => 'Eliminar todo';

  @override
  String get storageClear => 'Vaciar';

  @override
  String get storageDeleteSelection => 'Eliminar la selección';

  @override
  String get storageSelectAll => 'Seleccionar todo';

  @override
  String get storageFilterHint => 'Filtrar por nombre';

  @override
  String get storageNoMatch => 'Ningún archivo coincide con este filtro.';

  @override
  String storageSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '$count seleccionado',
    );
    return '$_temp0';
  }

  @override
  String storageDeleteSelectionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Eliminar $count archivos?',
      one: '¿Eliminar $count archivo?',
    );
    return '$_temp0';
  }

  @override
  String storageDeleteSelectionInUseBody(int count, int inUse) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '¿Eliminar $count archivos? $inUse están en uso por una playlist o la biblioteca; esas entradas quedarán sin archivo.',
    );
    return '$_temp0';
  }

  @override
  String get storageDownloadsClearBody =>
      '¿Eliminar todos los archivos descargados y sus filas de biblioteca? Favoritos y playlists conservan sus entradas, pero habrá que descargar los archivos de nuevo.';

  @override
  String get storageSoundfontsClearBody =>
      '¿Eliminar todas las SoundFonts, incluidas las importadas? Las del catálogo se vuelven a descargar; las importadas se pierden.';

  @override
  String get storagePresetsClearBody =>
      '¿Eliminar los packs de presets descargados y los importados? Los presets integrados se conservan; los packs se vuelven a descargar, los importados se pierden.';

  @override
  String get storageOpenedDeleteAllTitle => 'Eliminar archivos abiertos';

  @override
  String get storageInUseDeleteTitle => 'Archivo en uso';

  @override
  String get storageInUseDeleteBody =>
      'Una playlist o la biblioteca aún apunta a este archivo. Al eliminarlo, esas entradas quedarán sin su archivo.';

  @override
  String storageCategoryStat(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos — $size',
      one: '$count archivo — $size',
    );
    return '$_temp0';
  }

  @override
  String storageDownloadsSubtitle(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos — $size · se gestiona desde álbumes y pistas',
      one: '$count archivo — $size · se gestiona desde álbumes y pistas',
    );
    return '$_temp0';
  }

  @override
  String storageOpenedDeleteAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '¿Eliminar $count archivos? Los usados por una playlist o la biblioteca se conservan.',
      one:
          '¿Eliminar $count archivo? Los usados por una playlist o la biblioteca se conservan.',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetStats => 'Restablecer las estadísticas';

  @override
  String get settingsResetStatsSubtitle =>
      'Elimina el historial de escucha y los contadores de reproducción';

  @override
  String get settingsClearStatsTitle => '¿Restablecer las estadísticas?';

  @override
  String get settingsClearStatsBody =>
      'Esta acción eliminará definitivamente:\n• todo el historial de escucha\n• los contadores de reproducción\n\nTus favoritos y tu biblioteca no se verán afectados.';

  @override
  String get settingsStatsCleared => 'Estadísticas eliminadas';

  @override
  String get settingsResetDatabase => 'Restablecer la base de datos';

  @override
  String get settingsResetDatabaseSubtitle =>
      'Lo elimina todo: historial, favoritos, listas de reproducción, caché';

  @override
  String get settingsResetDbTitle => '¿Restablecer la base de datos?';

  @override
  String get settingsCleanLocalTitle =>
      'Limpiar entradas locales no reproducibles';

  @override
  String get cleanStageScan => 'Analizando entradas…';

  @override
  String get cleanStageSync => 'Sincronizando con tu cuenta…';

  @override
  String get cleanStagePurge => 'Eliminando de tu cuenta…';

  @override
  String get cleanStageDelete => 'Eliminando localmente…';

  @override
  String get settingsCleanLocalBody =>
      'Entradas de la biblioteca que nombran un archivo que ya no está en este dispositivo. También se eliminan de tu cuenta y, por tanto, de tus otros dispositivos.';

  @override
  String settingsCleanLocalDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas eliminadas',
      one: '$count entrada eliminada',
      zero: 'Nada que limpiar',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetDbBody =>
      'Esta acción eliminará definitivamente:\n• todo el historial de escucha\n• todos los contadores\n• todos los favoritos\n• todas las listas de reproducción\n• todos los metadatos en caché\n\nTus archivos de audio no se eliminan.';

  @override
  String get settingsDbReset => 'Base de datos restablecida';

  @override
  String get settingsDeleteDownloads => 'Eliminar las descargas';

  @override
  String get settingsDeleteDownloadsSubtitle =>
      'Elimina todos los archivos de la carpeta online (pistas, portadas)';

  @override
  String get settingsCleanAll => 'Limpiar la base local y la caché';

  @override
  String get settingsCleanAllSubtitle =>
      'Elimina las entradas cuyo archivo desapareció, las entradas de biblioteca que apuntan a archivos guardados en otro dispositivo, y vacía la caché de carátulas y metadatos';

  @override
  String get settingsCleanAllConfirmBody =>
      'Las entradas de biblioteca que apuntan a archivos guardados en otro dispositivo también se eliminan de su cuenta, y por tanto de sus otros dispositivos. Carátulas y metadatos se vuelven a descargar en la próxima reproducción.';

  @override
  String get settingsDataAdvanced => 'Avanzado';

  @override
  String get settingsDataAdvancedSubtitle =>
      'Cada paso de limpieza por separado, la caché y los reinicios';

  @override
  String get settingsDataGroupDb => 'Base de datos';

  @override
  String get settingsDataGroupCache => 'Caché';

  @override
  String get settingsDataGroupReset => 'Reiniciar';

  @override
  String get settingsDeleteDownloadsTitle => '¿Eliminar las descargas?';

  @override
  String get settingsDeleteDownloadsBody =>
      'Esta acción eliminará definitivamente todos los archivos descargados (pistas, álbumes, portadas) de la carpeta online.\n\nLas entradas de la base de datos permanecerán, pero apuntarán a archivos que ya no existen.';

  @override
  String get settingsDownloadsDeleted => 'Descargas eliminadas';

  @override
  String get settingsColor => 'Color';

  @override
  String get settingsPmPresets => 'Presets';

  @override
  String get settingsPmRandomNext => 'Preset siguiente aleatorio';

  @override
  String get settingsPmRandomNextSubtitle =>
      'Desactivado: reproduce los presets en orden';

  @override
  String get settingsPmLockPreset => 'Bloquear el preset';

  @override
  String get settingsPmLockPresetSubtitle => 'Sin cambio automático';

  @override
  String get settingsPmPresetDuration => 'Tiempo entre presets';

  @override
  String get settingsPmTransitions => 'Transiciones';

  @override
  String get settingsPmBlend => 'Transición con fundido';

  @override
  String get settingsPmBlendSubtitle =>
      'Desactivado: cambio de preset instantáneo';

  @override
  String get settingsPmTransitionStyle => 'Estilo de transición';

  @override
  String get settingsPmTransitionStyleSubtitle => 'El patrón que usa la fusión';

  @override
  String get settingsPmTransitionRandom => 'Aleatorio';

  @override
  String get settingsPmHardcut => 'Hardcut';

  @override
  String get settingsPmShowPresetName =>
      'Mostrar el nombre del preset cuando cambia';

  @override
  String get settingsPmHardcutSubtitle =>
      'Cambio de preset sincronizado con los beats';

  @override
  String get settingsPmHardcutTime => 'Hardcut: tiempo mínimo';

  @override
  String get settingsPmHardcutSensitivity => 'Hardcut: sensibilidad';

  @override
  String get settingsPmRendering => 'Renderizado';

  @override
  String get settingsPmQuality => 'Calidad';

  @override
  String get settingsPmQualitySubtitle =>
      'Resolución de renderizado (Máx. = resolución nativa)';

  @override
  String get settingsPmBeatSensitivity => 'Sensibilidad al beat';

  @override
  String get settingsPmAspectRatio => 'Respetar la relación de aspecto';

  @override
  String get settingsPmAspectRatioSubtitle => 'Para los shaders compatibles';

  @override
  String get settingsPmPermissive => 'Modo permisivo';

  @override
  String get settingsPmPermissiveSubtitle =>
      'Carga los archivos .milk con errores de script';

  @override
  String get accountTitle => 'Cuenta';

  @override
  String get accountSubtitle => 'Guarda y sincroniza tu biblioteca';

  @override
  String get accountAnonymous => 'Cuenta anónima';

  @override
  String get accountAnonymousExplain =>
      'Tus favoritos y tu historial se guardan en el servidor, pero solo este dispositivo puede acceder a ellos. Añade un correo electrónico para recuperarlos en otro sitio.';

  @override
  String get accountEmailAttached =>
      'Dirección confirmada — esta cuenta se puede restaurar';

  @override
  String get accountEmailPending => 'Dirección aún sin confirmar';

  @override
  String get accountInsecureStorage =>
      'El almacenamiento seguro de este dispositivo no está disponible: el identificador de la cuenta se guarda sin cifrar.';

  @override
  String get accountSaveCta => 'Guardar mi cuenta';

  @override
  String get accountStatSongs => 'Pistas favoritas';

  @override
  String get accountStatAlbums => 'Álbumes favoritos';

  @override
  String get accountStatPlays => 'Reproducciones';

  @override
  String get accountCreatedLabel => 'Creada';

  @override
  String get accountSignOut => 'Cerrar sesión';

  @override
  String get accountRevoke => 'Cerrar sesión en todas partes';

  @override
  String get accountRevokeSubtitle =>
      'Cierra la sesión en los demás dispositivos';

  @override
  String get accountRevokeBody =>
      'Los demás dispositivos se desconectan. Este sigue conectado.';

  @override
  String get accountRevokeDone => 'Otros dispositivos desconectados';

  @override
  String get accountDelete => 'Eliminar mi cuenta';

  @override
  String get accountDeleteSubtitle =>
      'Borra la cuenta y sus datos en el servidor. Irreversible.';

  @override
  String accountDeleteBody(int items, int lists) {
    return 'Se eliminarán del servidor $items favoritos y $lists listas. No se puede deshacer.';
  }

  @override
  String get accountDeleteKeepsLocal =>
      'Tus descargas y la biblioteca de este dispositivo no se ven afectadas.';

  @override
  String get accountDeleteDone => 'Cuenta eliminada';

  @override
  String get accountSignOutSubtitle =>
      'Este dispositivo vuelve a una cuenta nueva y vacía';

  @override
  String get accountSignOutTitle => '¿Cerrar sesión?';

  @override
  String accountSignOutBody(String email) {
    return 'Podrás volver a esta cuenta con un código enviado a $email.';
  }

  @override
  String get accountSignedOut => 'Sesión cerrada';

  @override
  String get accountNoSignOut => 'No se puede cerrar sesión';

  @override
  String get accountNoSignOutSubtitle =>
      'Sin dirección de correo, esta cuenta se perdería para siempre.';

  @override
  String get accountDetach => 'Desvincular dirección';

  @override
  String get accountDetachSubtitle =>
      'La cuenta vuelve a ser anónima, no se borra ningún dato';

  @override
  String get accountDetachBody =>
      'Sin dirección, esta cuenta ya no se podrá recuperar desde otro dispositivo.';

  @override
  String get accountDetachDone => 'Dirección desvinculada';

  @override
  String get accountOffline => 'Cuenta no disponible sin conexión';

  @override
  String get accountEmailTitle => 'Correo electrónico';

  @override
  String get accountEmailExplain =>
      'Te enviamos un código de 6 dígitos para confirmar la dirección. Solo sirve para recuperar tu cuenta.';

  @override
  String get accountEmailLabel => 'Correo electrónico';

  @override
  String get accountCodeTitle => 'Código de confirmación';

  @override
  String accountCodeExplain(String email) {
    return 'Código enviado a $email. Es válido durante 10 minutos.';
  }

  @override
  String get accountCodeLabel => 'Código de 6 dígitos';

  @override
  String get accountSendCode => 'Enviar el código';

  @override
  String get accountVerify => 'Confirmar';

  @override
  String get accountResend => 'Reenviar el código';

  @override
  String accountResendIn(int n) {
    return 'Reenviar en $n s';
  }

  @override
  String get accountCheckSpam =>
      'El correo puede tardar un minuto — revisa la carpeta de spam.';

  @override
  String get accountErrorInvalidEmail => 'Dirección no válida';

  @override
  String get accountErrorTooMany =>
      'Demasiadas solicitudes, inténtalo dentro de unos minutos';

  @override
  String get accountErrorInvalidCode => 'Código incorrecto o caducado';

  @override
  String get accountErrorCodeLength => 'El código tiene 6 dígitos';

  @override
  String get albumOfflinePartial =>
      'Sin conexión: se muestra lo que ya está en este dispositivo';

  @override
  String get accountErrorNetwork => 'No se pudo conectar, inténtalo de nuevo';

  @override
  String get accountMergeTitle => '¿Fusionar esta biblioteca?';

  @override
  String accountMergeBody(String email) {
    return 'Los favoritos y el historial de este dispositivo se añadirán a la cuenta $email. La operación es definitiva.';
  }

  @override
  String get accountMergeConfirm => 'Fusionar';

  @override
  String get accountCarryLocal => 'Conservar los favoritos de este dispositivo';

  @override
  String accountCarryLocalOn(int n) {
    return 'Los $n favoritos y las listas de este dispositivo se añaden a la cuenta.';
  }

  @override
  String get accountCarryLocalOff =>
      'Se eliminan de este dispositivo y se sustituyen por los de la cuenta. Las descargas se conservan.';

  @override
  String get accountDropLocalTitle =>
      '¿Eliminar los datos de este dispositivo?';

  @override
  String get accountCreatedOk => 'Cuenta guardada, tu biblioteca está a salvo';

  @override
  String get accountMergedOk =>
      'Sesión iniciada — se añadieron tus favoritos locales';

  @override
  String get accountSignedInOk => 'Sesión iniciada';

  @override
  String get playlistEntryMissing => 'Archivo ausente de este dispositivo';

  @override
  String get playlistEntryMissingRestorable =>
      'Archivo ausente — se puede volver a descargar';

  @override
  String playlistMissingCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ausentes',
      one: '$n ausente',
    );
    return '$_temp0';
  }

  @override
  String get playlistBackupToAccount => 'Guardar en mi cuenta';

  @override
  String get playlistBackupSubtitle =>
      'Conserva esta lista aunque reinstales la app';

  @override
  String get playlistBackupUpdate => 'Actualizar la copia';

  @override
  String get playlistBackupUpdateSubtitle =>
      'Sustituye la copia de la cuenta por esta versión';

  @override
  String get playlistBackupStop => 'Dejar de guardar';

  @override
  String get playlistBackupStopped => 'Copia eliminada';

  @override
  String get playlistBackupDone => 'Lista guardada';

  @override
  String get playlistBackupFailed => 'No se pudo guardar';

  @override
  String get playlistBackupNoAccount => 'No hay cuenta en este dispositivo';

  @override
  String get playlistSyncTooltip => 'Sincronizar con mi cuenta';

  @override
  String get playlistSyncRunning => 'Sincronizando…';

  @override
  String get playlistSyncDone => 'Listas sincronizadas';

  @override
  String get playlistSyncPartial => 'Algunas listas no se pudieron guardar';

  @override
  String get playlistFetchMissing => 'Descargar las pistas ausentes';

  @override
  String get playlistFetchDone => 'Pistas ausentes descargadas';

  @override
  String get playlistFetchPartial => 'Algunas pistas no se pudieron descargar';

  @override
  String get playlistEntryFetchFailed => 'No se pudo descargar esta pista';

  @override
  String get accountStatPlaylists => 'Listas';

  @override
  String get accountSyncNow => 'Sincronizar ahora';

  @override
  String get accountSyncAuto => 'Se hace solo en segundo plano';

  @override
  String get accountSyncAnonymous =>
      'Copia guardada en el servidor. Añade un correo para sincronizar otro dispositivo.';

  @override
  String get accountSyncPending => 'Hay cambios pendientes de enviar';

  @override
  String accountSyncLast(String when) {
    return 'Última sincronización: $when';
  }

  @override
  String get accountSyncDone => 'Sincronización terminada';

  @override
  String get accountSyncFailed => 'Error de sincronización, se reintentará';

  @override
  String get podiumFirst => '1.º';

  @override
  String get podiumSecond => '2.º';

  @override
  String get podiumThird => '3.º';

  @override
  String podiumMusicOf(String production, String place, String compo) {
    return 'música de $production, $place — $compo';
  }

  @override
  String podiumContains(String place, String compo) {
    return 'contiene el $place de $compo';
  }

  @override
  String get podiumBrowserTitle => 'Podios';

  @override
  String get podiumHubBias => 'Cada pieza cuenta una vez, por su mejor puesto.';

  @override
  String get podiumRecentWinners => 'Ganadores recientes';

  @override
  String get podiumRecentWinnersSubtitle =>
      'Oros de los dos últimos años, compos más recientes primero';

  @override
  String get podiumViaSelf => 'Compos de música';

  @override
  String get podiumViaSelfSubtitle => 'La propia pieza compitió';

  @override
  String get podiumViaProduction => 'Bandas sonoras de demos';

  @override
  String get podiumViaProductionSubtitle =>
      'La demo o el juego que musicaliza quedó clasificado';

  @override
  String get podiumByKind => 'Por tipo de compo';

  @override
  String get podiumByEra => 'Por época';

  @override
  String get podiumByParty => 'Por party';

  @override
  String get podiumByPartySubtitle =>
      'Series de parties ordenadas por medallas';

  @override
  String get podiumTopArtists => 'Artistas más premiados';

  @override
  String get podiumAll => 'Todos los podios';

  @override
  String get podiumAllSubtitle =>
      'Compos más recientes primero, luego por puesto';

  @override
  String get podiumChipVia => 'Naturaleza';

  @override
  String get podiumChipKind => 'Tipo de compo';

  @override
  String get podiumChipSeries => 'Party';

  @override
  String get podiumChipEra => 'Época';

  @override
  String get compoKindTracked => 'Tracked';

  @override
  String get compoKindChip => 'Chip';

  @override
  String get compoKindStreaming => 'Streaming';

  @override
  String get compoKindExecutable => 'Ejecutable';

  @override
  String get compoKindOldskool => 'Oldskool';

  @override
  String get compoKindCombined => 'Combinada';

  @override
  String get compoKindSoundtrack => 'Banda sonora';

  @override
  String get compoKindTrackedHint => 'Módulos tracker: MOD, XM, IT…';

  @override
  String get compoKindChipHint => 'Música chip: SID, AY, NES, Game Boy…';

  @override
  String get compoKindStreamingHint => 'Audio en streaming: MP3, OGG, WAV…';

  @override
  String get compoKindExecutableHint =>
      'Música generada por un programa diminuto';

  @override
  String get compoKindOldskoolHint =>
      'Hardware de época o tracked, sin streaming';

  @override
  String get compoKindCombinedHint => 'Compo sin restricción de formato';

  @override
  String get compoKindSoundtrackHint =>
      'Música de una demo o un juego clasificado';

  @override
  String podiumDecadeLabel(String decade) {
    return 'Años $decade';
  }

  @override
  String get podiumSortPodium => 'Compos más recientes primero';

  @override
  String get competitionEmpty => 'Esta competición no tiene entradas';

  @override
  String get competitionEntryNoMusic =>
      'No hay música en el catálogo para esta entrada';

  @override
  String competitionEntryTunes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pistas',
      one: '$n pista',
    );
    return '$_temp0';
  }

  @override
  String get onboardingSkip => 'Omitir';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingStart => 'Empezar';

  @override
  String get onboardingWelcomeTitle => 'Bienvenido a Rewamp';

  @override
  String get onboardingWelcomeBody =>
      'Un reproductor de chiptunes, módulos tracker y música de videojuegos: Amiga, Atari, C64, consolas, arcade y PC. Escucha desde los grandes archivos en línea o abre tus propios archivos.';

  @override
  String onboardingVersion(String version, String build) {
    return 'Versión $version (compilación $build)';
  }

  @override
  String get onboardingExploreTitle => 'Explorar';

  @override
  String get onboardingExploreBody =>
      'Recorre y busca decenas de miles de chiptunes y módulos de los grandes archivos en línea, por artista, álbum, plataforma o party. Toca para escuchar, descarga para conservar.';

  @override
  String get onboardingLibraryTitle => 'Tu biblioteca';

  @override
  String get onboardingLibraryBody =>
      'Guarda lo que te gusta, crea listas y organízalas en carpetas. Lo descargado suena sin conexión, y tu biblioteca te sigue entre dispositivos al iniciar sesión.';

  @override
  String get onboardingPlayerTitle => 'El reproductor';

  @override
  String get onboardingPlayerBody =>
      'Desliza para cambiar de pista y abre los visualizadores: osciloscopio, canales, notas en desplazamiento, rejilla tracker. Los archivos multipista muestran sus subcanciones y cada voz se silencia por separado.';

  @override
  String get onboardingReplayTitle => 'Presentación';

  @override
  String get onboardingReplaySubtitle =>
      'Ver de nuevo la presentación y el recorrido';

  @override
  String get settingsPatternTitle => 'Patrones';

  @override
  String get settingsPatternSubtitle =>
      'Rejilla tracker: colores, columnas, desplazamiento';

  @override
  String get patternOpaqueBg => 'Fondo opaco';

  @override
  String get patternOpaqueBgSubtitle => 'Oculta la carátula tras la rejilla';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonImport => 'Importar';

  @override
  String get accountDisplayName => 'Nombre público';

  @override
  String get accountDisplayNameNotSet =>
      'Sin definir — necesario para publicar una lista';

  @override
  String get accountDisplayNameHint =>
      'El nombre con el que quieres aparecer acreditado.';

  @override
  String get accountDisplayNameChangeWarning =>
      'Cambiarlo devuelve a revisión todas las listas que hayas publicado.';

  @override
  String get accountDisplayNameTaken =>
      'Ese nombre ya está cogido. Elige otro.';

  @override
  String get accountDisplayNameLength => 'Entre 2 y 40 caracteres.';

  @override
  String get accountDisplayNameSaved => 'Nombre público guardado';

  @override
  String accountDisplayNameBackInReview(int n) {
    return 'Listas devueltas a revisión: $n';
  }

  @override
  String get playlistPublish => 'Hacer pública';

  @override
  String get playlistPublishSubtitle =>
      'Solicitar la publicación (con revisión previa)';

  @override
  String get playlistPublishTitle => '¿Publicar esta lista?';

  @override
  String get playlistPublishBody =>
      'Será visible para todos una vez aprobada, acreditada a tu nombre público. La portada sale de sus pistas.';

  @override
  String get playlistPublishCta => 'Solicitar';

  @override
  String get playlistPublishSubmitted => 'Enviada a revisión';

  @override
  String get playlistPublishPending => 'Esperando aprobación';

  @override
  String get playlistPublishApproved => 'Pública';

  @override
  String playlistPublishRejected(String reason) {
    return 'Rechazada: $reason';
  }

  @override
  String get playlistPublishRejectedShort => 'Rechazada';

  @override
  String get playlistPublishNeedName =>
      'Elige el nombre con el que quieres aparecer acreditado';

  @override
  String get playlistPublishNeedTracks =>
      'Hacen falta al menos 5 pistas para publicar';

  @override
  String get playlistPublishHasLocal =>
      'Los archivos de tu dispositivo no se pueden publicar — los demás no pueden reproducirlos';

  @override
  String get playlistPublishTooManyPending =>
      'Ya tienes 3 listas esperando aprobación';

  @override
  String get playlistPublishRefused =>
      'Publicación rechazada: revisa las pistas y las solicitudes pendientes';

  @override
  String get playlistPublishFailed => 'No se pudo publicar';

  @override
  String get playlistPublishWithdrawn => 'La lista vuelve a ser privada';

  @override
  String get playlistUnpublish => 'Hacer privada';

  @override
  String get playlistUnpublishSubtitle => 'La retira de las listas públicas';

  @override
  String get playlistRenamePublishedTitle => '¿Renombrar una lista publicada?';

  @override
  String get playlistRenamePublishedBody =>
      'Lo que se revisa es el nombre: renombrarla la devuelve a revisión y la despublica mientras tanto. Añadir o reordenar pistas, no.';

  @override
  String playlistByAuthor(String author) {
    return 'por $author';
  }

  @override
  String get settingsSpectrumMode => 'Modo del espectro';

  @override
  String get settingsSpectrumModeStandard => 'Estándar';

  @override
  String get settingsSpectrumModeColored => 'Coloreado';

  @override
  String get settingsSpectrumModeBeam => 'Haz';

  @override
  String get settingsSpectrumModeLine => 'Línea';

  @override
  String get settingsSpectrumModeRing => 'Anillo';

  @override
  String get settingsPianoMode => 'Aspecto del piano';

  @override
  String get settingsPianoModeRoll => 'Teclados';

  @override
  String get settingsPianoModeFalling => 'Notas que caen';

  @override
  String get settingsPianoColor => 'Colores';

  @override
  String get settingsPianoColorVoice => 'Por voz';

  @override
  String get settingsPianoColorInstrument => 'Por instrumento';

  @override
  String get settingsPianoGlow => 'Brillo en las teclas pulsadas';

  @override
  String get settingsPianoLighting => 'Luz y sombras en las teclas';

  @override
  String get settingsPianoVoiceNames => 'Nombres de las voces';

  @override
  String get featuredAdditionsHeader => 'Novedades del catálogo';

  @override
  String get featuredAdditionsCard => 'Recién añadido';

  @override
  String get featuredAdditionsPlaylist => 'Las pistas recién añadidas';

  @override
  String get releaseNotesTitle => 'Novedades';

  @override
  String get releaseNotesDataReset =>
      'Los datos locales se han restablecido para esta versión. La biblioteca y las listas se reconstruyen desde la cuenta; las descargas hay que rehacerlas.';

  @override
  String get releaseNotesDismiss => 'Continuar';

  @override
  String get pmManagePresets => 'Gestionar los presets';

  @override
  String get pmPickTooltip => 'Elegir un preset';

  @override
  String get pmPickFilter => 'Filtrar presets';

  @override
  String get pmSourceTooltip => 'Fuente de presets';

  @override
  String get pmAddToPlaylistTooltip =>
      'Añadir el preset a una lista de reproducción';

  @override
  String pmSlowPresetDropped(String name) {
    return '«$name» es demasiado pesado para este dispositivo y se ha descartado.';
  }

  @override
  String get pmSlowDeviceTitle => 'Este dispositivo es demasiado lento';

  @override
  String get pmSlowDeviceOff =>
      'Se ha desactivado el visualizador: este dispositivo no puede con los presets de Milkdrop.';

  @override
  String settingsPmSlowPresets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count presets descartados',
      one: '$count preset descartado',
    );
    return '$_temp0';
  }

  @override
  String get settingsPmSlowPresetsSubtitle =>
      'Demasiado lentos en este dispositivo. La reproducción los omite.';

  @override
  String get settingsPmSlowPresetsRestore => 'Restaurar';

  @override
  String get pmSourceBundled => 'Presets integrados';

  @override
  String get pmSourceImports => 'Mis importaciones';

  @override
  String get pmSourceAll => 'Todos los presets';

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
  String get pmNewPlaylist => 'Nueva lista de reproducción…';

  @override
  String get pmPlaylistName => 'Nombre de la lista de reproducción';

  @override
  String get pmAddedToPlaylist => 'Añadido a la lista de reproducción';

  @override
  String get pmAlreadyInPlaylist => 'Ya está en esta lista de reproducción';

  @override
  String get pmTabPacks => 'Packs';

  @override
  String get pmTabBrowse => 'Explorar';

  @override
  String get pmTabPlaylists => 'Listas de reproducción';

  @override
  String get pmTabPopular => 'Populares';

  @override
  String get pmTabSetAside => 'Descartados';

  @override
  String get pmSetAsideEmpty =>
      'Nada descartado. Aquí van los presets que hacen bajar este dispositivo de 6 fps.';

  @override
  String get pmSetAsideRestoreAll => 'Restaurar todo';

  @override
  String get pmInstall => 'Instalar';

  @override
  String get pmInstallQueued => 'Instalación en cola';

  @override
  String get pmUninstall => 'Desinstalar';

  @override
  String get pmUninstalled => 'Pack eliminado';

  @override
  String get pmUse => 'Usar';

  @override
  String get pmDefaultPackBanner => 'Pack inicial recomendado';

  @override
  String pmLicense(String license) {
    return 'Licencia: $license';
  }

  @override
  String get pmPacksOffline => 'Servidor inaccesible';

  @override
  String get pmSearchPresets => 'Buscar presets…';

  @override
  String get pmPlayNow => 'Reproducir ahora';

  @override
  String get pmDownloadAction => 'Descargar';

  @override
  String get pmDownloaded => 'Preset descargado';

  @override
  String get pmDownloadFailed => 'Error al descargar';

  @override
  String pmPreviewing(String name) {
    return 'Reproduciendo: $name';
  }

  @override
  String get pmLocalSection => 'Mis listas de reproducción';

  @override
  String get pmCuratedSection => 'Listas de reproducción de Rewamp';

  @override
  String get pmImportPlaylist => 'Descargar y usar';

  @override
  String get pmPlaylistImported => 'Lista de reproducción preparada';

  @override
  String get pmImportFiles => 'Importar archivos…';

  @override
  String pmImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count presets importados',
      one: '$count preset importado',
      zero: 'Ningún preset importado',
    );
    return '$_temp0';
  }

  @override
  String get pmPresetsImported =>
      'Presets añadidos a la biblioteca de projectM';

  @override
  String get pmNoPlaylists => 'Aún no hay listas de reproducción de presets';

  @override
  String get pmSourceApplied => 'Fuente de presets aplicada';

  @override
  String get pmPlaylistEmpty => 'Esta lista de reproducción está vacía';

  @override
  String get pmDays7 => '7 días';

  @override
  String get pmDays30 => '30 días';

  @override
  String get pmDays365 => '1 año';

  @override
  String pmUsesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reproducciones',
      one: '$count reproducción',
    );
    return '$_temp0';
  }

  @override
  String get pmInstallFailed => 'Error de instalación';

  @override
  String get pmSingleDownloads => 'Descargas individuales';

  @override
  String pmAvailableIn(String pack) {
    return 'Disponible en $pack';
  }

  @override
  String get pmCleanUp => 'Limpiar';

  @override
  String pmCleanedUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count presets eliminados',
      one: '$count preset eliminado',
      zero: 'Nada que limpiar',
    );
    return '$_temp0';
  }

  @override
  String get pmLockAction => 'Bloquear este preset';

  @override
  String get pmUnlockAction => 'Desbloquear el preset';

  @override
  String get pmOrderRandom => 'Presets al azar';

  @override
  String get pmOrderSequential => 'Presets en orden';

  @override
  String get pmUpdateAvailable => 'Actualización disponible';

  @override
  String get pmUpdate => 'Actualizar';

  @override
  String get pmSelectAll => 'Seleccionar todo';

  @override
  String get pmSelectNone => 'Deseleccionar todo';

  @override
  String pmSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '$count seleccionado',
      zero: 'Nada seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get pmUnusedTextures => 'Texturas sin usar';

  @override
  String pmTexturesFreed(String size) {
    return '$size liberados';
  }

  @override
  String pmTexturesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count texturas',
      one: '$count textura',
    );
    return '$_temp0';
  }

  @override
  String get browseCharts => 'Charts';

  @override
  String get chartsGlobal => 'Global';

  @override
  String get chartsByCollection => 'Por colección';

  @override
  String get chartsTopSongs => 'Top canciones';

  @override
  String get chartsTopAlbums => 'Top álbumes';

  @override
  String get chartsRewampSection => 'Top rewamp';

  @override
  String get chartsPublishedSection => 'Listas publicadas';

  @override
  String chartsUpdated(String date) {
    return 'Actualizado el $date';
  }

  @override
  String get chartsSource => 'Fuente';

  @override
  String get settingsMidiSynth => 'Sintetizador MIDI';

  @override
  String get settingsMidiSynthAuto =>
      'Automático (MT-32 cuando el archivo lo pide)';

  @override
  String get settingsMidiSynthSoundfont => 'SoundFont (FluidLite)';

  @override
  String get settingsMidiSynthMt32 => 'Roland MT-32 (emulación)';

  @override
  String get settingsMt32Section => 'Emulación Roland MT-32';

  @override
  String get settingsMt32RomsTitle => 'ROMs MT-32';

  @override
  String get settingsMt32RomsMissing =>
      'Ningún juego de ROMs utilizable: importa las ROMs de control y PCM de un MT-32 o CM-32L';

  @override
  String settingsMt32RomsActive(String set) {
    return 'Juego activo: $set';
  }

  @override
  String get settingsMt32Import => 'Importar archivos ROM…';

  @override
  String get settingsMt32ImportSubtitle =>
      'ROM de control + ROM PCM (.rom/.bin); se aceptan mitades MAME. Las ROMs no se distribuyen con la aplicación.';

  @override
  String settingsMt32ImportRejected(String name) {
    return '$name no es una ROM MT-32 / CM-32L conocida';
  }

  @override
  String settingsMt32ImportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos ROM importados',
      one: '$count archivo ROM importado',
    );
    return '$_temp0';
  }

  @override
  String get settingsMt32Model => 'Modelo';

  @override
  String get settingsMt32ModelAuto => 'Automático (CM-32L si está disponible)';

  @override
  String get settingsMt32Reverb => 'Reverberación';

  @override
  String get engineDescMt32 =>
      'Emulación Roland MT-32 / CM-32L para MIDI (.mid/.midi/.kar/.rmi)';

  @override
  String get miniWindowEnter => 'Minirreproductor';

  @override
  String get miniWindowExit => 'Volver a la ventana principal';

  @override
  String get miniWindowIdle => 'Nada en reproducción';

  @override
  String get settingsAlwaysOnTopTitle => 'Siempre visible';

  @override
  String get settingsAlwaysOnTopSubtitle =>
      'Mantiene la ventana por encima de las demás, tanto la principal como el minirreproductor';

  @override
  String get windowAlwaysOnTopOn => 'Siempre visible: activado';

  @override
  String get miniWindowCoverFill => 'Ampliar la carátula hasta llenar';

  @override
  String get miniWindowCoverFit => 'Mostrar la carátula completa';

  @override
  String get libraryFileMissing => 'Archivo no encontrado';

  @override
  String get settingsPlayStartSection => 'Iniciar la reproducción';

  @override
  String get settingsPlayStartInApp => 'Tocar una pista en la app';

  @override
  String get settingsPlayStartInAppHint =>
      'Una pulsación larga (clic derecho) siempre ofrece la elección.';

  @override
  String get settingsPlayStartExternal => 'Archivo abierto desde el sistema';

  @override
  String get settingsPlayStartExternalHint =>
      'Doble clic, «Abrir con», soltar sobre el icono de la app.';

  @override
  String get settingsPlayStartAsk => 'Preguntar';

  @override
  String get settingsLaunchWindow => 'Al iniciar';

  @override
  String get settingsLaunchWindowNormal => 'Ventana normal';

  @override
  String get settingsLaunchWindowMini => 'Minirreproductor';

  @override
  String get settingsLaunchWindowLast => 'Como al cerrar';

  @override
  String get miniWindowQuit => 'Salir de Rewamp';

  @override
  String get miniWindowCompact => 'Minirreproductor compacto';

  @override
  String get settingsMidiSynthOpl3 => 'OPL3 FM (AdLib / Sound Blaster)';

  @override
  String get settingsMidiSynthOpn2 => 'OPN2 FM (Mega Drive / Genesis)';

  @override
  String get settingsEngineAdlmidiSubtitle =>
      'MIDI y música de juegos de DOS en un chip OPL3 emulado';

  @override
  String get settingsEngineOpnmidiSubtitle =>
      'MIDI en un chip OPN2 / OPNA emulado (Mega Drive, PC-98)';

  @override
  String get settingsAdlBank => 'Banco de instrumentos';

  @override
  String get settingsAdlEmulator => 'Emulador';

  @override
  String get settingsAdlChips => 'Chips emulados';

  @override
  String get settingsAdlVolumeModel => 'Modelo de volumen';

  @override
  String get settingsAdlVolumeGeneric => 'Genérico';

  @override
  String get settingsAdlSoftPan => 'Panorámica suave';

  @override
  String get engineDescAdlmidi =>
      'MIDI, XMI, MUS de DMX, HMI/HMP en un chip OPL3 emulado (AdLib / Sound Blaster)';

  @override
  String get engineDescOpnmidi =>
      'MIDI en un chip OPN2 (Mega Drive) u OPNA (PC-98) emulado';

  @override
  String get fmBanksBuiltIn => 'Integrados';

  @override
  String get fmBanksImported => 'Importados';

  @override
  String get fmBanksFilterHint => 'Filtrar por nombre';

  @override
  String get fmBanksNoMatch => 'Ningún banco coincide';

  @override
  String get fmBanksImportedEmpty =>
      'Aún no hay bancos importados. Suelta un archivo .wopl o .wopn en la ventana, ábrelo con Rewamp o impórtalo aquí.';

  @override
  String fmBankImported(String name, String engine) {
    return 'Banco «$name» importado y seleccionado para $engine';
  }

  @override
  String fmBankImportInvalid(String name) {
    return '«$name» no es un banco WOPL ni WOPN';
  }

  @override
  String fmBankDeleteConfirm(String name) {
    return '¿Eliminar el banco «$name»?';
  }

  @override
  String get fmBanksImportTile => 'Importar bancos…';

  @override
  String fmBanksImportSubtitle(String ext) {
    return 'Archivos $ext (de los editores de bancos o colecciones de Wohlstand). Decide la cabecera del archivo; los bancos importados se quitan desde la lista de bancos.';
  }

  @override
  String get fmEmuAccuracyVeryHigh => 'Muy fiel';

  @override
  String get fmEmuAccuracyGood => 'Fiel';

  @override
  String get fmEmuAccuracyApproximate => 'Aproximado';

  @override
  String get fmEmuCpuLight => 'Rápido';

  @override
  String get fmEmuCpuMedium => 'CPU moderada';

  @override
  String get fmEmuCpuHeavy => 'Exigente en CPU';

  @override
  String settingsDefaultFor(String format) {
    return 'Reproductor predeterminado para $format';
  }

  @override
  String get settingsDefaultForActive => 'Este motor reproduce este formato';

  @override
  String settingsDefaultForSet(String section) {
    return 'Toca para reproducir este formato con este motor; todas las opciones están también en «$section»';
  }

  @override
  String get settingsDecoderDosMidi => 'MIDI de juegos de DOS (XMI, MUS, HMI…)';

  @override
  String get playWithTitle => 'Reproducir con…';

  @override
  String playWithAuto(String engine) {
    return 'Automático ($engine)';
  }

  @override
  String get playWithPlayingNow => 'Sonando ahora';

  @override
  String get playWithRemember => 'Recordar esta elección';

  @override
  String get playWithRememberOn =>
      'Cada vez que suene este archivo (o el álbum)';

  @override
  String get playWithRememberOff => 'Solo para esta reproducción';

  @override
  String get playWithScopeFile => 'Este archivo';

  @override
  String get playWithScopeAlbum => 'Todo el álbum';

  @override
  String get playWithApply => 'Reproducir';

  @override
  String playWithCurrent(String engine) {
    return 'Motor: $engine';
  }

  @override
  String get settingsForgetPlayWith =>
      'Olvidar las elecciones de «Reproducir con…»';

  @override
  String settingsForgetPlayWithSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elecciones recordadas',
      one: '$count elección recordada',
      zero: 'Ninguna elección recordada',
    );
    return '$_temp0';
  }

  @override
  String get settingsForgetPlayWithBody =>
      'Se olvida todo lo recordado para un archivo o un álbum (motor, banco, SoundFont, modelo): vuelven a sonar con los valores predeterminados.';

  @override
  String get playWithBank => 'Banco de instrumentos';

  @override
  String playWithBankDefault(String name) {
    return 'Banco de los ajustes ($name)';
  }

  @override
  String get fmBankInUseTitle => 'Banco en uso';

  @override
  String fmBankInUseIntro(String name) {
    return '«$name» está elegido para:';
  }

  @override
  String fmBankInUseFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '$count archivo',
    );
    return '$_temp0';
  }

  @override
  String fmBankInUseAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count álbumes',
      one: '$count álbum',
    );
    return '$_temp0';
  }

  @override
  String get fmBankInUseOutro =>
      'Volverán a sonar con el banco de los ajustes del motor. ¿Eliminar de todos modos?';

  @override
  String playWithSoundfontDefault(String name) {
    return 'SoundFont de los ajustes ($name)';
  }

  @override
  String playWithMt32Default(String model) {
    return 'Ajuste: $model';
  }

  @override
  String get playWithOptionSetting => 'Ajuste';

  @override
  String get soundfontInUseTitle => 'SoundFont en uso';

  @override
  String get soundfontInUseOutro =>
      'Volverán a sonar con la SoundFont de los ajustes. ¿Eliminar de todos modos?';

  @override
  String get playWithTitleAlbum => 'Reproducir el álbum con…';

  @override
  String get playWithSave => 'Guardar';

  @override
  String get shortcutsTitle => 'Atajos de teclado';

  @override
  String get shortcutsSubtitle =>
      'Teclas de reproducción, visualizador y ventana';

  @override
  String get shortcutsHint =>
      'Las teclas sueltas se ignoran mientras un campo de texto tiene el foco. Las teclas del visualizador solo actúan cuando está visible.';

  @override
  String get shortcutsGroupTransport => 'Reproducción';

  @override
  String get shortcutsGroupVisualizer => 'Visualizador';

  @override
  String get shortcutsGroupWindow => 'Ventana y navegación';

  @override
  String get shortcutsKeySpace => 'Espacio';

  @override
  String get shortcutsKeyEscape => 'Esc';

  @override
  String get shortcutPlayPause => 'Reproducir / pausar';

  @override
  String get shortcutPrevTrack => 'Pista anterior';

  @override
  String get shortcutNextTrack => 'Pista siguiente';

  @override
  String get shortcutSeekBack10 => 'Retroceder 10 segundos';

  @override
  String get shortcutSeekForward10 => 'Avanzar 10 segundos';

  @override
  String get shortcutSeekBack60 => 'Retroceder 1 minuto';

  @override
  String get shortcutSeekForward60 => 'Avanzar 1 minuto';

  @override
  String get shortcutSeekPercent => 'Ir al 0 %…90 % de la pista';

  @override
  String get shortcutRepeat => 'Modo de repetición';

  @override
  String get shortcutShuffle => 'Aleatorio';

  @override
  String get shortcutFavorite => 'Favorito';

  @override
  String get shortcutSpeedDown => 'Más lento';

  @override
  String get shortcutSpeedUp => 'Más rápido';

  @override
  String get shortcutSpeedReset => 'Velocidad normal';

  @override
  String get shortcutVizNext => 'Visualizador siguiente';

  @override
  String get shortcutVizPrev => 'Visualizador anterior';

  @override
  String get shortcutVizControls => 'Mostrar los controles del visualizador';

  @override
  String get shortcutPmNext => 'projectM: preset siguiente';

  @override
  String get shortcutPmPrev => 'projectM: preset anterior';

  @override
  String get shortcutPmLock => 'projectM: bloquear el preset';

  @override
  String get shortcutPmRandom => 'projectM: orden aleatorio';

  @override
  String get shortcutPmPicker => 'projectM: lista de presets';

  @override
  String get shortcutMiniWindow => 'Minirreproductor';

  @override
  String get shortcutMiniViz => 'Minirreproductor con visualizador';

  @override
  String get shortcutAlwaysOnTop => 'Siempre visible';

  @override
  String get shortcutPlayer => 'Abrir / cerrar el reproductor';

  @override
  String get shortcutEscape => 'Cerrar el panel superior';

  @override
  String get shortcutQueue => 'Panel de la cola';

  @override
  String get shortcutSearch => 'Buscar';

  @override
  String get shortcutTabs => 'Pestañas, en el orden de la barra lateral';

  @override
  String get shortcutOpenFiles => 'Abrir archivos…';

  @override
  String get shortcutLinkFolder => 'Vincular una carpeta…';

  @override
  String get shortcutInfo => 'Información de la pista';

  @override
  String get shortcutSettings => 'Ajustes';

  @override
  String get shortcutFullscreen => 'Pantalla completa';

  @override
  String get shortcutHelp => 'Esta lista';

  @override
  String get navHelp => 'Ayuda';

  @override
  String get helpTitle => 'Ayuda';

  @override
  String get helpDocsTitle => 'Documentación en línea';

  @override
  String get helpDocsSubtitle =>
      'Guías paso a paso con capturas en rewamp.app (en inglés)';

  @override
  String get sleepTimerTitle => 'Temporizador de apagado';

  @override
  String get sleepTimerExplain =>
      'La reproducción se pausa tras el tiempo elegido, con un fundido en los últimos 30 segundos.';

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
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
    return 'Tiempo restante: $time';
  }

  @override
  String get sleepTimerOff => 'Desactivar';

  @override
  String get sleepTimerEnded =>
      'Temporizador finalizado: reproducción en pausa';

  @override
  String get sleepTimerNothingToPlay =>
      'No hay escuchas recientes con las que empezar';

  @override
  String get releaseNotesV15Famitracker =>
      'Los módulos de FamiTracker (.ftm, .0cc, .dnm) ahora suenan con el propio motor de Dn-FamiTracker — el sonido que oía el compositor — con sus pistas, voces, patrones y velocidad nativa. Furnace sigue disponible en «Reproducir con…».';

  @override
  String get releaseNotesV15Radio =>
      'Listas: botones Radio y Sorpresa en cada lista, y en la pantalla de listas para escuchar de todas a la vez.';

  @override
  String get releaseNotesV15Fades =>
      'Ajustes → Motores: elige cuánto dura el fundido de la música NSF con Game Music Emu, y la música HES/SGC con NEZplug ahora se desvanece en lugar de cortarse en seco.';

  @override
  String get releaseNotesV15Notes =>
      'Visualizadores: una nota que se vuelve a tocar a la misma altura aparece ahora como una nota nueva en la notación, el piano y la vista de patrones (NES y sus chips de expansión).';

  @override
  String get releaseNotesV15Playlists =>
      'Listas M3U: se abren directamente desde el explorador de archivos; se muestran el álbum, el artista y el compositor de su cabecera, y una lista de un solo tema GBS reproduce el correcto.';

  @override
  String get releaseNotesV15Intro =>
      'Ajustes → General: una nueva opción omite la intro al iniciar.';

  @override
  String get releaseNotesV15Fixes =>
      'Corregido: los favoritos que se deshacían solos tras una sincronización, el osciloscopio Square 2 de la música de GBA (GSF), que mostraba también el canal Wave, el filtro SID que volvía tras rebobinar, las letras acentuadas en títulos y autores de AdLib, y el artista que faltaba en el reproductor en archivos de música chiptune que lo indican.';

  @override
  String get releaseNotesV15EngineFixes =>
      'También corregido: los osciloscopios de GBA van al compás del sonido, las muestras de NES (DPCM) ya no se cortan en el osciloscopio de los archivos VGM, y las canciones de Furnace ya no suenan demasiado lentas ni con deslizamientos de tono erróneos cuando el tracker Furnace está instalado en el mismo ordenador.';

  @override
  String get releaseNotesV15Platforms =>
      'Android: notas y osciloscopios sincronizados con el sonido y de nuevo fluidos con Dolby Atmos; en las carpetas vinculadas, los NSF y GBS muestran todas sus pistas, los .vgz se abren y los temas que vienen de un archivo comprimido siguen en las listas tras vaciar la caché. Android y Linux: ya se reproducen los conjuntos PSF cuya biblioteca usa otras mayúsculas y minúsculas.';

  @override
  String get settingsRenderBackend => 'Motor de renderizado';

  @override
  String get settingsRenderBackendAuto => 'Automático';

  @override
  String get settingsRenderBackendAutoHint =>
      'Impeller en Mac con Apple Silicon, Skia en Mac Intel';

  @override
  String get settingsRenderBackendImpellerHint =>
      'Renderizado moderno, efecto cristal completo. Puede corromper el texto en algunos Mac Intel.';

  @override
  String get settingsRenderBackendSkiaHint =>
      'Renderizado clásico, más seguro en Mac Intel. Efecto cristal simplificado.';

  @override
  String settingsRenderBackendActive(String name) {
    return 'Activo: $name';
  }

  @override
  String get settingsRenderBackendRestart => 'Se aplica en el próximo inicio';

  @override
  String get carPlayNext => 'Pista siguiente';

  @override
  String get carPlayPrevious => 'Pista anterior';

  @override
  String get settingsCarPlayCreditTitle => 'CarPlay & Siri';

  @override
  String get settingsCarPlayCreditSubtitle =>
      'Contribución original: Heine Kastbjerg (bstrr)';

  @override
  String get liveTitle => 'En directo';

  @override
  String livePill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en línea',
      one: '$count en línea',
    );
    return '$_temp0';
  }

  @override
  String liveSubOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas en Rewamp ahora mismo',
      one: '$count persona en Rewamp ahora mismo',
    );
    return '$_temp0';
  }

  @override
  String liveSubListening(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count escuchando',
      one: '$count escuchando',
    );
    return '$_temp0';
  }

  @override
  String get liveBucketNow => 'Sonando ahora';

  @override
  String get liveBucketHour => 'Esta hora';

  @override
  String get liveBucketToday => 'Hoy, más temprano';

  @override
  String liveNListening(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count escuchando',
      one: '$count escuchando',
    );
    return '$_temp0';
  }

  @override
  String liveNPlays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count escuchas',
      one: '$count escucha',
    );
    return '$_temp0';
  }

  @override
  String get liveEmpty => 'Nada que mostrar por ahora.';

  @override
  String get livePrivacy => 'Anónimo: solo pistas, nunca quién escucha.';

  @override
  String get liveUnavailable => 'Aún no disponible.';

  @override
  String get settingsShareListeningTitle =>
      'Mostrar mis escuchas en En directo';

  @override
  String get settingsShareListeningSubtitle =>
      'Tus escuchas siguen contando para tus estadísticas y las listas; simplemente nunca aparecen en En directo.';

  @override
  String get settingsLiveShowSelfTitle =>
      'Ver también mis escuchas en En directo';

  @override
  String get settingsLiveShowSelfSubtitle =>
      'En directo normalmente omite lo que escuchas tú. Solo cambia lo que ves tú, no lo que ven los demás.';

  @override
  String get shortcutVizInfo => 'Mostrar el nombre de la pista y del preset';

  @override
  String get handoffTitle => 'Continuar donde lo dejaste';

  @override
  String get handoffResume => 'Reanudar aquí';

  @override
  String get handoffDismiss => 'Descartar';

  @override
  String get handoffGone => 'Estas pistas ya no están disponibles.';

  @override
  String get statsRhythm => 'Ritmo de escucha';

  @override
  String get statsFavHour => 'Hora favorita';

  @override
  String get statsFavDay => 'Día favorito';

  @override
  String get statsRecordDay => 'Día récord';

  @override
  String get statsStreakCurrent => 'Racha actual';

  @override
  String get statsStreakLongest => 'Racha más larga';

  @override
  String statsDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String get statsDiscovery => 'Descubrimientos';

  @override
  String get statsNewTracks => 'Pistas nuevas';

  @override
  String get statsNewArtists => 'Artistas nuevos';

  @override
  String get statsNewAlbums => 'Álbumes nuevos';

  @override
  String get statsDiscoveryShare => 'Escuchas de pistas nuevas';

  @override
  String get statsByPlatform => 'Por plataforma';

  @override
  String get statsVsPrevious => 'respecto al periodo anterior';

  @override
  String get statsHabits => 'Cómo escuchas';

  @override
  String get statsAvgPlay => 'Escucha media';

  @override
  String get statsCompleted => 'Escuchadas hasta el final';

  @override
  String get statsOnRepeat => 'En bucle';

  @override
  String get statsTop10Share => 'Cuota de tus 10 artistas principales';

  @override
  String get statsByEra => 'Por época';

  @override
  String get statsByDevice => 'Por dispositivo';

  @override
  String get statsPodiumPlays => 'Escuchas de pistas premiadas';

  @override
  String get liveOnlyYou => 'eres tú';

  @override
  String get liveIncludingYou => 'incluido tú';

  @override
  String get vizLayoutSolo => 'Mostrar solo este visualizador';

  @override
  String get vizLayoutShowAll => 'Mostrar todos los visualizadores';

  @override
  String get settingsVizLayoutReset =>
      'Restablecer la disposición de los visualizadores';

  @override
  String get settingsVizLayoutHint =>
      'Combina varios visualizadores: arrastra un botón de visualizador hasta la vista. Mantén pulsado un visualizador para moverlo y arrástralo fuera de la vista para quitarlo.';

  @override
  String get quizTitle => 'Blind test';

  @override
  String get quizPlay => 'Jugar';

  @override
  String get quizStart => 'Empezar';

  @override
  String get quizNext => 'Siguiente';

  @override
  String get quizSeeResult => 'Ver el resultado';

  @override
  String quizRules(int count, int seconds) {
    return '$count fragmentos. Tienes $seconds s por fragmento: cuanto antes respondas, más puntos. Las teclas 1 a 4 responden, Intro pasa al siguiente.';
  }

  @override
  String quizIntroShort(int count, int seconds) {
    return '$count fragmentos de $seconds s, cuatro respuestas cada uno. Cuanto antes respondas, más puntos.';
  }

  @override
  String get quizSeriesGames => 'Retro gaming';

  @override
  String get quizSeriesScene => 'Demoscene y trackers';

  @override
  String get quizSeriesMicro8 => 'Ordenadores de 8 bits';

  @override
  String get quizSeriesMicro16 => 'Ordenadores de 16 bits';

  @override
  String get quizSeriesHintGames => 'Consolas y arcade: adivina el juego';

  @override
  String get quizSeriesHintScene =>
      'Melodías premiadas en demoparties: adivina la melodía, su compositor o la demo';

  @override
  String get quizSeriesHintMicro8 =>
      'C64, Atari XL, ZX Spectrum: adivina la melodía o su compositor';

  @override
  String get quizSeriesHintMicro16 =>
      'Atari ST y Amiga: adivina el juego, la melodía o su compositor';

  @override
  String get quizNoStats =>
      'Juega una serie diaria para empezar tus estadísticas.';

  @override
  String quizStGood(int correct, int total) {
    return 'respuestas correctas ($correct / $total)';
  }

  @override
  String get quizStPoints => 'puntos';

  @override
  String get quizStDone => 'series diarias jugadas';

  @override
  String quizStStreak(int best) {
    return 'días seguidos (récord: $best)';
  }

  @override
  String get quizStPerfect => 'partidas perfectas';

  @override
  String quizNGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partidas',
      one: '$count partida',
    );
    return '$_temp0';
  }

  @override
  String get quizPreparing => 'Preparando los fragmentos…';

  @override
  String get quizReady =>
      'Los fragmentos están listos. El tiempo empieza con el primero.';

  @override
  String quizPrepStep(int done, int total, String mb) {
    return '$done / $total · $mb MB';
  }

  @override
  String get quizJudgeFail => 'El servidor no ha respondido.';

  @override
  String get quizRetry => 'Reintentar';

  @override
  String get quizRankedNote => 'Esta partida cuenta para la clasificación.';

  @override
  String get quizUnranked =>
      'Sin clasificar: el servidor no ha juzgado esta serie.';

  @override
  String get quizToday => 'Hoy';

  @override
  String get quizBackToday => 'Hoy';

  @override
  String quizNum(int number) {
    return 'n.º $number';
  }

  @override
  String get quizPrevDay => 'Día anterior';

  @override
  String get quizNextDay => 'Día siguiente';

  @override
  String quizDayDone(int done, int total) {
    return '$done / $total jugadas';
  }

  @override
  String quizRankOf(int rank, int players) {
    return 'puesto $rank de $players';
  }

  @override
  String quizCrowd(int players, int pct) {
    String _temp0 = intl.Intl.pluralLogic(
      players,
      locale: localeName,
      other: '$players jugadores · media $pct %',
      one: '$players jugador · media $pct %',
    );
    return '$_temp0';
  }

  @override
  String get quizBoard => 'Clasificación';

  @override
  String get quizTabToday => 'Hoy';

  @override
  String get quizTabDay => 'Ese día';

  @override
  String get quizTabWeek => '7 días';

  @override
  String get quizTabAll => 'Desde siempre';

  @override
  String get quizBoardSoon => 'La clasificación llegará pronto.';

  @override
  String get quizBoardEmpty => 'Nadie ha jugado todavía. ¡Sé el primero!';

  @override
  String quizBoardFoot(int players, int pct) {
    String _temp0 = intl.Intl.pluralLogic(
      players,
      locale: localeName,
      other: '$players jugadores · media $pct %',
      one: '$players jugador · media $pct %',
    );
    return '$_temp0';
  }

  @override
  String quizBetterThan(int pct) {
    return 'superas al $pct % de los jugadores';
  }

  @override
  String get quizAnonPlayer => 'Jugador anónimo';

  @override
  String get quizYou => '(tú)';

  @override
  String quizShadowRank(int rank) {
    return 'Serías el n.º $rank. Inicia sesión para entrar en la clasificación.';
  }

  @override
  String get quizSignInBoard =>
      'Inicia sesión para aparecer en la clasificación.';

  @override
  String get quizMyStats => 'Mis resultados';

  @override
  String get quizTraining => 'Práctica';

  @override
  String get quizTrainingHint =>
      'Un sorteo al azar en el tema que elijas. No se guarda nada.';

  @override
  String quizDaily(int number) {
    return 'Serie diaria n.º $number';
  }

  @override
  String get quizFree => 'Juego libre';

  @override
  String get quizAllSeries => 'Todas las series';

  @override
  String get quizAskAlbum => '¿De qué juego o álbum es?';

  @override
  String get quizAskArtist => '¿Quién lo compuso?';

  @override
  String get quizAskTitle => '¿Qué melodía es?';

  @override
  String get quizAskProduction => '¿De qué demo es la banda sonora?';

  @override
  String quizRight(int points) {
    return '¡Correcto! +$points';
  }

  @override
  String get quizWrong => 'Incorrecto';

  @override
  String get quizTimeUp => 'Se acabó el tiempo';

  @override
  String get quizPts => 'pts';

  @override
  String quizScore(int correct, int total) {
    return '$correct / $total correctas';
  }

  @override
  String get quizAlreadyDone => 'Ya jugada: esta puntuación es la que cuenta.';

  @override
  String get quizPractice => 'Volver a jugar (práctica)';

  @override
  String get quizPracticeNote =>
      'Partida de práctica: se conserva la puntuación de tu primer intento.';

  @override
  String get quizShare => 'Compartir';

  @override
  String get quizCopied => 'Resultado copiado';

  @override
  String get quizSkipped => 'Fragmento no disponible, omitido';

  @override
  String get quizTooFew =>
      'Ahora mismo no hay suficientes fragmentos reproducibles para esta serie.';

  @override
  String get quizSignInHint =>
      'Inicia sesión para guardar tus puntuaciones en tu cuenta, en todos tus dispositivos.';

  @override
  String quizNudge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Blind test de hoy: $count series por jugar',
      one: 'Blind test de hoy: $count serie por jugar',
    );
    return '$_temp0';
  }

  @override
  String get quizSetHome => 'Recordatorio diario en Inicio';

  @override
  String get quizSetHomeHelp =>
      'Un pequeño enlace en la página de Inicio mientras quede una serie diaria por jugar. La entrada Blind test sigue en la barra de navegación.';

  @override
  String get quizPrevMonth => 'Mes anterior';

  @override
  String get quizNextMonth => 'Mes siguiente';

  @override
  String get quizCalAllDone => 'Todo jugado este mes';

  @override
  String quizCalTodo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series por jugar este mes',
      one: '$count serie por jugar este mes',
    );
    return '$_temp0';
  }

  @override
  String get quizLegendTodo => 'por jugar';

  @override
  String get quizLegendDone => 'jugada (puntuación)';

  @override
  String get quizCustom => 'Quiz personalizado';

  @override
  String get quizCustomHint =>
      'Elige la serie, la plataforma, los años y los tipos de pregunta, y comparte el enlace: el mismo quiz para todos.';

  @override
  String get quizCreate => 'Crear el quiz';

  @override
  String get quizAnother => 'Otro sorteo';

  @override
  String get quizEditCriteria => 'Cambiar los criterios';

  @override
  String get quizWholeCatalogue => 'Todo el catálogo';

  @override
  String get quizPodiumOnly => 'Solo melodías premiadas';

  @override
  String get quizAnyPlatform => 'Ninguna marcada = cualquier plataforma.';

  @override
  String get quizFSeries => 'Series';

  @override
  String get quizFSeriesHint => 'Ninguna marcada = todo el catálogo.';

  @override
  String get quizFPlatform => 'Plataformas';

  @override
  String get quizFYears => 'Años';

  @override
  String get quizFPodium => 'Competiciones';

  @override
  String get quizFKinds => 'Preguntas';

  @override
  String get quizFLength => 'Duración';

  @override
  String get quizKindNameAlbum => 'Juego o álbum';

  @override
  String get quizKindNameArtist => 'Compositor';

  @override
  String get quizKindNameTitle => 'Melodía';

  @override
  String get quizKindNameProduction => 'Demo';

  @override
  String quizNClips(int count) {
    return '$count fragmentos';
  }

  @override
  String get quizFCollections => 'O elige colecciones una a una';

  @override
  String get quizPickArtists => 'Artistas';

  @override
  String get quizPickAlbums => 'Juegos / álbumes';

  @override
  String get quizPickGroups => 'Grupos';

  @override
  String get quizPickParties => 'Parties';

  @override
  String get quizPickChips => 'Chips de sonido';

  @override
  String get quizPickPublishers => 'Editores';

  @override
  String get quizPickGenres => 'Géneros de juego';

  @override
  String get quizPickSearch => 'Buscar… (Intro: añadir todo)';

  @override
  String quizPickAdded(int count) {
    return 'Añadidos: $count';
  }

  @override
  String quizPickCapped(int max) {
    return 'límite de $max por lista alcanzado';
  }

  @override
  String get quizPickNone => 'No se encontró nada';

  @override
  String get quizPickHint =>
      'Dentro de una lista: cualquiera. Entre listas: todas deben coincidir. Los álbumes elegidos se añaden tal cual.';

  @override
  String get quizCounting => 'Contando…';

  @override
  String quizPoolSize(int count) {
    return '$count melodías coinciden: hay variedad de sobra. El quiz elige entre las más escuchadas.';
  }

  @override
  String quizPoolThin(int count) {
    return 'Solo $count melodías coinciden: poca variedad, los mismos fragmentos volverán a menudo.';
  }

  @override
  String quizTooNarrow(int count) {
    return '$count melodías coinciden: no basta para un quiz.';
  }

  @override
  String get quizTooMany =>
      'Demasiadas combinaciones: acorta las listas (12 combinaciones como máximo).';

  @override
  String get quizSave => 'Guardar';

  @override
  String get quizQuizName => 'Nombre del quiz';

  @override
  String quizSavedAs(String name) {
    return 'Guardado como «$name»';
  }

  @override
  String get quizSavedToast => 'Quiz guardado';

  @override
  String get quizShareLink => 'Compartir el enlace';

  @override
  String get quizLinkCopied => 'Enlace copiado';

  @override
  String get quizMyQuizzes => 'Mis quiz';

  @override
  String get quizRemove => 'Quitar';

  @override
  String get quizFSize => 'Tamaño de descarga';

  @override
  String get quizFSizeHint =>
      'Descarga máxima permitida por fragmento (archivo o archivo comprimido del juego). Las pistas más pesadas se descartan.';

  @override
  String quizSizeMax(int size) {
    return '$size MB máx. por fragmento';
  }

  @override
  String get quizSizeNoLimit => 'Sin límite';

  @override
  String quizSizeConfirm(int count, String mb) {
    return 'Este quiz descarga $mb MB para $count fragmentos. Todo se carga antes de la primera pregunta.';
  }

  @override
  String quizSizeUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tamaño desconocido para $count fragmentos: se sabrá al cargar.',
      one: 'Tamaño desconocido para un fragmento: se sabrá al cargar.',
    );
    return '$_temp0';
  }

  @override
  String get quizMbUnit => 'MB';

  @override
  String get quizMakeTitle => 'Crear un blind test';

  @override
  String get searchCategoryMusicGenre => 'Géneros musicales';

  @override
  String get searchCategoryGameGenre => 'Géneros de juego';

  @override
  String get songViewOnSite => 'Ver en el sitio de origen';

  @override
  String songAfterComposers(String names) {
    return 'Basado en la obra de $names';
  }

  @override
  String get songListenOriginal => 'Escuchar el original';

  @override
  String get songOriginalProduction => 'Producción original';

  @override
  String get songOriginalSoundtrack => 'Banda sonora original';

  @override
  String get albumInfo => 'Información del álbum';

  @override
  String get albumCreditArrangers => 'Arreglistas';

  @override
  String get albumCreditComposers => 'Compositores';

  @override
  String get albumCreditDirectors => 'Dirección';

  @override
  String get albumCreditAssistantDirectors => 'Dirección adjunta';

  @override
  String get albumCreditPerformers => 'Intérpretes';

  @override
  String get albumCreditArtwork => 'Ilustraciones';

  @override
  String get albumCreditLyrics => 'Letras';

  @override
  String get albumCreditAudioEngineers => 'Ingenieros de sonido';

  @override
  String songGuessedArtists(String names) {
    return 'Atribución probable: $names';
  }

  @override
  String get songGuessedArtistsNote =>
      'Deducida por The Mod Archive a partir del nombre del archivo o de los textos del módulo.';

  @override
  String modarchiveChartRank(int rank) {
    return 'N.º $rank en The Mod Archive';
  }

  @override
  String modarchiveDownloads(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString descargas',
      one: '$countString descarga',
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
      other: '$countString favoritos',
      one: '$countString favorito',
    );
    return '$_temp0';
  }

  @override
  String modarchiveMemberRating(String rating) {
    return 'Miembros: $rating/10';
  }

  @override
  String modarchiveReviewerRating(String rating) {
    return 'Críticos: $rating/10';
  }

  @override
  String modarchiveReviewCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString reseñas',
      one: '$countString reseña',
    );
    return '$_temp0';
  }

  @override
  String get modarchiveFeatured => 'Selección del equipo del sitio';

  @override
  String modarchiveLicense(String license) {
    return 'Licencia: $license';
  }

  @override
  String get quizCmpOpen => 'Comparar con tus estadísticas';

  @override
  String get quizCmpTitle => 'Comparar';

  @override
  String get quizCmpYou => 'Tú';

  @override
  String get quizCmpVs => 'contra';

  @override
  String get quizCmpNone => 'No jugado';

  @override
  String get quizCmpHidden => 'Este jugador no comparte sus estadísticas.';

  @override
  String get quizCmpEmpty => 'Nada que comparar en este periodo.';

  @override
  String get quizCmpOnlyThem =>
      'Juega una serie del día para ver aquí tus propias cifras.';

  @override
  String get quizCmpNeedPublic =>
      'Haz visibles tus propias estadísticas para compararte con otros jugadores.';

  @override
  String get quizCmpPublicLabel =>
      'Mis estadísticas del blind test son visibles';

  @override
  String get quizCmpPublicHelp =>
      'Los demás jugadores pueden compararlas con las suyas, y tú puedes compararte con ellos. Si lo desmarcas, tus partidas siguen en la clasificación.';

  @override
  String get quizCmpPoints => 'Puntos';

  @override
  String get quizCmpAccuracy => 'Respuestas correctas';

  @override
  String get quizCmpGames => 'Partidas jugadas';

  @override
  String get quizCmpSpeed => 'Tiempo medio de respuesta';

  @override
  String get quizCmpBest => 'Mejor partida';

  @override
  String get quizCmpDuel => 'Cara a cara';

  @override
  String get quizCmpDuelWins => 'Partidas ganadas';

  @override
  String get quizCmpMetric => 'Medida';

  @override
  String get quizCmpSeconds => 's';

  @override
  String get quizCmpMetricCumul => 'Puntos acumulados';

  @override
  String get quizCmpMetricPoints => 'Puntos por día';

  @override
  String get quizCmpMetricAccuracy => 'Respuestas correctas (%)';

  @override
  String get quizCmpTabOverview => 'Resumen';

  @override
  String get quizCmpTabSeries => 'Por serie';

  @override
  String get quizCmpTabKinds => 'Por tipo de pregunta';

  @override
  String get quizCmpTabPlatforms => 'Por plataforma';

  @override
  String get quizCmpTabDays => 'Por día';

  @override
  String quizCmpDuelFoot(int games, int ties) {
    return 'Partidas jugadas por ambos: $games · empates: $ties';
  }

  @override
  String get quizCmpSaveFailed =>
      'No se pudo guardar el ajuste. Inténtalo de nuevo.';

  @override
  String get quizCmpToSetting => 'Abrir el ajuste';

  @override
  String get iosDocumentsHint => 'Pon tu música en la carpeta My Music';

  @override
  String get artistNoCovers => 'Sin versiones';

  @override
  String get artistCovers => 'Versiones';

  @override
  String get artistCoversOnly => 'Solo versiones';
}
