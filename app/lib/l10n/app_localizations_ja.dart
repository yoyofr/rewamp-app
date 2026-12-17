// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get navHome => 'ホーム';

  @override
  String get navSearch => '検索';

  @override
  String get navLocal => 'ローカル';

  @override
  String get settingsTabsOrderTitle => 'タブの順序';

  @override
  String get settingsTabsOrderSubtitle =>
      'ドラッグして並べ替えます。上位4つが下部バーに、残りは「その他」に入ります。';

  @override
  String get settingsTabsInBar => 'バーに表示';

  @override
  String get settingsTabsInMore => '「その他」に格納';

  @override
  String get settingsLaunchTab => '起動時のタブ';

  @override
  String get settingsLaunchTabSubtitle => 'アプリを開くタブ';

  @override
  String get navLibrary => 'ライブラリ';

  @override
  String get noFileSelected => 'ファイルが選択されていません';

  @override
  String get openFile => 'ファイルを開く';

  @override
  String get pickerLabelAudio => 'オーディオ';

  @override
  String get formatNotSupported => '非対応のフォーマットです';

  @override
  String playbackFormatUnsupported(String file, String ext) {
    return 'サポートされていない形式: $file（.$ext）';
  }

  @override
  String playbackFileMissing(String file) {
    return 'この端末にありません: $file';
  }

  @override
  String playbackFileGone(String file) {
    return 'ファイルはサーバーにありません: $file';
  }

  @override
  String playbackTrackNotInArchive(String file) {
    return '$file はアルバムのアーカイブに入っていません。リップが一覧に載せているだけで、実体がありません。';
  }

  @override
  String playbackSourceTimeout(String host) {
    return '$host が応答しませんでした。接続を確認して、もう一度お試しください。';
  }

  @override
  String get failedToLoadFile => 'ファイルを読み込めませんでした';

  @override
  String get libraryEmptyHint => 'アーティスト、アルバム、プレイリストが\nここに表示されます。';

  @override
  String get libraryPlaylists => 'プレイリスト';

  @override
  String get libraryArtists => 'アーティスト';

  @override
  String get libraryAlbums => 'アルバム';

  @override
  String get libraryTracks => '曲';

  @override
  String get libraryFavorites => 'お気に入り';

  @override
  String get libraryFavoritesSubtitle => 'お気に入りの曲の自動プレイリスト';

  @override
  String get libraryRecentlyAdded => '最近追加した項目';

  @override
  String get libraryEmpty => 'まだ何もありません';

  @override
  String get libraryRemoved => 'ライブラリから削除しました';

  @override
  String get searchHint => '検索…';

  @override
  String get searchTypePlaceholder => 'タイトル、アーティスト、アルバムを入力…';

  @override
  String get searchNoResults => '結果がありません';

  @override
  String get searchDownloading => 'ダウンロード中…';

  @override
  String searchError(String message) {
    return 'エラー: $message';
  }

  @override
  String get tabAll => '曲';

  @override
  String get tabArtists => 'アーティスト';

  @override
  String get tabAlbums => 'アルバム';

  @override
  String get tabProductions => 'プロダクション';

  @override
  String get filterWithVideo => '動画あり';

  @override
  String get videoUnavailable => 'この動画は再生できません';

  @override
  String get noItems => '項目がありません';

  @override
  String get sortRelevance => '関連度';

  @override
  String get sortAZ => 'A–Z';

  @override
  String get recentlyPlayed => '最近再生した項目';

  @override
  String get noRecentTracks => '最近再生した曲はありません';

  @override
  String get playerSourceLocal => 'ローカル';

  @override
  String get homePlayFiles => 'ファイルを再生';

  @override
  String get homePlayFolder => 'フォルダを再生';

  @override
  String get homeSectionsOrderTitle => 'セクションの順序';

  @override
  String get homeSectionsOrderSubtitle => 'ドラッグしてホーム画面を好みの順に並べ替えます。';

  @override
  String get homeSectionsOrderReset => '既定の順序';

  @override
  String get homeSectionsOrderSettings => 'ホーム画面のセクション順序';

  @override
  String countTotal(int loaded, String total) {
    return '$loaded / $total 件';
  }

  @override
  String countLoadingMore(int loaded) {
    return '$loaded 件読み込み済み…';
  }

  @override
  String countComplete(int loaded) {
    return '$loaded 件';
  }

  @override
  String countScrollMore(int loaded) {
    return '$loaded 件読み込み済み — スクロールしてさらに表示';
  }

  @override
  String countNLoaded(int n) {
    return '$n 件読み込み済み';
  }

  @override
  String countFilesLoaded(int n) {
    return '$n 件のファイル';
  }

  @override
  String get browseFilterByTitle => 'タイトルで絞り込み…';

  @override
  String get browseNoSongs => '曲がありません';

  @override
  String get browseByFormat => 'フォーマット別';

  @override
  String get browseByFormatSubtitle => 'MOD, XM, S3M, IT…';

  @override
  String get browseFilterByFormat => 'フォーマットで絞り込み…';

  @override
  String get browseByPlatform => 'プラットフォーム別';

  @override
  String get browseByPlatformSubtitle => 'NES, SNES, Mega Drive, PlayStation…';

  @override
  String get browsePlatformNameHint => 'プラットフォーム名…';

  @override
  String get browseByChip => 'サウンドチップ別';

  @override
  String get browseByChipSubtitle => 'YM2612, SPC700, APU…';

  @override
  String get browseChipHint => '例: YM2612, SPC700…';

  @override
  String get browseOk => 'OK';

  @override
  String get browseByArtist => 'アーティスト別';

  @override
  String get browseByArtistSubtitle => '作曲者を見る';

  @override
  String get browseFilterByName => '名前で絞り込み…';

  @override
  String get browseNoArtistFound => 'アーティストが見つかりません';

  @override
  String get browseNoArtistsAvailable => 'アーティストがいません';

  @override
  String get browseNoArtist => 'アーティストなし';

  @override
  String get browseNoAlbum => 'アルバムなし';

  @override
  String get browseTopPacks => 'トップパック';

  @override
  String get browseTopPacksSubtitle => '評価の高いパック';

  @override
  String browseTopPacksLabel(String collection) {
    return 'トップパック — $collection';
  }

  @override
  String get browseLatestPacks => '最新パック';

  @override
  String get browseLatestPacksSubtitle => '最近追加されたもの';

  @override
  String browseLatestPacksLabel(String collection) {
    return '最新パック — $collection';
  }

  @override
  String get browseAllSongs => 'すべての曲';

  @override
  String get browseAllSongsSubtitleAlpha => 'アルファベット順に見る';

  @override
  String get browseAlphabetical => 'アルファベット順';

  @override
  String browseAllLabel(String collection) {
    return 'すべて — $collection';
  }

  @override
  String get browseCollections => 'コレクション';

  @override
  String browseFilesCount(String count) {
    return '$count 件のファイル';
  }

  @override
  String get browseIndexing => 'インデックス作成中';

  @override
  String browseFilterFacet(String name) {
    return '$name を絞り込み…';
  }

  @override
  String get browseAllYears => 'すべての年';

  @override
  String get browseAllYearsSubtitle => 'パーティーのすべての曲';

  @override
  String get browseNoCompo => 'このパーティーのコンポは登録されていません。';

  @override
  String get browseOthers => 'その他';

  @override
  String browseCompoEntries(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n エントリー — ランキング',
    );
    return '$_temp0';
  }

  @override
  String get browsePlayPlaylist => 'プレイリストを再生';

  @override
  String get browsePlayAllRanked => 'すべて再生（ランキング順）';

  @override
  String browsePlaylistTracksRanked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 曲 — ランキング順',
    );
    return '$_temp0';
  }

  @override
  String get browseByAlbums => 'アルバム別に見る';

  @override
  String get browsePlayAll => 'すべて再生';

  @override
  String get browseShuffle => 'シャッフル';

  @override
  String get browseSearchInFolder => 'このフォルダ内を検索…';

  @override
  String get browseFilterThisList => 'このリストを絞り込み…';

  @override
  String get browseSearchSubfolders => 'サブフォルダーを検索';

  @override
  String get browseEmptyFolder => '空のフォルダ';

  @override
  String browsePlaybackError(String message) {
    return '再生できません: $message';
  }

  @override
  String browseTracksCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 曲',
    );
    return '$_temp0';
  }

  @override
  String get browseViewMode => '表示';

  @override
  String get browseViewList => 'リスト';

  @override
  String get browseViewGrid => 'グリッド';

  @override
  String get browseViewGridCompact => 'コンパクトグリッド';

  @override
  String get browseSearchAlbum => 'アルバムを検索…';

  @override
  String get browseSearchArtist => 'アーティストを検索…';

  @override
  String get browsePlayAlbum => 'アルバムを再生';

  @override
  String get searchDownloadingAlbum => 'アルバムをダウンロード中…';

  @override
  String get searchCategoryChip => 'チップ';

  @override
  String get searchCategoryGroup => 'グループ';

  @override
  String get artistRealName => '本名';

  @override
  String get artistAliases => '別名';

  @override
  String get artistBorn => '生年';

  @override
  String get artistInterview => 'インタビュー';

  @override
  String get audioOutput => 'オーディオ出力';

  @override
  String get audioOutputSystemDefault => 'システムのデフォルト';

  @override
  String get vizRangeAuto => '自動';

  @override
  String get contextNotes => 'ノート';

  @override
  String get notePlacedBadge => 'コンペ入賞';

  @override
  String groupMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 人のメンバー',
    );
    return '$_temp0';
  }

  @override
  String get groupViewSongs => '曲を表示';

  @override
  String artistModules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count モジュール',
    );
    return '$_temp0';
  }

  @override
  String get searchCategoryParty => 'パーティー';

  @override
  String get searchCategoryYear => '年';

  @override
  String get searchCategoryOrigin => '出典';

  @override
  String get searchCategoryProduction => 'プロダクション';

  @override
  String get searchCategoryProductionType => 'プロダクション種別';

  @override
  String get searchCategoryPublisher => 'パブリッシャー';

  @override
  String get searchCategoryDeveloper => '開発元';

  @override
  String get searchCategoryArcadeBoard => 'アーケード基板';

  @override
  String get searchCategorySaga => 'サーガ';

  @override
  String get searchCategoryGenre => 'ジャンル';

  @override
  String get searchViaArtist => 'アーティスト経由';

  @override
  String get searchViaAlbum => 'アルバム経由';

  @override
  String get searchViaSong => '曲経由';

  @override
  String get searchSortPopular => '人気';

  @override
  String get searchSortYear => '年';

  @override
  String get searchSortRandom => 'ランダム';

  @override
  String get searchSortRating => '評価';

  @override
  String statsTopPercent(int percent) {
    return '上位 $percent %';
  }

  @override
  String ratingVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 票',
    );
    return '$_temp0';
  }

  @override
  String get searchSortAsc => '昇順';

  @override
  String get searchSortDesc => '降順';

  @override
  String get searchFilters => 'フィルタ';

  @override
  String get searchExactSearch => '完全一致検索';

  @override
  String get searchExactSearchSubtitle => 'あいまい検索（fuzzy）を無効にします';

  @override
  String get searchTags => 'タグ';

  @override
  String searchTagSearchHint(String category) {
    return '「$category」内のタグを検索…';
  }

  @override
  String get searchTagTypeToSearch => '入力してタグを検索します。';

  @override
  String get searchTagsAndLogic => '複数のタグ = AND 条件。';

  @override
  String get searchFilterYear => '年';

  @override
  String get searchFilterAll => 'すべて';

  @override
  String searchYearRange(int min, int max) {
    return '$min – $max';
  }

  @override
  String get searchYearFilterNote => '年で絞り込むと、年不明の曲は除外されます。';

  @override
  String get searchMinRating => '評価 ≥';

  @override
  String get searchPodium => '表彰台';

  @override
  String get searchPodiumAny => 'すべての入賞';

  @override
  String get searchPodiumUnavailable => '表彰台フィルターはまだサーバーで利用できません';

  @override
  String searchRatingValue(String value) {
    return '★ $value';
  }

  @override
  String get searchCancel => 'キャンセル';

  @override
  String get searchReset => 'リセット';

  @override
  String get searchApply => '適用';

  @override
  String get searchClearRecent => '最近の検索を消去';

  @override
  String get searchBrowse => 'ブラウズ';

  @override
  String get searchBrowseHint =>
      'ファセット（グループ、チップ、年…）を選んでカタログを探すか、上のラジオ／サプライズを開始してください。';

  @override
  String get searchDidYouMean => '結果が少なめです — あいまい検索を試しますか？';

  @override
  String get searchYes => 'はい';

  @override
  String get featuredCommunityTitle => 'コミュニティの新着';

  @override
  String get searchPlaylistSourceAll => 'すべて';

  @override
  String get searchPlaylistSourceUser => 'コミュニティ';

  @override
  String get searchPlaylistSourceServer => 'Rewamp';

  @override
  String get searchFormat => 'フォーマット';

  @override
  String get searchPlatform => 'プラットフォーム';

  @override
  String get filterCollection => 'コレクション';

  @override
  String get videoWatchDemo => 'デモを見る';

  @override
  String get albumVideo => '動画';

  @override
  String searchFacetSelected(String label, String value) {
    return '$label: $value';
  }

  @override
  String searchCollectionLabel(String name) {
    return 'コレクション: $name';
  }

  @override
  String get searchCollectionAll => 'すべて';

  @override
  String get searchRadio => 'ラジオ';

  @override
  String get searchRadioTooltip => '現在のフィルタでランダムな再生キューを作成';

  @override
  String get searchSurprise => 'サプライズ';

  @override
  String get searchSurpriseTooltip => 'ランダムな 1 曲';

  @override
  String searchTabWithCount(String label, String count) {
    return '$label ($count)';
  }

  @override
  String get searchNoSongs => '曲がありません';

  @override
  String searchSongsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 曲',
    );
    return '$_temp0';
  }

  @override
  String searchAlbumsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 枚のアルバム',
    );
    return '$_temp0';
  }

  @override
  String searchAka(String name) {
    return '別名 $name';
  }

  @override
  String get searchChooseCollection => 'コレクションを選択';

  @override
  String get searchFilterCollections => 'コレクションを絞り込み…';

  @override
  String get searchFilterPlaceholder => '絞り込み…';

  @override
  String searchAllOf(String label) {
    return 'すべて（$label）';
  }

  @override
  String get searchNoMatch => '一致なし';

  @override
  String get searchNoPlaylist => 'プレイリストがありません';

  @override
  String get engineDescOpenmpt => 'トラッカーモジュール（MOD/XM/S3M/IT/…）';

  @override
  String get engineDescXmp => 'libopenmpt が読めないモジュール（.musx、.liq、.fnk…）';

  @override
  String get engineDescVgm => 'VGM/S98/GYM/DRO — サウンドチップ、チャンネル別スコープ';

  @override
  String get engineDescGme =>
      'NES/GB/SNES/PC-Engine/AY/HES/KSS/SAP + RSN アーカイブ';

  @override
  String get engineDescNsfplay => 'NES NSF/NSFe — チャンネル別ボイス';

  @override
  String get engineDescGbsplay => 'Game Boy GBS/GBR';

  @override
  String get engineDescCpc => 'Amstrad CPC — エミュレートした CPC 6128 で実行する .dsk ディスク';

  @override
  String get engineDescZxSpectrum =>
      'ZX Spectrum — エミュレートした Spectrum 48K/128K で実行する .tap テープ';

  @override
  String get engineDescSidplayfp => 'Commodore 64 SID（reSIDfp エンジン）';

  @override
  String get engineDescNez => 'PC-Engine HES + Sega SGC (SN76489/YM2413)';

  @override
  String get engineDescKss => 'MSX チップチューン（KSS/MGS/BGM/MPK/MBM/OPX）';

  @override
  String get engineDescFurnace => 'マルチチップのチップチューン .fur / DefleMask .dmf';

  @override
  String get engineDescDnft => 'FamiTracker .ftm / .0cc / .dnm — トラッカー自身のエンジン';

  @override
  String get engineDescZxtune =>
      'ZX Spectrum / AY (.ay/.vtx/.pt3/.stc/…) + .chp';

  @override
  String get engineDescUade => '68k エミュレーションによる Amiga カスタムチップ形式（約 320 拡張子）';

  @override
  String get engineDescHively => 'AHX / Hively Tracker (.ahx/.hvl/.thx)';

  @override
  String get engineDescAsap => 'Atari 8-bit POKEY (.sap/.rmt/.cmc/.tmc/…)';

  @override
  String get engineDescAdplug => 'AdLib OPL2/OPL3 (.d00/.hsc/.cmf/.a2m/.rol/…)';

  @override
  String get engineDescMidi => '標準 MIDI + SoundFont (.mid/.midi/.kar/.rmi)';

  @override
  String get engineDescHighlyExp => 'PlayStation PSF/PSF2';

  @override
  String get engineDescGsf => 'Game Boy Advance .gsf/.minigsf';

  @override
  String get engineDescVio2sf => 'Nintendo DS .2sf/.mini2sf';

  @override
  String get engineDescNcsf =>
      'Nintendo DS .ncsf/.minincsf — SDAT/SSEQ シンセ（16 ボイス）';

  @override
  String get engineDescV2m => 'V2M シンセ (.v2m/.v2mz)';

  @override
  String get engineDescSndh =>
      'Atari ST .sndh — 実機同等の 68000 エミュレーション + YM2149 + STE DAC · .ym (YM2–YM6, digidrums, SID)';

  @override
  String get engineDescLazyusf =>
      'Nintendo 64 .usf — R4300 エミュレーション + RSP オーディオ';

  @override
  String get engineDescWonderswan => 'WonderSwan .wsr — NEC V30MZ エミュレーション';

  @override
  String get engineDescQsf => 'Capcom QSound .qsf — Z80 + QSound チップ';

  @override
  String get engineDescHighlyTheoritical =>
      'Saturn .ssf / Dreamcast .dsf — 68000/ARM7 + SCSP';

  @override
  String get engineDescPt3 => 'ZX Spectrum .pt3 — 実機同等の AY-3-8910/YM2149 シンセ';

  @override
  String get engineDescOrganya => 'Cave Story .org — Pixel 純正エンジン';

  @override
  String get engineDescMinibae =>
      'Beatnik .rmf — Beatnik Audio Engine、90年代後半のウェブ・ゲーム音楽';

  @override
  String get engineDescNtgs =>
      'Apple IIGS（Ensoniq 5503）— NoiseTracker GS モジュール';

  @override
  String get engineDescRonKlaren => 'Amiga — Ron Klaren モジュール（.rk）';

  @override
  String get engineDescSamCop => 'SAM Coupé — SAA1099 を駆動する Z80 プログラム (.cop)';

  @override
  String get engineDescPxtone => 'Pixel のトラッカー — .ptcop/.pttune';

  @override
  String get engineDescSc68 =>
      'Atari ST (YM2149/STE) + Amiga (Paula) — emu68 による実機同等の 68000';

  @override
  String get engineDescPmd =>
      'PC-98 の Professional Music Driver — OPNA FM + SSG + PPZ8 サンプル';

  @override
  String get engineDescMdx => 'Sharp X68000 — .mdx（+ .pdx サンプル）、YM2151 FM';

  @override
  String get engineDescFmp => 'PC-98 の FMP ドライバ — OPNA + PPZ8（.opi/.ovi/.ozi）';

  @override
  String get engineDescEup => 'FM Towns の EUPHONY — YM2612 FM + PCM（.eup）';

  @override
  String get engineDescMac => 'ロスレス .ape';

  @override
  String get engineDescVgmstream => 'ゲームのストリーム音声フォーマット（700 以上、.rrds を含む）';

  @override
  String get engineDescMiniaudio => 'PCM/MP3/FLAC/OGG — フォールバックデコーダー';

  @override
  String browseCountSongs(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$loaded / $total 曲',
    );
    return '$_temp0';
  }

  @override
  String browseCountAlbums(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$loaded / $total 枚のアルバム',
    );
    return '$_temp0';
  }

  @override
  String browseCountArtists(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$loaded / $total アーティスト',
    );
    return '$_temp0';
  }

  @override
  String browseLoadedSongs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 曲',
    );
    return '$_temp0';
  }

  @override
  String browseLoadedAlbums(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 枚のアルバム',
    );
    return '$_temp0';
  }

  @override
  String browseLoadedArtists(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n アーティスト',
    );
    return '$_temp0';
  }

  @override
  String browseGroupsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n グループ',
    );
    return '$_temp0';
  }

  @override
  String get browseCountries => '国';

  @override
  String browseCountriesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n か国',
    );
    return '$_temp0';
  }

  @override
  String get browseFoldersCard => 'フォルダー';

  @override
  String get featuredTitle => '今日の注目';

  @override
  String featuredPartyNow(String party) {
    return '$party が開催中 — 過去の大会の入賞作品';
  }

  @override
  String featuredPartyStartsIn(int days, String party) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$party まであと $days 日 — 過去の大会の入賞作品',
    );
    return '$_temp0';
  }

  @override
  String featuredPartySeason(String series) {
    return '$series のシーズン — 過去の大会の入賞作品';
  }

  @override
  String featuredMonthReleased(String month, String year) {
    return '$year年$monthリリース';
  }

  @override
  String featuredAnniversaryYearsAgo(int age, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age 年前: $year 年のゲーム',
    );
    return '$_temp0';
  }

  @override
  String featuredMonthDecade(String decade) {
    return '$decade年代';
  }

  @override
  String featuredAnniversaryAge(int age, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age 年前: $year 年のゲーム',
    );
    return '$_temp0';
  }

  @override
  String featuredMonthHeader(String month) {
    return '$monthにリリース';
  }

  @override
  String get featuredAnniversaryHeader => '記念日';

  @override
  String get featuredBirthdayHeader => '今日の誕生日';

  @override
  String get featuredBirthdayWeekHeader => '今週の誕生日';

  @override
  String featuredBirthdayWeekHeaderRange(
      String header, String start, String end) {
    return '$header ($start – $end)';
  }

  @override
  String featuredBirthdayWeekArtist(String artist) {
    return '今週は$artistの誕生日';
  }

  @override
  String featuredGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'プレイリスト $count 件',
    );
    return '$_temp0';
  }

  @override
  String get commonRetry => '再試行';

  @override
  String get netErrorOffline =>
      'オフラインです。ダウンロード済みの音楽は再生できます。オンラインのコンテンツは接続が戻ると表示されます。';

  @override
  String get netErrorSlow =>
      'サーバーの応答に時間がかかりすぎています。ネットワークが不安定か、サーバーが混雑している可能性があります。応答が戻り次第、自動で再読み込みします。';

  @override
  String get netErrorServer => 'サーバーで問題が発生しています。しばらくしてからもう一度お試しください。';

  @override
  String get netErrorGeneric => 'このコンテンツを読み込めませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get netBannerOffline => 'オフライン — ダウンロード済みの音楽は再生できます';

  @override
  String get netBannerSlow => 'サーバーが応答しません — 自動で再試行中';

  @override
  String get commonOptions => 'オプション';

  @override
  String get commonDownload => 'ダウンロード';

  @override
  String get commonDeleteDownload => 'ダウンロードを削除';

  @override
  String get commonAddToPlaylist => 'プレイリストに追加';

  @override
  String get commonPlayNext => '次に再生';

  @override
  String get commonAddToQueueEnd => 'キューの最後に追加';

  @override
  String get commonAddToFavorites => 'お気に入りに追加';

  @override
  String get commonRemoveFromFavorites => 'お気に入りから削除';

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
  String get subsongDeleteDownloadTitle => 'このダウンロードを削除しますか？';

  @override
  String subsongDeleteDownloadBody(String path) {
    return 'ファイルとローカルの記録（履歴、曲）が削除されます。\n\n$path';
  }

  @override
  String get subsongReadTracksFailed => '曲を読み込めません';

  @override
  String subsongTrackNumber(int number) {
    return 'トラック $number';
  }

  @override
  String get subsongDefaultTrack => '既定のトラック';

  @override
  String subsongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count サブソング',
    );
    return '$_temp0';
  }

  @override
  String get subsongPlayAll => 'すべて再生';

  @override
  String get albumDownloading => 'アルバムをダウンロード中…';

  @override
  String albumDownloadingProgress(int done, int total) {
    return 'アルバムをダウンロード中…（$done/$total）';
  }

  @override
  String get albumDownloadToSeeTracks => 'アルバムをダウンロードすると曲が表示されます';

  @override
  String get albumNotDownloadedHint => 'アルバム未ダウンロード — 再生するとダウンロードされます';

  @override
  String albumTrackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲',
    );
    return '$_temp0';
  }

  @override
  String playChoiceSkippedShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '短い$count曲を除外',
    );
    return '$_temp0';
  }

  @override
  String get albumLoadingInfo => '詳細を読み込み中…';

  @override
  String albumAka(String label) {
    return '別名 $label';
  }

  @override
  String get albumPlayAlbum => 'アルバムを再生';

  @override
  String libraryItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項目',
    );
    return '$_temp0';
  }

  @override
  String get libraryDownloadFromSearchFirst => '先に検索からこの曲を再生してダウンロードしてください';

  @override
  String get libraryAddedTrack => '曲をライブラリに追加しました';

  @override
  String get libraryAddedAlbum => 'アルバムをライブラリに追加しました';

  @override
  String get libraryAddedArtist => 'アーティストをライブラリに追加しました';

  @override
  String get libraryRemovedTrack => '曲をライブラリから削除しました';

  @override
  String get libraryRemovedAlbum => 'アルバムをライブラリから削除しました';

  @override
  String get libraryRemovedArtist => 'アーティストをライブラリから削除しました';

  @override
  String get libraryImportBeforeAddTitle => '先にインポートしますか？';

  @override
  String get libraryImportBeforeAddBody =>
      'このファイルはシステムが消去できる一時的な場所から再生されています。項目が残るようにローカルライブラリへインポートしますか？';

  @override
  String get libraryImportBeforeAddArchiveBody =>
      'この曲は一時キャッシュに展開されたアーカイブのものです。関連ファイルを含むアーカイブ全体をローカルライブラリへインポートします。';

  @override
  String get libraryAddNeedsCatalogueId => 'この曲を追加できません: カタログ ID がこの端末では不明です。';

  @override
  String songTilePlayFailed(String message) {
    return '再生できません: $message';
  }

  @override
  String downloadFailed(String label) {
    return 'ダウンロードできません — $label';
  }

  @override
  String downloadInProgress(String label) {
    return 'ダウンロード中 — $label';
  }

  @override
  String get downloadsTitle => 'ダウンロード';

  @override
  String get downloadsEmpty => '待機中のダウンロードはありません';

  @override
  String get downloadsPause => '一時停止';

  @override
  String get downloadsResume => '再開';

  @override
  String get downloadsCancel => 'ダウンロードを中止';

  @override
  String get downloadsClear => 'すべて削除';

  @override
  String get downloadsPausedBanner => 'ダウンロード一時停止中 — 現在のファイルは完了します';

  @override
  String downloadInProgressPct(String label, int percent) {
    return 'ダウンロード中 — $label $percent %';
  }

  @override
  String get miniPlayerQueue => 'プレイリスト';

  @override
  String get miniPlayerHideQueue => 'プレイリストを閉じる';

  @override
  String get transportShuffle => 'シャッフル';

  @override
  String get transportShuffleOn => 'シャッフル オン';

  @override
  String get transportLoopOff => 'リピート オフ';

  @override
  String get transportLoopQueue => 'リピート: キュー';

  @override
  String get transportLoopTrack => 'リピート: 現在の曲';

  @override
  String get vizStereo => 'ステレオ';

  @override
  String get vizSpectrum => 'スペクトラム';

  @override
  String get vizVoices => 'ボイス';

  @override
  String get vizNotes => 'ノート';

  @override
  String get vizPiano => 'ピアノ';

  @override
  String get vizPatterns => 'パターン';

  @override
  String get patternScrollMode => 'スクロールモード';

  @override
  String get patternSmoothScroll => 'スムーズスクロール';

  @override
  String get patternPinnedRow => '再生中の行を固定';

  @override
  String get patternVolumeBars => '音量バー';

  @override
  String get patternColorScheme => 'カラースキーム';

  @override
  String get patternSize => 'サイズ';

  @override
  String get patternColumns => '列';

  @override
  String get patternColumnsAll => '完全';

  @override
  String get patternColumnsNoteInstr => '簡易';

  @override
  String get patternColumnsNote => '最小';

  @override
  String get vizClose => 'ビジュアライザを閉じる';

  @override
  String get vizFullscreen => 'フルスクリーン';

  @override
  String get vizExitFullscreen => 'フルスクリーンを終了';

  @override
  String get vizPrevPreset => '前のプリセット';

  @override
  String get vizNextPreset => '次のプリセット';

  @override
  String get vizProjectmUnavailable => 'projectM は利用できません';

  @override
  String get voicesTitle => 'ボイス';

  @override
  String get voicesSpeed => '速度';

  @override
  String get voicesSpeedNormal => '通常の速度';

  @override
  String get voicesSpeedNative => 'エンジンのテンポ — 音程は変わりません';

  @override
  String get voicesSpeedResampled => 'リサンプリング — 音程も変わります';

  @override
  String get voicesNone => 'この曲にはボイスがありません。';

  @override
  String get voicesLongPressSolo => '長押し = ソロ';

  @override
  String get voicesMuteAll => 'すべてミュート';

  @override
  String get voicesUnmuteAll => 'すべて解除';

  @override
  String get voicesStereoOutput => 'ステレオ出力';

  @override
  String get voicesLeft => '左';

  @override
  String get voicesRight => '右';

  @override
  String get enginesFormatsTitle => '再生可能なフォーマット';

  @override
  String enginesFormatsSummary(int formats, int engines) {
    return '$engines 個の再生エンジンで $formats フォーマットに対応。';
  }

  @override
  String enginesLicenseFormats(String license, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count フォーマット',
    );
    return '$license · $_temp0';
  }

  @override
  String stilCoverOf(String title, String artist) {
    return '$artist「$title」のカバー';
  }

  @override
  String stilCover(String work) {
    return '「$work」のカバー';
  }

  @override
  String get playerQueue => '再生キュー';

  @override
  String get queueEdit => '編集';

  @override
  String get queueEditDone => '完了';

  @override
  String get queueClear => 'キューを空にする';

  @override
  String get queueAutoplayOn => '自動再生オン：キューの後に似た曲が続きます';

  @override
  String get queueAutoplayOff => '自動再生オフ';

  @override
  String get queueAutoplayRow => '自動再生で追加';

  @override
  String get queueRadioRow => 'ラジオで追加';

  @override
  String get queueClearConfirmTitle => 'キューを空にしますか？';

  @override
  String get queueClearConfirmBody => 'キューが空になり、再生が停止します。';

  @override
  String get queueClearConfirm => '空にする';

  @override
  String get queueRemoveSelected => '選択項目を削除';

  @override
  String get queueRemoveTrack => 'キューから削除';

  @override
  String get queueReorder => '並べ替え';

  @override
  String get playerArtwork => 'アートワーク';

  @override
  String get playerVisualizer => 'ビジュアライザ';

  @override
  String get playerVoices => 'ボイス';

  @override
  String get playerTrackInfo => '曲の情報';

  @override
  String get playerShowQueue => 'プレイリスト';

  @override
  String get playerHideQueue => 'プレイリストを閉じる';

  @override
  String get playerNoTrackInfo => '情報がありません。';

  @override
  String get playerViewSubsongs => 'サブソングを表示';

  @override
  String get playerViewAlbum => 'アルバムを表示';

  @override
  String get playerViewArtist => 'アーティストを表示';

  @override
  String get playerAddToPlaylist => 'プレイリストに追加';

  @override
  String get playerEngineSettings => 'エンジン設定';

  @override
  String get queueAddToPlaylist => 'キューをプレイリストに追加';

  @override
  String get playerMoreOptions => 'その他のオプション';

  @override
  String get playerClose => '閉じる';

  @override
  String get playerCancel => 'キャンセル';

  @override
  String get playerDelete => '削除';

  @override
  String get playerAddFavorite => 'お気に入りに追加';

  @override
  String get playerRemoveFavorite => 'お気に入りから削除';

  @override
  String get playerAddToLibrary => 'ライブラリに追加';

  @override
  String get playerRemoveFromLibrary => 'ライブラリから削除';

  @override
  String get playerAddedToLibrary => '曲をライブラリに追加しました';

  @override
  String get playerRemovedFromLibrary => '曲をライブラリから削除しました';

  @override
  String get playerDeleteDownload => 'ダウンロードを削除';

  @override
  String get playerRedownload => 'ファイルを再ダウンロード';

  @override
  String get playerRedownloadUnavailable => 'このファイルは再ダウンロードできません';

  @override
  String get playerDeleteDownloadTitle => 'ダウンロードを削除しますか？';

  @override
  String playerDeleteDownloadBody(String path) {
    return 'ファイルとローカルの記録（履歴、曲）が削除されます。\n\n$path';
  }

  @override
  String get homeYourTrends => 'あなたのトレンド';

  @override
  String get homeYourAllTimeTop => 'あなたの歴代トップ';

  @override
  String get homeTrending => 'トレンド';

  @override
  String get homeFeaturedPlaylists => '注目のプレイリスト';

  @override
  String get homeAllTimeTop => '歴代トップ';

  @override
  String get homePeriod7d => '7 日';

  @override
  String get homePeriod30d => '30 日';

  @override
  String get homePeriod90d => '90 日';

  @override
  String homePlaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 回再生',
    );
    return '$_temp0';
  }

  @override
  String homeTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 曲',
    );
    return '$_temp0';
  }

  @override
  String get homePlaylistUnreadable => '空、または読み込めないプレイリスト';

  @override
  String get homeExtractingArchive => 'アーカイブを展開中…';

  @override
  String get homeArchiveEmpty => 'アーカイブに再生可能なファイルがありません';

  @override
  String get homeNothingPlayable => '選択に再生できるものがありません';

  @override
  String get homeAlbumLoadFailed => 'このアルバムを読み込めません';

  @override
  String get homeSongLoadFailed => 'この曲を読み込めません';

  @override
  String get navStats => '統計';

  @override
  String get navSettings => '設定';

  @override
  String get playlistMoveUp => '親フォルダへ移動';

  @override
  String playlistFolderPlaylistCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'プレイリスト$n件',
    );
    return '$_temp0';
  }

  @override
  String playlistFolderSubfolderCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'サブフォルダ$n件',
    );
    return '$_temp0';
  }

  @override
  String get playlistDeleteFolderContentsHeader => 'このフォルダとその中身がすべて完全に削除されます:';

  @override
  String get playlistDeleteFolderEmptyBody => 'このフォルダが削除されます。';

  @override
  String get playlistFolderRoot => 'ルート';

  @override
  String get playlistMoveToFolder => 'フォルダへ移動';

  @override
  String playlistDeleteTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get playlistDeleteBody => 'このプレイリストは完全に削除されます。';

  @override
  String get playlistRenameFolderTitle => 'フォルダ名を変更';

  @override
  String get playlistClearFavorites => 'お気に入りをすべて削除';

  @override
  String get playlistClearFavoritesTitle => 'お気に入りをすべて削除しますか？';

  @override
  String get playlistClearFavoritesBody => 'お気に入りの曲がすべて失われます。この操作は取り消せません。';

  @override
  String get playlistRemoveFromLibrary => 'ライブラリから削除';

  @override
  String get playlistServerReadOnly => 'サーバーのプレイリスト · 読み取り専用';

  @override
  String get navAbout => 'このアプリについて';

  @override
  String get navMore => 'その他';

  @override
  String get shellAlbumQueuedAtEnd => 'アルバムをキューの最後に追加しました';

  @override
  String get shellAlbumQueuedNext => 'アルバムを次に再生します';

  @override
  String get shellAddingToQueue => 'キューに追加中…';

  @override
  String get shellAddingNext => '次に再生に追加中…';

  @override
  String shellDownloadFailed(String error) {
    return 'ダウンロードに失敗しました: $error';
  }

  @override
  String shellTracksQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲をキューに追加しました',
    );
    return '$_temp0';
  }

  @override
  String shellTrackQueuedAtEnd(String title) {
    return '「$title」をキューの最後に追加しました';
  }

  @override
  String shellTrackQueuedNext(String title) {
    return '「$title」を次に再生します';
  }

  @override
  String shellDownloadFailedSkipping(String title) {
    return 'ダウンロードできません: $title — 次の曲へスキップします';
  }

  @override
  String get shellNetworkUnavailable => '再生を停止しました: ネットワークに接続できないようです。';

  @override
  String get statsTitle => '統計';

  @override
  String statsPeriodDays(int n) {
    return '$n 日間';
  }

  @override
  String get statsPeriodThisYear => '今年';

  @override
  String get statsPeriodAll => '全期間';

  @override
  String get statsByMonthOrYear => '月／年で見る…';

  @override
  String get statsByYear => '年別';

  @override
  String get statsByMonth => '月別';

  @override
  String get statsPlaysLabel => '再生';

  @override
  String get statsTracksLabel => '曲';

  @override
  String get statsArtistsLabel => 'アーティスト';

  @override
  String get statsAlbumsLabel => 'アルバム';

  @override
  String get statsListenTime => '再生時間';

  @override
  String get statsByCollection => 'コレクション別';

  @override
  String get statsByFormat => 'フォーマット別';

  @override
  String get statsByEngine => 'エンジン別';

  @override
  String get statsPlaylistsLabel => 'プレイリスト';

  @override
  String get statsLocalFilesSection => 'ダウンロード済みファイル';

  @override
  String get statsFilesLabel => 'ファイル';

  @override
  String get statsSpaceLabel => 'ディスク使用量';

  @override
  String get statsNoPlaysInPeriod => 'この期間の再生はありません';

  @override
  String get statsNoPlays => '再生履歴なし';

  @override
  String get statsTopTracks => 'トップ曲';

  @override
  String get statsTopAlbums => 'トップアルバム';

  @override
  String get statsTopArtists => 'トップアーティスト';

  @override
  String statsTopTracksIn(String period) {
    return 'トップ曲 — $period';
  }

  @override
  String statsTopAlbumsIn(String period) {
    return 'トップアルバム — $period';
  }

  @override
  String statsTopArtistsIn(String period) {
    return 'トップアーティスト — $period';
  }

  @override
  String get statsSeeAll => 'すべて表示';

  @override
  String statsPlays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 回再生',
    );
    return '$_temp0';
  }

  @override
  String statsTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 曲',
    );
    return '$_temp0';
  }

  @override
  String statsChartMax(int n) {
    return '最大 $n';
  }

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonCreate => '作成';

  @override
  String get commonOk => 'OK';

  @override
  String get commonDelete => '削除';

  @override
  String get commonRename => '名前を変更';

  @override
  String get commonSort => '並べ替え';

  @override
  String get commonPlayAll => 'すべて再生';

  @override
  String get sortName => '名前';

  @override
  String get sortTitle => 'タイトル';

  @override
  String get sortArtist => 'アーティスト';

  @override
  String get sortAlbum => 'アルバム';

  @override
  String get sortDateAdded => '追加日';

  @override
  String get sortDateModified => '変更日';

  @override
  String get commonClear => 'クリア';

  @override
  String get sortRecentlyModified => '最近更新した順';

  @override
  String get sortCreationDate => '作成日';

  @override
  String get playlistNameHint => '名前';

  @override
  String get playlistNew => '新規プレイリスト';

  @override
  String get playlistNewFolder => '新規フォルダ';

  @override
  String get playlistNewTooltip => '新規プレイリスト／フォルダ';

  @override
  String get playlistAddTo => 'プレイリストに追加';

  @override
  String playlistAddToN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 件のプレイリストに追加',
    );
    return '$_temp0';
  }

  @override
  String get playlistSelectOne => 'プレイリストを選択してください';

  @override
  String get playlistFilterHint => 'プレイリストを絞り込み…';

  @override
  String get playlistSearchHint => 'プレイリストを検索…';

  @override
  String get playlistNoMatch => '一致するプレイリストがありません';

  @override
  String get playlistNoneCreateHint => 'プレイリストがありません — ＋ で作成できます';

  @override
  String playlistTrackCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 曲',
    );
    return '$_temp0';
  }

  @override
  String get playlistDuplicatesTitle => 'すでに追加済み';

  @override
  String playlistDuplicatesBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 件は選択したプレイリストにすでに含まれています。',
    );
    return '$_temp0';
  }

  @override
  String get playlistSkipDuplicates => '重複をスキップ';

  @override
  String get playlistAddAgain => 'もう一度追加';

  @override
  String playlistTracksAdded(int n, int m) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 曲',
    );
    String _temp1 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m 件のプレイリスト',
    );
    return '$_temp0を$_temp1に追加しました';
  }

  @override
  String playlistAddFailed(String error) {
    return '追加できません: $error';
  }

  @override
  String get playlistRenameTitle => 'プレイリストの名前を変更';

  @override
  String playlistDeleteFolderTitle(String name) {
    return 'フォルダ「$name」を削除しますか？';
  }

  @override
  String get playlistDeleteFolderBody => '中身は 1 つ上の階層に移動します。';

  @override
  String get playlistEmpty => '空のプレイリスト';

  @override
  String get trackOptionsAddToLibrary => 'ライブラリに追加';

  @override
  String get trackOptionsRemoveFromLibrary => 'ライブラリから削除';

  @override
  String get trackOptionsAddedToLibrary => '曲をライブラリに追加しました';

  @override
  String get trackOptionsRemovedFromLibrary => '曲をライブラリから削除しました';

  @override
  String get trackOptionsViewAlbum => 'アルバムを表示';

  @override
  String get trackOptionsViewArtist => 'アーティストを表示';

  @override
  String get trackOptionsPlayNow => '今すぐ再生';

  @override
  String get trackOptionsPlayNext => '次に再生';

  @override
  String get trackOptionsAddToQueueEnd => 'キューの最後に追加';

  @override
  String get trackOptionsPlayLast => '最後に再生';

  @override
  String get trackOptionsDeleteDownload => 'ダウンロードを削除';

  @override
  String get trackOptionsDeleteDownloadTitle => 'このダウンロードを削除しますか？';

  @override
  String trackOptionsDeleteDownloadBody(String path) {
    return 'ファイルとローカルの記録（履歴、曲）が削除されます。\n\n$path';
  }

  @override
  String get trackOptionsDownloadDeleted => 'ダウンロードを削除しました';

  @override
  String get trackOptionsAddToFavorites => 'お気に入りに追加';

  @override
  String get trackOptionsRemoveFromFavorites => 'お気に入りから削除';

  @override
  String get trackOptionsAlbumAddedToFavorites => 'アルバムをお気に入りに追加しました';

  @override
  String get trackOptionsAlbumRemovedFromFavorites => 'アルバムをお気に入りから削除しました';

  @override
  String get trackOptionsAlbumNotDownloaded => 'アルバム未ダウンロード — 削除するものがありません';

  @override
  String get trackOptionsDeleteAlbumTitle => 'ダウンロードしたアルバムを削除しますか？';

  @override
  String trackOptionsDeleteAlbumBody(String dir) {
    return 'フォルダとローカルの記録（曲、履歴）がすべて削除されます。\n\n$dir';
  }

  @override
  String get trackOptionsAlbumDeleted => 'アルバムをローカルから削除しました';

  @override
  String get trackOptionsRedownloadAlbum => 'アルバムを再ダウンロード';

  @override
  String get trackOptionsRedownloadAlbumSubtitle => 'ファイルとローカルの記録を上書きします';

  @override
  String get trackOptionsDeleteAlbumFiles => 'アルバムのファイルを削除';

  @override
  String get trackOptionsDeleteAlbumFilesSubtitle =>
      'ダウンロードしたフォルダ + ローカルの記録（履歴）';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsGeneral => '一般';

  @override
  String get settingsGeneralSubtitle => 'テーマ';

  @override
  String get settingsVisualisation => 'ビジュアライザ';

  @override
  String get settingsVisualisationSubtitle => 'オシロスコープ、アートワーク背景';

  @override
  String get settingsPlayback => '再生';

  @override
  String get settingsPlaybackSubtitle => 'ループ、フェードアウト、無音';

  @override
  String get settingsEngines => 'エンジン';

  @override
  String get settingsEnginesSubtitle => 'libopenmpt, NSF, GBS, MIDI';

  @override
  String get settingsData => 'データ';

  @override
  String get settingsDataSubtitle => 'ID、履歴、リセット';

  @override
  String get settingsBackupExport => 'バックアップを書き出す';

  @override
  String get settingsBackupExportSubtitle => 'ライブラリ・プレイリスト・設定をファイルに保存';

  @override
  String get settingsBackupImport => 'バックアップを読み込む';

  @override
  String get settingsBackupImportSubtitle => 'バックアップファイルからデータを復元';

  @override
  String get settingsBackupExportFailed => 'バックアップの書き出しに失敗しました';

  @override
  String get settingsBackupImportConfirmTitle => 'バックアップを読み込みますか？';

  @override
  String get settingsBackupImportConfirmBody =>
      'この端末のライブラリ・プレイリスト・設定を置き換えます。ダウンロード済みファイルは保持されます。';

  @override
  String get settingsBackupImportConfirm => '読み込む';

  @override
  String get settingsBackupImportedTitle => 'バックアップを読み込みました';

  @override
  String get settingsBackupImportedBody => 'データを復元しました。すべて反映するにはアプリを再起動してください。';

  @override
  String get settingsBackupTooNew => 'このバックアップは新しいバージョンのアプリで作成されています';

  @override
  String get settingsBackupInvalid => '有効な Rewamp バックアップではありません';

  @override
  String get settingsBackupImportFailed => 'バックアップの読み込みに失敗しました';

  @override
  String get settingsAbout => 'このアプリについて';

  @override
  String get settingsAboutSubtitle => 'クレジットとライセンス';

  @override
  String get settingsCreditsSubtitle => 'ライブラリ・データ・コンポーネント';

  @override
  String get settingsSupport => 'お問い合わせとサポート';

  @override
  String get settingsSupportSubtitle => 'お問い合わせ、ウェブサイト';

  @override
  String get settingsSupportEmail => 'メールを送る';

  @override
  String get settingsSupportEmailSubtitle => '質問・不具合・提案';

  @override
  String get settingsSupportEmailSubject => 'Rewamp — サポート';

  @override
  String get settingsSupportEmailIntro =>
      '上に質問・不具合・ご提案をご記入ください。以下の情報はサポートに役立ちます。';

  @override
  String get settingsSupportWebsite => 'ウェブサイト';

  @override
  String get settingsDonation => 'Rewamp を応援';

  @override
  String get settingsDonationSubtitle => 'よろしければ、チップを';

  @override
  String get settingsDonationBlurb =>
      'Rewamp は無料・広告なし——デモシーンとレトロ文化の保存に捧げる情熱のプロジェクトです。寄付はアプリの開発資金とデータベースのホスティング費用に充てられます。義務ではありません。アプリを気に入っていただけたら、ささやかなご支援はいつでも歓迎です。';

  @override
  String get settingsDonationFloppy => 'フロッピーディスク';

  @override
  String get settingsDonationCartridge => 'カートリッジ';

  @override
  String get settingsDonationBox => '箱入りゲーム';

  @override
  String get settingsDonationCustom => '金額を選ぶ';

  @override
  String get settingsCancel => 'キャンセル';

  @override
  String get settingsOk => 'OK';

  @override
  String get settingsDelete => '削除';

  @override
  String get settingsReset => 'リセット';

  @override
  String get settingsRenew => '再発行';

  @override
  String get settingsOff => 'オフ';

  @override
  String get settingsOn => 'オン';

  @override
  String get settingsAuto => '自動';

  @override
  String get settingsInfinite => '無限';

  @override
  String get settingsDefault => 'デフォルト';

  @override
  String get settingsCoreNoScope => 'オシロスコープなし';

  @override
  String get settingsNone => 'なし';

  @override
  String get settingsLevelLow => '低';

  @override
  String get settingsLevelHigh => '高';

  @override
  String get settingsStereo => 'ステレオ';

  @override
  String get settingsSurround => 'サラウンド';

  @override
  String settingsValuePercent(int value) {
    return '$value%';
  }

  @override
  String settingsValueSeconds(int value) {
    return '$value 秒';
  }

  @override
  String settingsValueSecondsFrac(String value) {
    return '$value 秒';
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
  String get settingsTheme => 'テーマ';

  @override
  String get settingsThemeLight => 'ライト';

  @override
  String get settingsThemeDark => 'ダーク';

  @override
  String get settingsArtworkTintTitle => 'アートワークでプレイヤーを色付け';

  @override
  String get settingsArtworkTintSubtitle => 'カバーアートの主要な色をプレイヤーに反映します';

  @override
  String get settingsGlassEffectTitle => 'リキッドグラス効果';

  @override
  String get settingsGlassEffectSubtitle => '下部バーのレンズとぼかし — 動作が遅い端末ではオフに';

  @override
  String get settingsSkipIntroTitle => '起動時のイントロをスキップ';

  @override
  String get settingsSkipIntroSubtitle => 'アニメーションなしで直接アプリを開きます';

  @override
  String get settingsResetSection => 'このセクションをリセット';

  @override
  String get settingsResetEngine => 'このエンジンをリセット';

  @override
  String get settingsResetChoices => 'これらの選択をリセット';

  @override
  String get settingsResetToDefault => 'デフォルト値';

  @override
  String get settingsStartInVizTitle => 'ビジュアライザモードで開始';

  @override
  String get settingsStartInVizSubtitle => 'プレイヤーがアートワークではなくオシロスコープで開きます';

  @override
  String get settingsVoiceGridTitle => 'ボイス オシロスコープのグリッド';

  @override
  String get settingsVoiceGridSubtitle => '各ボイスを区切る枠線を表示します';

  @override
  String get settingsKeepAwakeTitle => '画面をオンのままにする';

  @override
  String get settingsKeepAwakeSubtitle => 'ビジュアライザーの表示中は画面が暗くならず、ロックもされません';

  @override
  String get settingsVoiceNamesTitle => 'ボイス名';

  @override
  String get settingsVoiceNamesSubtitle => '各ボイスの名前を枠内に表示します';

  @override
  String get settingsLineThickness => '線の太さ';

  @override
  String get settingsScopeVoiceColor => 'ボイス オシロスコープ';

  @override
  String get settingsStereoColors => 'ステレオ: カラー';

  @override
  String get settingsStereoMono => 'モノ';

  @override
  String get settingsStereoBi => 'バイ';

  @override
  String get settingsStereoMonoColor => 'ステレオ（モノ）';

  @override
  String get settingsStereoLeftColor => 'ステレオ 左';

  @override
  String get settingsStereoRightColor => 'ステレオ 右';

  @override
  String get settingsNotePalette => 'カラーパレット';

  @override
  String get settingsNoteBoxStyle => 'ブロックのスタイル';

  @override
  String get settingsNoteStyleFlat => 'Flat';

  @override
  String get settingsNoteStyleBox => 'Box';

  @override
  String get settingsVizAll => 'すべてのビジュアライザー';

  @override
  String get settingsVizScopes => 'オシロスコープ（ステレオ・声部別）';

  @override
  String get settingsVizFrameRate => 'フレームレート';

  @override
  String get settingsVizFrameRateScreen => '画面';

  @override
  String settingsValueFps(int value) {
    return '$value fps';
  }

  @override
  String get settingsCrtSpeed => '強さ / 速さ';

  @override
  String get settingsArtworkOpacity => '背景アートワークの不透明度';

  @override
  String get settingsProjectMTitle => 'projectM の設定';

  @override
  String get settingsProjectMSubtitle => 'プリセット、トランジション、画質、Mesh…';

  @override
  String get settingsNotifyTrackTitle => '曲変更時の通知';

  @override
  String get settingsNotifyTrackSubtitle => '新しい曲のタイトルを通知します';

  @override
  String get settingsSilenceDetection => '無音検出';

  @override
  String get settingsCrossfade => 'クロスフェード';

  @override
  String get localActionPlay => 'ファイルまたはフォルダを再生';

  @override
  String get localActionImport => 'ファイルまたはフォルダを読み込む';

  @override
  String localOpsImporting(String name) {
    return '$name をインポート中…';
  }

  @override
  String get localOpsImportingSelection => '選択したファイルをインポート中…';

  @override
  String localOpsDeleting(String name) {
    return '$name を削除中…';
  }

  @override
  String get localOpsPhaseCopying => 'コピー';

  @override
  String get localOpsPhaseExtracting => '展開';

  @override
  String get localOpsPhaseRegistering => 'ライブラリに追加';

  @override
  String get localOpsPhaseDeleting => 'ファイルを削除';

  @override
  String localOpsScanning(String name) {
    return '$nameをスキャン中…';
  }

  @override
  String get localOpsPhaseScanning => 'ファイル一覧を作成中';

  @override
  String get linkedRootsSection => 'リンクしたフォルダ';

  @override
  String get linkedRootAppFolder => 'Rewampフォルダ（「ファイル」App）';

  @override
  String get linkedRootAppFolderHint =>
      'ファイルを「ファイル」App › このiPhone内 › Rewamp に置くか、コンピュータからFinderでコピーしてください。そこから直接再生され、何もコピーされません。';

  @override
  String get linkedRootsLink => 'フォルダをリンク…';

  @override
  String get linkedRootsLinkSubtitle => '元の場所から再生し、コピーはしません';

  @override
  String linkedRootsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイル',
      zero: 'ファイルはまだ一覧にありません',
    );
    return '$_temp0';
  }

  @override
  String get linkedRootUnavailable => '現在アクセスできません';

  @override
  String get linkedRootRescan => '更新';

  @override
  String get linkedRootRename => '名前を変更';

  @override
  String get linkedRootUnlink => 'リンクを解除';

  @override
  String get linkedRootUnlinkConfirmTitle => 'このフォルダのリンクを解除しますか？';

  @override
  String get linkedRootUnlinkConfirmBody =>
      'ディスクからは何も削除されません。お気に入りとプレイリストの項目は残り、再びリンクするまでグレー表示になります。';

  @override
  String get linkedRootEmpty => 'このフォルダに再生できるファイルはありません。';

  @override
  String get linkedRootSearchHint => 'このフォルダ内を検索';

  @override
  String linkedRootSearchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の一致',
      zero: '一致なし',
    );
    return '$_temp0';
  }

  @override
  String get localImportFiles => 'ファイルをインポート';

  @override
  String get storageLocalImports => 'ローカルインポート';

  @override
  String get settingsVgmJapaneseTags => '日本語タグ (GD3)';

  @override
  String get settingsVgmJapaneseTagsHelp =>
      'VGM タグに日本語のタイトル・ゲーム・アーティスト欄がある場合、それを優先します。';

  @override
  String get settingsVgmLoopFade => 'ループ曲の終了フェード';

  @override
  String get settingsVgmLoopFadeHelp =>
      'VGM形式にはフェードアウトがありません。ループする曲はループを2回再生し、この時間でフェードアウトします。オフ＝即停止。ループのない曲はそのまま終わります。';

  @override
  String get localImportFolder => 'フォルダをインポート';

  @override
  String get localLibraryTitle => 'このデバイス上';

  @override
  String get libraryOnAnotherDevice => '別のデバイスにあります';

  @override
  String get libraryHideElsewhere => 'この端末にない項目を隠す';

  @override
  String get localLibraryEmpty =>
      'ローカルインポートはまだありません。ホームの「ファイルをインポート」または「フォルダをインポート」を使ってください。';

  @override
  String queueLimitReached(int count) {
    return 'キューは先頭$count曲までに制限されました';
  }

  @override
  String localDeleteTrackConfirm(String name) {
    return '「$name」を削除しますか？ファイルと関連ファイル（アートワークなど）が削除されます。';
  }

  @override
  String localDeleteFolderConfirm(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'フォルダ「$name」とその$count曲を削除しますか？',
    );
    return '$_temp0';
  }

  @override
  String localImportDone(int count) {
    return '$count 曲をライブラリにインポートしました';
  }

  @override
  String localImportDoneAlbums(int tracks, int albums) {
    return '$tracks曲をインポート — アルバム$albums件';
  }

  @override
  String localImportFailed(String error) {
    return 'インポートに失敗しました: $error';
  }

  @override
  String get settingsCrossfadeHelp =>
      '各トラックの終わりを次のトラックの始まりに重ねます。0 の場合もギャップレス再生のままです。';

  @override
  String get settingsMinSubsongSection => '短すぎるサブソング';

  @override
  String get settingsMinSubsongTitle => '最短の長さ';

  @override
  String get settingsMinSubsongHelp =>
      'これより短いサブソングは一覧にもキューにも入りません。ゲームのファイルには音楽より効果音が多く含まれることがよくあります。0 では何も除外されません。長さが不明な場合は短いとは見なされません。';

  @override
  String get localNewFolder => '新規フォルダ';

  @override
  String get localFolderName => 'フォルダ名';

  @override
  String get localRename => '名前を変更';

  @override
  String get localMoveTo => '移動先…';

  @override
  String get localMove => '移動';

  @override
  String get localMoveNothing => '何も移動しませんでした';

  @override
  String get localNameInvalid => '名前が正しくありません';

  @override
  String get localNameTaken => 'その名前は既に使われています';

  @override
  String get localMoveIntoItself => 'フォルダを自分自身の中へ移動することはできません';

  @override
  String get localManageFailed => '操作に失敗しました';

  @override
  String subsongSkippedShort(int seconds) {
    return 'キューに入りません：$seconds 秒未満（設定 → 再生）';
  }

  @override
  String get settingsAutoplaySection => '自動再生';

  @override
  String get settingsAutoplayTitle => 'キューの後も再生を続ける';

  @override
  String get settingsAutoplaySubtitle =>
      'キューが終わりに近づくと、似た曲が自動で追加されます。キューの∞ボタンはこの設定と同じです。';

  @override
  String get settingsAutoplaySize => '一度に追加する曲数';

  @override
  String get settingsAutoplayMode => '曲の選び方';

  @override
  String get settingsAutoplayModeAuto => '自動';

  @override
  String get settingsAutoplayModeAutoHint =>
      '同じアーティスト、次にそのグループ、次に同じコレクションの順に選びます。';

  @override
  String get settingsAutoplayModeArtist => '同じアーティスト';

  @override
  String get settingsAutoplayModeArtistHint => '直前に再生したアーティストの曲のみ。';

  @override
  String get settingsAutoplayModeGroup => '同じグループ';

  @override
  String get settingsAutoplayModeGroupHint => 'そのアーティストが所属するグループの曲。';

  @override
  String get settingsAutoplayModeCollection => '同じコレクション';

  @override
  String get settingsAutoplayModeCollectionHint =>
      '同じコレクションからランダムに選びます。同じプラットフォームを優先します。';

  @override
  String get settingsAutoplayModeRecent => '最近聴いた曲';

  @override
  String get settingsAutoplayModeRecentHint => 'キューだけでなく、最近聴いた曲からも選びます。';

  @override
  String get settingsQueuePrefetchSection => 'キューのダウンロード';

  @override
  String get settingsQueuePrefetchTitle => 'キュー全体をダウンロード';

  @override
  String get settingsQueuePrefetchSubtitle =>
      '一度に1ファイル。前のファイルが届き次第、次の未取得曲を開始します。オフ：次の曲のみ取得。';

  @override
  String get settingsCdRipDeclickSection => 'CD リップ';

  @override
  String get settingsCdRipDeclickTitle => '曲頭のクリックノイズを除去';

  @override
  String get settingsCdRipDeclickSubtitle =>
      '不良な CD リップ（mp3、ape、ogg、flac…）は先頭に壊れたサンプルが数個入っていることがよくあります。実際の音楽が 200 ms 再生されるまで修復し、その後フィルターは何もしません。';

  @override
  String get settingsSilenceSkipTitle => '無音になったら次の曲へスキップ';

  @override
  String get settingsSilenceSkipSubtitle => '出力が無音のままなら自動的に次へ進みます';

  @override
  String get settingsSilenceDelay => '無音の待ち時間';

  @override
  String get settingsDefaultDuration => 'デフォルトの長さ';

  @override
  String get settingsDefaultDurationHelp =>
      '曲の長さが不明な場合（タグもサーバーのメタデータもない場合）に適用され、無限に再生・ループするのを防ぎます。独自の songlength データベースを持つ Amiga（UADE）の曲には適用されません。';

  @override
  String get settingsForcedLoopHeader => '強制ループ / フェードアウト';

  @override
  String get settingsForcedLoopHelp =>
      '特定の区間をループするフォーマット（VGM、トラッカーモジュールなど）もあれば、そうでないものもあります。「無限」は曲本来の終わりを無視します。';

  @override
  String get settingsForceLoopCount => 'ループ回数を強制する';

  @override
  String get settingsLoopCount => 'ループ回数';

  @override
  String get settingsForceFadeout => 'フェードアウトを強制する';

  @override
  String get settingsFadeoutDuration => 'フェードの長さ';

  @override
  String get settingsResetEnginesTitle => 'エンジン設定をリセットしますか？';

  @override
  String get settingsResetEnginesBody => 'すべてのエンジン設定がデフォルト値に戻ります。';

  @override
  String get settingsResetDefaultsTitle => 'デフォルト値にリセット';

  @override
  String get settingsResetDefaultsSubtitle => 'すべてのエンジン';

  @override
  String get settingsDefaultDecoders => 'デフォルトのデコーダー';

  @override
  String get settingsDefaultDecodersSubtitle => '複数のエンジンで再生できるフォーマット';

  @override
  String get settingsDecodersHelp =>
      '一部のフォーマットは複数のエンジンで再生できます。デフォルトで使うエンジンを選んでください。他のフォーマットは自動で振り分けられます。';

  @override
  String get settingsDecoderAmigaTrackers => 'Amiga モジュール（mod, med, okt…）';

  @override
  String get settingsEngineOpenmptSubtitle => 'トラッカー — MOD, XM, S3M, IT…';

  @override
  String get settingsEngineXmpSubtitle =>
      'libopenmpt が読めないモジュール — .musx、.liq、.fnk…';

  @override
  String get settingsEngineGmeSubtitle => 'SPC, VGM(gme), KSS, AY… — EQ、ステレオ';

  @override
  String get settingsEngineNsfSubtitle => 'NES / NSF — 品質、フィルタ、チップ別オプション';

  @override
  String get settingsEngineGbsSubtitle => 'Game Boy / GBS — ハイパスフィルタ';

  @override
  String get settingsEngineMidiSubtitle => 'MIDI — 使用中の SoundFont';

  @override
  String get settingsEngineGsfSubtitle => 'GBA / GSF — 補間、ローパス、エコー';

  @override
  String get settingsEngineUadeSubtitle => 'Amiga — パンニング、ヘッドフォン、ゲイン、LED';

  @override
  String get settingsEngineSidSubtitle => 'C64 / SID — クロック、モデル、ReSIDfp フィルタ';

  @override
  String get settingsEngineAdplugSubtitle => 'AdLib OPL — ステレオ/サラウンドの倍音モード';

  @override
  String get settingsEngineHeSubtitle => 'PSF / PS1-PS2 — SPU、リバーブ';

  @override
  String get settingsEngineVgmSubtitle =>
      'VGM / S98 / DRO — YM2612、OPL3、QSound コア…';

  @override
  String get settingsMasterVolume => 'マスター音量';

  @override
  String get settingsAmplification => '増幅';

  @override
  String get settingsAmigaFilter => 'Amiga フィルタ';

  @override
  String get settingsInterpolation => '補間';

  @override
  String get settingsPolyphony => 'ポリフォニー';

  @override
  String get settingsReverb => 'リバーブ';

  @override
  String get settingsChorus => 'コーラス';

  @override
  String get playbackMt32NoRoms =>
      'この MIDI は Roland MT-32 用です。ROM がないため SoundFont で再生し、音色は General MIDI に置き換えています — 設定 › エンジン › Munt で ROM を読み込んでください。';

  @override
  String get settingsMidiMt32ToGm => 'MT-32 ファイルを変換';

  @override
  String get settingsMidiMt32ToGmSubtitle =>
      'MT-32 用の MIDI は MT-32 独自の並びで音色番号を指定します。最も近い General MIDI の音色に置き換えると、無関係な音色ではなく妥当な音色で鳴ります。';

  @override
  String get settingsInterpNone => 'なし';

  @override
  String get settingsInterpLinear => 'リニア';

  @override
  String get settingsInterpCubic => 'キュービック';

  @override
  String get settingsInterpSinc => 'Sinc（最高品質）';

  @override
  String get settingsStereoSeparation => 'ステレオ分離';

  @override
  String get settingsGmeSilenceSubtitle => 'エンジンが長い無音を検出したら曲を終了します';

  @override
  String get settingsStereoDepth => 'ステレオの深さ';

  @override
  String get settingsEqualizer => 'イコライザ';

  @override
  String get settingsGmeEqSubtitle =>
      'AY, GBS, HES, KSS, NSF, NSFe, SAP, VGM — SPC には影響しません';

  @override
  String get settingsBass => '低音';

  @override
  String get settingsTreble => '高音';

  @override
  String get settingsAppliedLive => '再生中でもすぐに適用されます。';

  @override
  String get settingsAppliedNextTrack => '次に読み込む曲から適用されます。';

  @override
  String get settingsSidEmulation => 'エミュレーション';

  @override
  String get settingsSidResidfp => 'ReSIDfp（高精度）';

  @override
  String get settingsSidLite => 'SIDLite（高速）';

  @override
  String get settingsSidSampling => 'サンプリング';

  @override
  String get settingsSidSamplingInterp => '補間（高速）';

  @override
  String get settingsSidSamplingResample => 'Resample（最高品質）';

  @override
  String get settingsSidClock => 'クロック';

  @override
  String get settingsSidModel => 'SID モデル';

  @override
  String get settingsSidFilter => 'SID フィルタ';

  @override
  String get settingsSidForceSecond => '2 個目の SID を強制';

  @override
  String get settingsSidSecondSubtitle => 'ステレオ 2SID の曲';

  @override
  String get settingsSidSecondAddr => '2 個目の SID のアドレス';

  @override
  String get settingsSidForceThird => '3 個目の SID を強制';

  @override
  String get settingsSidThirdAddr => '3 個目の SID のアドレス';

  @override
  String get settingsSidAutoFilter => '6581 フィルタ範囲を自動';

  @override
  String get settingsSidAutoFilterSubtitle => '曲の作者に応じた推奨値（sidplayfp のテーブル）';

  @override
  String get settingsSid6581Range => '6581 フィルタ範囲';

  @override
  String get settingsSid6581Curve => '6581 フィルタカーブ';

  @override
  String get settingsSid8580Curve => '8580 フィルタカーブ';

  @override
  String get settingsSidNote =>
      'SID フィルタとカーブは即時に適用されます。エミュレーション／サンプリング／クロック／モデル／2・3 個目の SID は次の曲から有効になります。';

  @override
  String get settingsAudioOutput => 'オーディオ出力';

  @override
  String get settingsAdplugNote =>
      'サラウンド: わずかにデチューンした 2 つの OPL チップ。次の曲から適用されます。';

  @override
  String get settingsHeSpuMain => 'メインボイス (SPU)';

  @override
  String get settingsHeSpuReverb => 'リバーブ (SPU)';

  @override
  String get settingsNsfQuality => '品質 (nsfplay)';

  @override
  String get settingsNsfFade => '終了時のフェード';

  @override
  String get settingsNsfFadeHelp =>
      'ファイルが指定しない場合の曲末尾のフェードアウト（.m3u や NSFe は独自に指定可能）。曲の長さに含まれます。オフ = 即停止。';

  @override
  String get settingsGmeFadeHelp =>
      'ファイルに指定がないときの曲の終わりのフェードアウト（NSFe、.m3u、SPC のタグは独自に指定できます）。曲の長さの後に続きます。長さのないファイルは 2:30 再生します。オフ = 即停止。次に読み込む曲から適用されます。';

  @override
  String get settingsNezFadeHelp =>
      '曲の終わりのフェードアウト。HES と SGC のファイルには長さがありません。曲の長さはカタログの値、なければ 再生 → デフォルトの長さ で、フェードを含みます。オフ = 即停止。次に読み込む曲から適用されます。';

  @override
  String get settingsEngineNezSubtitle => 'HES、SGC — 終わりのフェード';

  @override
  String get settingsLowpassFilter => 'ローパスフィルタ';

  @override
  String get settingsHighpassFilter => 'ハイパスフィルタ';

  @override
  String get settingsRegion => 'リージョン';

  @override
  String get settingsNsfRegionNtscForced => 'NTSC 強制';

  @override
  String get settingsNsfRegionPalForced => 'PAL 強制';

  @override
  String get settingsNsfRegionDendyForced => 'Dendy 強制';

  @override
  String get settingsNsfForceIrq => 'IRQ を強制';

  @override
  String get settingsNsfApu1Title => '2A03 — パルス (APU1)';

  @override
  String get settingsNsfApu2Title => '2A03 — 三角波 / ノイズ / DPCM (APU2)';

  @override
  String get settingsNsfUnmuteOnReset => 'リセット時にミュート解除';

  @override
  String get settingsNsfPhaseRefresh => '位相をリフレッシュ';

  @override
  String get settingsNsfPhaseRefreshSubtitle => '周期の書き込み時に位相をリセットします';

  @override
  String get settingsNsfNonlinearMixer => '非線形ミキシング';

  @override
  String get settingsNsfApu1NonlinearSubtitle => '2A03 実機のミックス（オフなら線形）';

  @override
  String get settingsNsfDutySwap => 'デューティ比を入れ替え';

  @override
  String get settingsNsfDutySwapSubtitle => '25% / 50% デューティの順序';

  @override
  String get settingsNsfNegateSweep => '初期化時にネガティブスイープ';

  @override
  String get settingsNsfEnable4011 => 'レジスタ \$4011 を有効化';

  @override
  String get settingsNsfEnable4011Subtitle => 'DAC 直接出力（実機のクリックノイズ）';

  @override
  String get settingsNsfPeriodicNoise => '周期ノイズ';

  @override
  String get settingsNsfPeriodicNoiseSubtitle => 'ノイズジェネレーターのショートモード';

  @override
  String get settingsNsfDpcmAntiClick => 'DPCM アンチクリック';

  @override
  String get settingsNsfRandomizeNoise => '初期化時にノイズをランダム化';

  @override
  String get settingsNsfTriangleMute => '三角波をミュート';

  @override
  String get settingsNsfTriangleMuteSubtitle => '超音波域の周期で三角波を無音にします';

  @override
  String get settingsNsfRandomizeTri => '初期化時に三角波をランダム化';

  @override
  String get settingsNsfDpcmReverse => 'DPCM を反転';

  @override
  String get settingsNsfN163Serial => 'シリアル多重化';

  @override
  String get settingsNsfN163SerialSubtitle => '多ボイス曲で鳴る N163 実機のノイズ';

  @override
  String get settingsNsfN163PhaseReadOnly => '位相を読み取り専用に';

  @override
  String get settingsNsfN163LimitWavelength => '波長を制限';

  @override
  String get settingsNsfFdsCutoff => 'ローパスのカットオフ';

  @override
  String get settingsNsfFds4085Reset => '\$4085 リセット';

  @override
  String get settingsNsfFdsWriteProtect => '書き込み保護';

  @override
  String get settingsNsfVrc7Patch => 'パッチセット';

  @override
  String get settingsNsfVrc7Opll => 'OPLL モード';

  @override
  String get settingsNsfVrc7OpllSubtitle => 'VRC7 の代わりに YM2413 をエミュレートします';

  @override
  String get settingsGbsHpFilter => 'ハイパスフィルタ (gbsplay)';

  @override
  String get settingsEnginePsgplaySubtitle =>
      'Atari ST / SNDH — YM2149 のチャンネルミックス';

  @override
  String get settingsPsgMix => 'PSG チャンネルミックス';

  @override
  String get settingsPsgMixEmpiric => '実測(Atari ST)';

  @override
  String get settingsPsgMixLinear => 'リニア';

  @override
  String get settingsPsgMixStereo => 'ステレオ';

  @override
  String get settingsPsgMixEmpiricHint =>
      '実機の Atari ST と同じように 3 チャンネルをミックス(実測レベル):ざらついた音、モノラル。';

  @override
  String get settingsPsgMixLinearHint => '3 チャンネルの単純な合計:よりクリーンな音、モノラル。';

  @override
  String get settingsPsgMixStereoHint => 'リニアミックスで、各チャンネルを左右の間に配置。';

  @override
  String settingsPsgPanVoice(String voice) {
    return 'チャンネル $voice';
  }

  @override
  String get settingsPsgPanCentre => '中央';

  @override
  String settingsPsgPanLeft(int percent) {
    return '左 $percent %';
  }

  @override
  String settingsPsgPanRight(int percent) {
    return '右 $percent %';
  }

  @override
  String get settingsGbsFilterDmg => 'DMG（クラシック GB）';

  @override
  String get settingsGbsFilterCgb => 'CGB（GB Color）';

  @override
  String get settingsEcho => 'エコー';

  @override
  String get settingsUadePostfx => 'ポストプロセッシング';

  @override
  String get settingsUadePostfxSubtitle => 'エフェクトチェーンを有効にします（以下のすべてに必要）';

  @override
  String get settingsUadePan => 'パンニング（ステレオ分離）';

  @override
  String get settingsUadePanValue => 'パンニング量';

  @override
  String get settingsUadeHeadphones => 'ヘッドフォン';

  @override
  String get settingsUadeLed => 'LED（Paula フィルタ）';

  @override
  String get settingsUadeLedAuto => '自動（曲ごと）';

  @override
  String get settingsUadeLedOn => '強制 ON';

  @override
  String get settingsUadeLedOff => '強制 OFF';

  @override
  String get settingsUadeFilterType => 'フィルタの種類';

  @override
  String get settingsUadeGain => 'ゲイン';

  @override
  String get settingsUadeGainValue => 'ゲイン量';

  @override
  String get settingsSoundfontLoading => 'カタログを読み込み中…';

  @override
  String settingsSoundfontCatalogueError(String error) {
    return 'カタログを取得できません（$error）';
  }

  @override
  String settingsSoundfontDownloadFailed(String error) {
    return 'ダウンロードに失敗しました: $error';
  }

  @override
  String get settingsSoundfontImport => 'SoundFont を読み込む…';

  @override
  String get settingsSoundfontImportSubtitle => 'この端末の .sf2 ファイルを選ぶ';

  @override
  String get settingsSoundfontImported => '読み込み済み';

  @override
  String get settingsSoundfontInvalid => 'このファイルは SoundFont (.sf2) ではありません';

  @override
  String settingsSoundfontImportFailed(String error) {
    return '読み込みに失敗しました — $error';
  }

  @override
  String get settingsSoundfontDelete => 'ファイルを削除';

  @override
  String get settingsCreditsHeader => 'クレジット & ライセンス';

  @override
  String get settingsRightsNotice =>
      'Rewamp は再生ソフトです。ファイルを保管することも、音楽を配布することもありません。楽曲はオンラインの保存アーカイブに由来し、権利は各権利者に帰属します。再生・ダウンロード・保存が適用される権利および居住国の法令に適合しているかを確認する責任は利用者にあります。';

  @override
  String settingsFormatsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count フォーマットに対応',
    );
    return '$_temp0';
  }

  @override
  String settingsFormatsEngines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個の再生エンジンに分散 — 詳細を見る',
    );
    return '$_temp0';
  }

  @override
  String get settingsUadeDataTitle => 'Amiga の songlength & メタデータ';

  @override
  String get settingsUadeDataSubtitle =>
      'audacious-uade songdb by Matti Tiainen (mvtiaine), CC BY-NC-SA 4.0.';

  @override
  String get settingsGb64Title => 'C64 / SID のデータ & カバーアート';

  @override
  String get settingsGb64Subtitle =>
      'GameBase64 (gb64.com) — C64 ゲームのメタデータとビジュアル。';

  @override
  String get settingsFt2FontTitle => 'FastTracker 2 フォント';

  @override
  String get settingsFt2FontSubtitle =>
      'パターンビジュアライザーの FastTracker II スタイルは、8bitbubsy の ft2-clone (16-bits.org) の FT2 ビットマップフォントを使用しています。';

  @override
  String settingsLinkCopied(String url) {
    return '$url をコピーしました';
  }

  @override
  String get settingsOpenLink => 'リンクを開く';

  @override
  String get settingsEnginesHeader => '再生エンジン';

  @override
  String get settingsComponentsHeader => 'その他のコンポーネント';

  @override
  String get settingsResetAll => 'すべての設定をリセット';

  @override
  String get settingsResetAllSubtitle => '一般、ビジュアライザ、再生、エンジン — ライブラリは対象外';

  @override
  String get settingsResetAllTitle => 'すべての設定をリセットしますか？';

  @override
  String get settingsResetAllBody =>
      '一般、ビジュアライザ、再生、すべてのエンジンがデフォルト値に戻ります。ライブラリと履歴はそのままです。';

  @override
  String get settingsRenewUserId => '匿名 ID を再発行';

  @override
  String get settingsRenewUserIdTitle => '匿名 ID を再発行しますか？';

  @override
  String get settingsRenewUserIdBody =>
      'サーバー統計用に新しい匿名 ID が作成されます。\n\n古い ID は使用されなくなります。ローカルの履歴とお気に入りには影響しません。';

  @override
  String get settingsRenewUserIdFailed => '失敗 — サーバーに接続できません';

  @override
  String settingsNewUserId(String id) {
    return '新しい ID: $id';
  }

  @override
  String settingsUserIdValue(String id) {
    return 'ID: $id';
  }

  @override
  String get settingsNoUserId => 'ID が登録されていません';

  @override
  String get settingsCleanDb => 'ローカルデータベースを整理';

  @override
  String get settingsCleanDbSubtitle =>
      'ファイルが存在しないエントリーを削除します（削除済みのダウンロード、古いエラー）';

  @override
  String settingsOrphansRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の孤立エントリーを削除しました',
    );
    return '$_temp0';
  }

  @override
  String get settingsDbClean => 'ローカルデータベースは正常です — 整理は不要です';

  @override
  String get settingsClearCache => 'キャッシュを消去（アートワーク & メタデータ）';

  @override
  String get settingsClearCacheSubtitle =>
      'キャッシュしたカバーアートと取得済みメタデータ（STIL、songlength）を削除します — 次回の再生時に再ダウンロードされます';

  @override
  String settingsCacheCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'キャッシュを消去しました（カバーアート $count 件）',
    );
    return '$_temp0';
  }

  @override
  String get storageTitle => 'ストレージ';

  @override
  String get storageSubtitle => 'アプリがディスクに保持する内容と削除';

  @override
  String get storageDownloads => 'ダウンロード';

  @override
  String get storageArtworkCache => 'アートワークキャッシュ';

  @override
  String get storageSoundfonts => 'サウンドフォント';

  @override
  String get storagePresets => 'ビジュアライザープリセット';

  @override
  String get storageOpenedFiles => '開いたファイル';

  @override
  String get storageOpenedEmpty =>
      '外部から開いたファイル（共有、「このアプリで開く」、モバイルのファイル選択）はここにコピーされます。';

  @override
  String get storageInUse => 'プレイリストまたはライブラリで使用中';

  @override
  String get storageDeleteAll => 'すべて削除';

  @override
  String get storageClear => 'クリア';

  @override
  String get storageDeleteSelection => '選択項目を削除';

  @override
  String get storageSelectAll => 'すべて選択';

  @override
  String get storageFilterHint => '名前で絞り込む';

  @override
  String get storageNoMatch => 'この条件に一致するファイルはありません。';

  @override
  String storageSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件選択',
    );
    return '$_temp0';
  }

  @override
  String storageDeleteSelectionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のファイルを削除しますか？',
    );
    return '$_temp0';
  }

  @override
  String storageDeleteSelectionInUseBody(int count, int inUse) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count 件のファイルを削除しますか？うち $inUse 件はプレイリストまたはライブラリで使用中で、その項目はファイルを失います。',
    );
    return '$_temp0';
  }

  @override
  String get storageDownloadsClearBody =>
      'ダウンロード済みのファイルとそのライブラリ行をすべて削除しますか？お気に入りとプレイリストの項目は残りますが、ファイルは再ダウンロードが必要になります。';

  @override
  String get storageSoundfontsClearBody =>
      'インポート分も含めてすべてのサウンドフォントを削除しますか？カタログ分は必要時に再ダウンロードされますが、インポート分は失われます。';

  @override
  String get storagePresetsClearBody =>
      'ダウンロードしたプリセットパックとインポートしたプリセットを削除しますか？同梱プリセットは残ります。パックは再ダウンロードされ、インポート分は失われます。';

  @override
  String get storageOpenedDeleteAllTitle => '開いたファイルを削除';

  @override
  String get storageInUseDeleteTitle => '使用中のファイル';

  @override
  String get storageInUseDeleteBody =>
      'プレイリストまたはライブラリがこのファイルを参照しています。削除するとこれらの項目はファイルなしになります。';

  @override
  String storageCategoryStat(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のファイル — $size',
    );
    return '$_temp0';
  }

  @override
  String storageDownloadsSubtitle(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のファイル — $size · アルバムと曲から管理',
    );
    return '$_temp0';
  }

  @override
  String storageOpenedDeleteAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のファイルを削除しますか？プレイリストやライブラリで使用中のファイルは残ります。',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetStats => '統計をリセット';

  @override
  String get settingsResetStatsSubtitle => '再生履歴と再生回数を削除します';

  @override
  String get settingsClearStatsTitle => '統計をリセットしますか？';

  @override
  String get settingsClearStatsBody =>
      '次の項目が完全に削除されます:\n• すべての再生履歴\n• 再生回数\n\nお気に入りとライブラリには影響しません。';

  @override
  String get settingsStatsCleared => '統計を削除しました';

  @override
  String get settingsResetDatabase => 'データベースをリセット';

  @override
  String get settingsResetDatabaseSubtitle => 'すべて削除します: 履歴、お気に入り、プレイリスト、キャッシュ';

  @override
  String get settingsResetDbTitle => 'データベースをリセットしますか？';

  @override
  String get settingsCleanLocalTitle => '再生できないローカル項目を整理';

  @override
  String get cleanStageScan => '項目を確認中…';

  @override
  String get cleanStageSync => 'アカウントと同期中…';

  @override
  String get cleanStagePurge => 'アカウントから削除中…';

  @override
  String get cleanStageDelete => 'この端末から削除中…';

  @override
  String get settingsCleanLocalBody =>
      'このデバイスにないファイルを指すライブラリ項目です。アカウントからも削除されるため、他のデバイスからも消えます。';

  @override
  String settingsCleanLocalDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件を削除しました',
      zero: '整理する項目はありません',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetDbBody =>
      '次の項目が完全に削除されます:\n• すべての再生履歴\n• すべてのカウンター\n• すべてのお気に入り\n• すべてのプレイリスト\n• キャッシュしたすべてのメタデータ\n\nオーディオファイルは削除されません。';

  @override
  String get settingsDbReset => 'データベースをリセットしました';

  @override
  String get settingsDeleteDownloads => 'ダウンロードを削除';

  @override
  String get settingsDeleteDownloadsSubtitle =>
      'online フォルダのすべてのファイル（曲、アートワーク）を削除します';

  @override
  String get settingsCleanAll => 'ローカルデータベースとキャッシュを整理';

  @override
  String get settingsCleanAllSubtitle =>
      'ファイルが消えた項目、別の端末にあるファイルを指すライブラリ項目を削除し、アートワークとメタデータのキャッシュを空にします';

  @override
  String get settingsCleanAllConfirmBody =>
      '別の端末にあるファイルを指すライブラリ項目は、アカウントからも、つまり他の端末からも削除されます。アートワークとメタデータは次回再生時に再取得されます。';

  @override
  String get settingsDataAdvanced => '詳細';

  @override
  String get settingsDataAdvancedSubtitle => '整理の各手順を個別に、キャッシュ、リセット';

  @override
  String get settingsDataGroupDb => 'データベース';

  @override
  String get settingsDataGroupCache => 'キャッシュ';

  @override
  String get settingsDataGroupReset => 'リセット';

  @override
  String get settingsDeleteDownloadsTitle => 'ダウンロードを削除しますか？';

  @override
  String get settingsDeleteDownloadsBody =>
      'online フォルダにダウンロードしたすべてのファイル（曲、アルバム、アートワーク）が完全に削除されます。\n\nデータベースのエントリーは残りますが、存在しないファイルを指すことになります。';

  @override
  String get settingsDownloadsDeleted => 'ダウンロードを削除しました';

  @override
  String get settingsColor => 'カラー';

  @override
  String get settingsPmPresets => 'プリセット';

  @override
  String get settingsPmRandomNext => '次のプリセットをランダムに';

  @override
  String get settingsPmRandomNextSubtitle => 'オフ: プリセットを順番に再生します';

  @override
  String get settingsPmLockPreset => 'プリセットを固定';

  @override
  String get settingsPmLockPresetSubtitle => '自動で切り替えません';

  @override
  String get settingsPmPresetDuration => 'プリセットの切り替え間隔';

  @override
  String get settingsPmTransitions => 'トランジション';

  @override
  String get settingsPmBlend => 'クロスフェード トランジション';

  @override
  String get settingsPmBlendSubtitle => 'オフ: プリセットを即座に切り替えます';

  @override
  String get settingsPmTransitionStyle => 'トランジションのスタイル';

  @override
  String get settingsPmTransitionStyleSubtitle => 'ブレンドで使用するパターン';

  @override
  String get settingsPmTransitionRandom => 'ランダム';

  @override
  String get settingsPmHardcut => 'Hardcut';

  @override
  String get settingsPmShowPresetName => 'プリセット切り替え時に名前を表示';

  @override
  String get settingsPmHardcutSubtitle => 'ビートに同期してプリセットを切り替えます';

  @override
  String get settingsPmHardcutTime => 'Hardcut: 最小間隔';

  @override
  String get settingsPmHardcutSensitivity => 'Hardcut: 感度';

  @override
  String get settingsPmRendering => 'レンダリング';

  @override
  String get settingsPmQuality => '画質';

  @override
  String get settingsPmQualitySubtitle => '描画解像度（Max = ネイティブ解像度）';

  @override
  String get settingsPmBeatSensitivity => 'ビート感度';

  @override
  String get settingsPmAspectRatio => 'アスペクト比を維持';

  @override
  String get settingsPmAspectRatioSubtitle => '対応するシェーダーのみ';

  @override
  String get settingsPmPermissive => '寛容モード';

  @override
  String get settingsPmPermissiveSubtitle => 'スクリプトエラーのある .milk ファイルも読み込みます';

  @override
  String get accountTitle => 'アカウント';

  @override
  String get accountSubtitle => 'ライブラリの保存と同期';

  @override
  String get accountAnonymous => '匿名アカウント';

  @override
  String get accountAnonymousExplain =>
      'お気に入りと再生履歴はサーバーに保存されていますが、このデバイスからしか利用できません。メールアドレスを登録すると、他の端末でも取り戻せます。';

  @override
  String get accountEmailAttached => 'アドレスを確認済み — このアカウントは復元できます';

  @override
  String get accountEmailPending => 'アドレスは未確認です';

  @override
  String get accountInsecureStorage =>
      'このデバイスの安全な保管領域が使えません。アカウント識別子は暗号化されずに保存されています。';

  @override
  String get accountSaveCta => 'アカウントを保存';

  @override
  String get accountStatSongs => 'お気に入りの曲';

  @override
  String get accountStatAlbums => 'お気に入りのアルバム';

  @override
  String get accountStatPlays => '再生回数';

  @override
  String get accountCreatedLabel => '作成日';

  @override
  String get accountSignOut => 'ログアウト';

  @override
  String get accountRevoke => 'すべての端末からログアウト';

  @override
  String get accountRevokeSubtitle => 'ほかの端末をすべてログアウトします';

  @override
  String get accountRevokeBody => 'ほかの端末はすべてログアウトされます。この端末は接続されたままです。';

  @override
  String get accountRevokeDone => 'ほかの端末をログアウトしました';

  @override
  String get accountDelete => 'アカウントを削除';

  @override
  String get accountDeleteSubtitle => 'サーバー上のアカウントとデータを消去します。取り消せません。';

  @override
  String accountDeleteBody(int items, int lists) {
    return 'サーバーからお気に入り $items 件とプレイリスト $lists 件を削除します。取り消せません。';
  }

  @override
  String get accountDeleteKeepsLocal => 'ダウンロード済みのファイルとこの端末のライブラリは影響を受けません。';

  @override
  String get accountDeleteDone => 'アカウントを削除しました';

  @override
  String get accountSignOutSubtitle => 'このデバイスは新しい空のアカウントで始まります';

  @override
  String get accountSignOutTitle => 'ログアウトしますか？';

  @override
  String accountSignOutBody(String email) {
    return '$email に送られるコードでこのアカウントに戻れます。';
  }

  @override
  String get accountSignedOut => 'ログアウトしました';

  @override
  String get accountNoSignOut => 'ログアウトは利用できません';

  @override
  String get accountNoSignOutSubtitle => 'メールアドレスがないと、このアカウントは二度と復元できません。';

  @override
  String get accountDetach => 'アドレスの連携を解除';

  @override
  String get accountDetachSubtitle => 'アカウントは匿名に戻ります。データは削除されません';

  @override
  String get accountDetachBody => 'アドレスがないと、このアカウントは他の端末から復元できなくなります。';

  @override
  String get accountDetachDone => 'アドレスの連携を解除しました';

  @override
  String get accountOffline => 'オフラインではアカウントを利用できません';

  @override
  String get accountEmailTitle => 'メールアドレス';

  @override
  String get accountEmailExplain => 'アドレス確認のため6桁のコードを送信します。アカウントの復元にのみ使用します。';

  @override
  String get accountEmailLabel => 'メールアドレス';

  @override
  String get accountCodeTitle => '確認コード';

  @override
  String accountCodeExplain(String email) {
    return '$email にコードを送信しました。有効期限は10分です。';
  }

  @override
  String get accountCodeLabel => '6桁のコード';

  @override
  String get accountSendCode => 'コードを送信';

  @override
  String get accountVerify => '確認';

  @override
  String get accountResend => 'コードを再送信';

  @override
  String accountResendIn(int n) {
    return '再送信まで $n 秒';
  }

  @override
  String get accountCheckSpam => 'メールの到着に1分ほどかかることがあります。迷惑メールフォルダーもご確認ください。';

  @override
  String get accountErrorInvalidEmail => 'アドレスが正しくありません';

  @override
  String get accountErrorTooMany => 'リクエストが多すぎます。数分後にお試しください';

  @override
  String get accountErrorInvalidCode => 'コードが違うか期限切れです';

  @override
  String get accountErrorCodeLength => 'コードは6桁です';

  @override
  String get albumOfflinePartial => 'オフライン — この端末にあるものを表示しています';

  @override
  String get accountErrorNetwork => '接続できませんでした。もう一度お試しください';

  @override
  String get accountMergeTitle => 'このライブラリを統合しますか？';

  @override
  String accountMergeBody(String email) {
    return 'このデバイスのお気に入りと履歴が $email のアカウントに追加されます。取り消せません。';
  }

  @override
  String get accountMergeConfirm => '統合';

  @override
  String get accountCarryLocal => 'この端末のお気に入りを残す';

  @override
  String accountCarryLocalOn(int n) {
    return 'この端末のお気に入り $n 件とプレイリストをアカウントに追加します。';
  }

  @override
  String get accountCarryLocalOff =>
      'この端末から削除し、アカウントのものに置き換えます。ダウンロード済みのファイルは残ります。';

  @override
  String get accountDropLocalTitle => 'この端末のデータを削除しますか？';

  @override
  String get accountCreatedOk => 'アカウントを保存しました。ライブラリは安全です';

  @override
  String get accountMergedOk => 'ログインしました — ローカルのお気に入りを追加しました';

  @override
  String get accountSignedInOk => 'ログインしました';

  @override
  String get playlistEntryMissing => 'このデバイスにファイルがありません';

  @override
  String get playlistEntryMissingRestorable => 'ファイルがありません — 再ダウンロードできます';

  @override
  String playlistMissingCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 件が不明',
    );
    return '$_temp0';
  }

  @override
  String get playlistBackupToAccount => 'アカウントに保存';

  @override
  String get playlistBackupSubtitle => '再インストール後もこのプレイリストを保持します';

  @override
  String get playlistBackupUpdate => '保存内容を更新';

  @override
  String get playlistBackupUpdateSubtitle => 'アカウント上の内容をこの版に置き換えます';

  @override
  String get playlistBackupStop => '保存をやめる';

  @override
  String get playlistBackupStopped => '保存を解除しました';

  @override
  String get playlistBackupDone => 'プレイリストを保存しました';

  @override
  String get playlistBackupFailed => '保存できませんでした';

  @override
  String get playlistBackupNoAccount => 'このデバイスにアカウントがありません';

  @override
  String get playlistSyncTooltip => 'アカウントと同期';

  @override
  String get playlistSyncRunning => '同期中…';

  @override
  String get playlistSyncDone => 'プレイリストを同期しました';

  @override
  String get playlistSyncPartial => '一部のプレイリストを保存できませんでした';

  @override
  String get playlistFetchMissing => '見つからない曲をダウンロード';

  @override
  String get playlistFetchDone => '見つからない曲をダウンロードしました';

  @override
  String get playlistFetchPartial => '一部の曲をダウンロードできませんでした';

  @override
  String get playlistEntryFetchFailed => 'この曲をダウンロードできませんでした';

  @override
  String get accountStatPlaylists => 'プレイリスト';

  @override
  String get accountSyncNow => '今すぐ同期';

  @override
  String get accountSyncAuto => 'バックグラウンドで自動的に実行されます';

  @override
  String get accountSyncAnonymous =>
      'サーバーにバックアップ済み。別の端末と同期するにはメールアドレスを追加してください。';

  @override
  String get accountSyncPending => '送信待ちの変更があります';

  @override
  String accountSyncLast(String when) {
    return '最後の同期: $when';
  }

  @override
  String get accountSyncDone => '同期しました';

  @override
  String get accountSyncFailed => '同期に失敗しました。あとで再試行します';

  @override
  String get podiumFirst => '1位';

  @override
  String get podiumSecond => '2位';

  @override
  String get podiumThird => '3位';

  @override
  String podiumMusicOf(String production, String place, String compo) {
    return '$production の音楽、$compo $place';
  }

  @override
  String podiumContains(String place, String compo) {
    return '$compo の$placeを収録';
  }

  @override
  String get podiumBrowserTitle => '表彰台';

  @override
  String get podiumHubBias => '各曲は最高順位で1回だけ数えます。';

  @override
  String get podiumRecentWinners => '最近の優勝作';

  @override
  String get podiumRecentWinnersSubtitle => '直近2年の金賞、新しいコンポから';

  @override
  String get podiumViaSelf => '音楽コンポ';

  @override
  String get podiumViaSelfSubtitle => '曲そのものが出品された';

  @override
  String get podiumViaProduction => 'デモのサウンドトラック';

  @override
  String get podiumViaProductionSubtitle => 'その曲が使われたデモやゲームが入賞';

  @override
  String get podiumByKind => 'コンポの種類別';

  @override
  String get podiumByEra => '年代別';

  @override
  String get podiumByParty => 'パーティ別';

  @override
  String get podiumByPartySubtitle => 'メダル数で並べたパーティシリーズ';

  @override
  String get podiumTopArtists => '受賞の多いアーティスト';

  @override
  String get podiumAll => 'すべての表彰台';

  @override
  String get podiumAllSubtitle => '新しいコンポから、次に順位順';

  @override
  String get podiumChipVia => '性質';

  @override
  String get podiumChipKind => 'コンポの種類';

  @override
  String get podiumChipSeries => 'パーティ';

  @override
  String get podiumChipEra => '年代';

  @override
  String get compoKindTracked => 'Tracked';

  @override
  String get compoKindChip => 'Chip';

  @override
  String get compoKindStreaming => 'Streaming';

  @override
  String get compoKindExecutable => '実行形式';

  @override
  String get compoKindOldskool => 'Oldskool';

  @override
  String get compoKindCombined => '総合';

  @override
  String get compoKindSoundtrack => 'サウンドトラック';

  @override
  String get compoKindTrackedHint => 'トラッカーモジュール：MOD、XM、IT…';

  @override
  String get compoKindChipHint => 'チップ音楽：SID、AY、NES、ゲームボーイ…';

  @override
  String get compoKindStreamingHint => 'ストリーミング音源：MP3、OGG、WAV…';

  @override
  String get compoKindExecutableHint => '極小プログラムが生成する音楽';

  @override
  String get compoKindOldskoolHint => '当時のハードまたはトラッカー、ストリーミングなし';

  @override
  String get compoKindCombinedHint => '形式の制限がないコンポ';

  @override
  String get compoKindSoundtrackHint => '入賞したデモやゲームの音楽';

  @override
  String podiumDecadeLabel(String decade) {
    return '$decade年代';
  }

  @override
  String get podiumSortPodium => '新しいコンポから';

  @override
  String get competitionEmpty => 'このコンペにはエントリーがありません';

  @override
  String get competitionEntryNoMusic => 'このエントリーのカタログ音源はありません';

  @override
  String competitionEntryTunes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 曲',
    );
    return '$_temp0';
  }

  @override
  String get onboardingSkip => 'スキップ';

  @override
  String get onboardingNext => '次へ';

  @override
  String get onboardingStart => 'はじめる';

  @override
  String get onboardingWelcomeTitle => 'Rewamp へようこそ';

  @override
  String get onboardingWelcomeBody =>
      'チップチューン、トラッカーモジュール、ゲーム音楽のためのプレーヤー。Amiga、Atari、C64、家庭用ゲーム機、アーケード、PC。大規模なオンラインアーカイブから聴くことも、手持ちのファイルを開くこともできます。';

  @override
  String onboardingVersion(String version, String build) {
    return 'バージョン $version（ビルド $build）';
  }

  @override
  String get onboardingExploreTitle => 'さがす';

  @override
  String get onboardingExploreBody =>
      '主要なオンラインアーカイブから、数万曲のチップチューンやトラッカーモジュールを、アーティスト・アルバム・プラットフォーム・パーティー別に探せます。タップで再生、ダウンロードで手元に保存。';

  @override
  String get onboardingLibraryTitle => 'ライブラリ';

  @override
  String get onboardingLibraryBody =>
      '気に入った曲を保存し、プレイリストを作り、フォルダーで整理できます。ダウンロードした曲はオフラインでも再生でき、ログインすればライブラリは端末間で同期します。';

  @override
  String get onboardingPlayerTitle => 'プレイヤー';

  @override
  String get onboardingPlayerBody =>
      'スワイプで曲を切り替え、ビジュアライザーを開けます。オシロスコープ、音声ごとのスコープ、流れる音符、トラッカーグリッド。複数曲を含むファイルはサブソングを表示し、各ボイスは個別にミュートできます。';

  @override
  String get onboardingReplayTitle => 'はじめに';

  @override
  String get onboardingReplaySubtitle => 'はじめにと機能紹介をもう一度見る';

  @override
  String get settingsPatternTitle => 'パターン';

  @override
  String get settingsPatternSubtitle => 'トラッカーグリッド：色・列・スクロール';

  @override
  String get patternOpaqueBg => '不透明な背景';

  @override
  String get patternOpaqueBgSubtitle => 'グリッドの背後のジャケットを隠します';

  @override
  String get commonSave => '保存';

  @override
  String get commonImport => 'インポート';

  @override
  String get accountDisplayName => '公開名';

  @override
  String get accountDisplayNameNotSet => '未設定 — プレイリストの公開に必要です';

  @override
  String get accountDisplayNameHint => 'クレジットに使う名前です。';

  @override
  String get accountDisplayNameChangeWarning =>
      '変更すると、公開済みのプレイリストはすべて再審査に戻ります。';

  @override
  String get accountDisplayNameTaken => 'この名前は使われています。別の名前を選んでください。';

  @override
  String get accountDisplayNameLength => '2〜40文字。';

  @override
  String get accountDisplayNameSaved => '公開名を保存しました';

  @override
  String accountDisplayNameBackInReview(int n) {
    return '再審査に戻ったプレイリスト: $n';
  }

  @override
  String get playlistPublish => '公開する';

  @override
  String get playlistPublishSubtitle => '公開を申請（審査あり）';

  @override
  String get playlistPublishTitle => 'このプレイリストを公開しますか？';

  @override
  String get playlistPublishBody =>
      '承認されると全員に表示され、公開名でクレジットされます。ジャケットは収録曲から作られます。';

  @override
  String get playlistPublishCta => '申請';

  @override
  String get playlistPublishSubmitted => '審査に送りました';

  @override
  String get playlistPublishPending => '承認待ち';

  @override
  String get playlistPublishApproved => '公開中';

  @override
  String playlistPublishRejected(String reason) {
    return '却下: $reason';
  }

  @override
  String get playlistPublishRejectedShort => '却下';

  @override
  String get playlistPublishNeedName => 'クレジットに使う名前を選んでください';

  @override
  String get playlistPublishNeedTracks => '公開するには5曲以上必要です';

  @override
  String get playlistPublishHasLocal => '端末内のファイルは公開できません — 他の人は再生できません';

  @override
  String get playlistPublishTooManyPending => '承認待ちのプレイリストがすでに3つあります';

  @override
  String get playlistPublishRefused => '公開が却下されました: 曲と申請中のプレイリストを確認してください';

  @override
  String get playlistPublishFailed => '公開に失敗しました';

  @override
  String get playlistPublishWithdrawn => 'プレイリストは非公開に戻りました';

  @override
  String get playlistUnpublish => '非公開にする';

  @override
  String get playlistUnpublishSubtitle => '公開プレイリストから外します';

  @override
  String get playlistRenamePublishedTitle => '公開中のプレイリストの名前を変更しますか？';

  @override
  String get playlistRenamePublishedBody =>
      '審査対象は名前です。変更するとプレイリストは再審査に戻り、その間は非公開になります。曲の追加や並べ替えでは戻りません。';

  @override
  String playlistByAuthor(String author) {
    return '$author';
  }

  @override
  String get settingsSpectrumMode => 'スペクトラムのモード';

  @override
  String get settingsSpectrumModeStandard => '標準';

  @override
  String get settingsSpectrumModeColored => 'カラー';

  @override
  String get settingsSpectrumModeBeam => 'ビーム';

  @override
  String get settingsSpectrumModeLine => 'ライン';

  @override
  String get settingsSpectrumModeRing => 'リング';

  @override
  String get settingsPianoMode => 'ピアノの表示';

  @override
  String get settingsPianoModeRoll => '鍵盤';

  @override
  String get settingsPianoModeFalling => '落下するノート';

  @override
  String get settingsPianoColor => '色';

  @override
  String get settingsPianoColorVoice => '声部別';

  @override
  String get settingsPianoColorInstrument => '楽器別';

  @override
  String get settingsPianoGlow => '打鍵した鍵盤の光';

  @override
  String get settingsPianoLighting => '鍵盤の光と影';

  @override
  String get settingsPianoVoiceNames => '声部名';

  @override
  String get featuredAdditionsHeader => 'カタログの新着';

  @override
  String get featuredAdditionsCard => '追加されたばかり';

  @override
  String get featuredAdditionsPlaylist => '追加されたばかりの曲';

  @override
  String get releaseNotesTitle => '新着情報';

  @override
  String get releaseNotesDataReset =>
      'このバージョンのためにローカルデータを初期化しました。ライブラリとプレイリストはアカウントから再構築されます。ダウンロードはやり直しです。';

  @override
  String get releaseNotesDismiss => '続ける';

  @override
  String get pmManagePresets => 'プリセットを管理';

  @override
  String get pmPickTooltip => 'プリセットを選択';

  @override
  String get pmPickFilter => 'プリセットを絞り込む';

  @override
  String get pmSourceTooltip => 'プリセットのソース';

  @override
  String get pmAddToPlaylistTooltip => 'プリセットをプレイリストに追加';

  @override
  String pmSlowPresetDropped(String name) {
    return '「$name」はこの端末には重すぎるため除外しました。';
  }

  @override
  String get pmSlowDeviceTitle => 'この端末では処理が追いつきません';

  @override
  String get pmSlowDeviceOff =>
      'ビジュアライザーを停止しました。この端末では Milkdrop プリセットに追いつけません。';

  @override
  String settingsPmSlowPresets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個のプリセットを除外中',
    );
    return '$_temp0';
  }

  @override
  String get settingsPmSlowPresetsSubtitle => 'この端末では重すぎます。再生時に飛ばします。';

  @override
  String get settingsPmSlowPresetsRestore => '元に戻す';

  @override
  String get pmSourceBundled => '内蔵プリセット';

  @override
  String get pmSourceImports => 'インポートしたプリセット';

  @override
  String get pmSourceAll => 'すべてのプリセット';

  @override
  String pmPresetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のプリセット',
    );
    return '$_temp0';
  }

  @override
  String get pmNewPlaylist => '新しいプレイリスト…';

  @override
  String get pmPlaylistName => 'プレイリスト名';

  @override
  String get pmAddedToPlaylist => 'プレイリストに追加しました';

  @override
  String get pmAlreadyInPlaylist => 'すでにこのプレイリストにあります';

  @override
  String get pmTabPacks => 'パック';

  @override
  String get pmTabBrowse => 'ブラウズ';

  @override
  String get pmTabPlaylists => 'プレイリスト';

  @override
  String get pmTabPopular => '人気';

  @override
  String get pmTabSetAside => '除外';

  @override
  String get pmSetAsideEmpty => '除外はありません。この端末が 6 fps を下回るプリセットがここに入ります。';

  @override
  String get pmSetAsideRestoreAll => 'すべて元に戻す';

  @override
  String get pmInstall => 'インストール';

  @override
  String get pmInstallQueued => 'インストール待ち';

  @override
  String get pmUninstall => 'アンインストール';

  @override
  String get pmUninstalled => 'パックを削除しました';

  @override
  String get pmUse => '使用';

  @override
  String get pmDefaultPackBanner => 'おすすめのスターターパック';

  @override
  String pmLicense(String license) {
    return 'ライセンス: $license';
  }

  @override
  String get pmPacksOffline => 'サーバーに接続できません';

  @override
  String get pmSearchPresets => 'プリセットを検索…';

  @override
  String get pmPlayNow => '今すぐ再生';

  @override
  String get pmDownloadAction => 'ダウンロード';

  @override
  String get pmDownloaded => 'プリセットをダウンロードしました';

  @override
  String get pmDownloadFailed => 'ダウンロードに失敗しました';

  @override
  String pmPreviewing(String name) {
    return '再生中: $name';
  }

  @override
  String get pmLocalSection => 'マイプレイリスト';

  @override
  String get pmCuratedSection => 'Rewamp プレイリスト';

  @override
  String get pmImportPlaylist => 'ダウンロードして使用';

  @override
  String get pmPlaylistImported => 'プレイリストの準備ができました';

  @override
  String get pmImportFiles => 'ファイルをインポート…';

  @override
  String pmImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のプリセットをインポートしました',
      zero: 'プリセットはインポートされませんでした',
    );
    return '$_temp0';
  }

  @override
  String get pmPresetsImported => 'プリセットを projectM ライブラリに追加しました';

  @override
  String get pmNoPlaylists => 'プリセットのプレイリストはまだありません';

  @override
  String get pmSourceApplied => 'プリセットのソースを適用しました';

  @override
  String get pmPlaylistEmpty => 'このプレイリストは空です';

  @override
  String get pmDays7 => '7日間';

  @override
  String get pmDays30 => '30日間';

  @override
  String get pmDays365 => '1年';

  @override
  String pmUsesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 回再生',
    );
    return '$_temp0';
  }

  @override
  String get pmInstallFailed => 'インストールに失敗しました';

  @override
  String get pmSingleDownloads => '個別ダウンロード';

  @override
  String pmAvailableIn(String pack) {
    return '$pack に収録';
  }

  @override
  String get pmCleanUp => '整理';

  @override
  String pmCleanedUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のプリセットを削除しました',
      zero: '整理するものはありません',
    );
    return '$_temp0';
  }

  @override
  String get pmLockAction => 'このプリセットを固定';

  @override
  String get pmUnlockAction => 'プリセットの固定を解除';

  @override
  String get pmOrderRandom => 'プリセットをシャッフル';

  @override
  String get pmOrderSequential => 'プリセットを順番に';

  @override
  String get pmUpdateAvailable => '更新があります';

  @override
  String get pmUpdate => '更新';

  @override
  String get pmSelectAll => 'すべて選択';

  @override
  String get pmSelectNone => '選択を解除';

  @override
  String pmSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件選択中',
    );
    return '$_temp0';
  }

  @override
  String get pmUnusedTextures => '未使用のテクスチャ';

  @override
  String pmTexturesFreed(String size) {
    return '$size を解放しました';
  }

  @override
  String pmTexturesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'テクスチャ $count 件',
    );
    return '$_temp0';
  }

  @override
  String get browseCharts => 'チャート';

  @override
  String get chartsGlobal => 'グローバル';

  @override
  String get chartsByCollection => 'コレクション別';

  @override
  String get chartsTopSongs => 'トップ曲';

  @override
  String get chartsTopAlbums => 'トップアルバム';

  @override
  String get chartsRewampSection => 'Top rewamp';

  @override
  String get chartsPublishedSection => '公開チャート';

  @override
  String chartsUpdated(String date) {
    return '更新: $date';
  }

  @override
  String get chartsSource => 'ソース';

  @override
  String get settingsMidiSynth => 'MIDI シンセサイザー';

  @override
  String get settingsMidiSynthAuto => '自動（ファイルが要求する場合は MT-32）';

  @override
  String get settingsMidiSynthSoundfont => 'SoundFont (FluidLite)';

  @override
  String get settingsMidiSynthMt32 => 'Roland MT-32（エミュレーション）';

  @override
  String get settingsMt32Section => 'Roland MT-32 エミュレーション';

  @override
  String get settingsMt32RomsTitle => 'MT-32 ROM';

  @override
  String get settingsMt32RomsMissing =>
      '使用できる ROM セットがありません — MT-32 または CM-32L のコントロール ROM と PCM ROM を読み込んでください';

  @override
  String settingsMt32RomsActive(String set) {
    return '使用中のセット: $set';
  }

  @override
  String get settingsMt32Import => 'ROM ファイルを読み込む…';

  @override
  String get settingsMt32ImportSubtitle =>
      'コントロール ROM + PCM ROM（.rom/.bin）、MAME の分割ファイルにも対応。ROM はアプリに含まれていません。';

  @override
  String settingsMt32ImportRejected(String name) {
    return '$name は既知の MT-32 / CM-32L ROM ではありません';
  }

  @override
  String settingsMt32ImportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個の ROM ファイルを読み込みました',
    );
    return '$_temp0';
  }

  @override
  String get settingsMt32Model => 'モデル';

  @override
  String get settingsMt32ModelAuto => '自動（CM-32L があればそれを使用）';

  @override
  String get settingsMt32Reverb => 'リバーブ';

  @override
  String get engineDescMt32 =>
      'MIDI 用 Roland MT-32 / CM-32L エミュレーション（.mid/.midi/.kar/.rmi）';

  @override
  String get miniWindowEnter => 'ミニプレーヤー';

  @override
  String get miniWindowExit => 'メインウィンドウに戻る';

  @override
  String get miniWindowIdle => '再生中の曲はありません';

  @override
  String get settingsAlwaysOnTopTitle => '常に手前に表示';

  @override
  String get settingsAlwaysOnTopSubtitle =>
      'ウィンドウを常に他より手前に表示します（メインウィンドウとミニプレーヤーの両方）';

  @override
  String get windowAlwaysOnTopOn => '常に手前に表示：オン';

  @override
  String get miniWindowCoverFill => 'ジャケットを拡大して全体に表示';

  @override
  String get miniWindowCoverFit => 'ジャケット全体を表示';

  @override
  String get libraryFileMissing => 'ファイルがありません';

  @override
  String get settingsPlayStartSection => '再生の開始';

  @override
  String get settingsPlayStartInApp => 'アプリ内で曲をタップしたとき';

  @override
  String get settingsPlayStartInAppHint => '長押し(右クリック)では常に選択肢が表示されます。';

  @override
  String get settingsPlayStartExternal => 'システムから開いたファイル';

  @override
  String get settingsPlayStartExternalHint =>
      'ダブルクリック、「このアプリで開く」、アプリアイコンへのドロップ。';

  @override
  String get settingsPlayStartAsk => '確認する';

  @override
  String get settingsLaunchWindow => '起動時';

  @override
  String get settingsLaunchWindowNormal => '通常のウインドウ';

  @override
  String get settingsLaunchWindowMini => 'ミニプレーヤー';

  @override
  String get settingsLaunchWindowLast => '終了時と同じ';

  @override
  String get miniWindowQuit => 'Rewamp を終了';

  @override
  String get miniWindowCompact => 'コンパクトなミニプレーヤー';

  @override
  String get settingsMidiSynthOpl3 => 'OPL3 FM（AdLib / Sound Blaster）';

  @override
  String get settingsMidiSynthOpn2 => 'OPN2 FM（Mega Drive / Genesis）';

  @override
  String get settingsEngineAdlmidiSubtitle =>
      'エミュレートされたOPL3チップでMIDIとDOSゲーム音楽を再生';

  @override
  String get settingsEngineOpnmidiSubtitle =>
      'エミュレートされたOPN2 / OPNAチップでMIDIを再生（メガドライブ、PC-98）';

  @override
  String get settingsAdlBank => '音色バンク';

  @override
  String get settingsAdlEmulator => 'エミュレーター';

  @override
  String get settingsAdlChips => 'エミュレートするチップ数';

  @override
  String get settingsAdlVolumeModel => '音量モデル';

  @override
  String get settingsAdlVolumeGeneric => '汎用';

  @override
  String get settingsAdlSoftPan => 'なめらかなパン';

  @override
  String get engineDescAdlmidi =>
      'エミュレートされたOPL3チップでMIDI・XMI・DMX MUS・HMI/HMP（AdLib / Sound Blaster）';

  @override
  String get engineDescOpnmidi => 'エミュレートされたOPN2（メガドライブ）またはOPNA（PC-98）チップでMIDI';

  @override
  String get fmBanksBuiltIn => '内蔵';

  @override
  String get fmBanksImported => 'インポート済み';

  @override
  String get fmBanksFilterHint => '名前で絞り込み';

  @override
  String get fmBanksNoMatch => '一致するバンクはありません';

  @override
  String get fmBanksImportedEmpty =>
      'インポートしたバンクはまだありません。.wopl または .wopn ファイルをウィンドウにドロップするか、Rewamp で開くか、ここからインポートしてください。';

  @override
  String fmBankImported(String name, String engine) {
    return 'バンク「$name」をインポートし、$engine に設定しました';
  }

  @override
  String fmBankImportInvalid(String name) {
    return '「$name」は WOPL / WOPN バンクではありません';
  }

  @override
  String fmBankDeleteConfirm(String name) {
    return 'バンク「$name」を削除しますか？';
  }

  @override
  String get fmBanksImportTile => 'バンクをインポート…';

  @override
  String fmBanksImportSubtitle(String ext) {
    return '$ext ファイル（Wohlstand のバンクエディタやコレクションのもの）。判定はファイルのヘッダーで行います。インポートしたバンクはバンク一覧から削除できます。';
  }

  @override
  String get fmEmuAccuracyVeryHigh => '非常に忠実';

  @override
  String get fmEmuAccuracyGood => '忠実';

  @override
  String get fmEmuAccuracyApproximate => '近似';

  @override
  String get fmEmuCpuLight => '高速';

  @override
  String get fmEmuCpuMedium => 'CPU負荷 中';

  @override
  String get fmEmuCpuHeavy => 'CPU負荷 高';

  @override
  String settingsDefaultFor(String format) {
    return '$format の既定のプレーヤー';
  }

  @override
  String get settingsDefaultForActive => 'このエンジンがこの形式を再生します';

  @override
  String settingsDefaultForSet(String section) {
    return 'タップするとこの形式をこのエンジンで再生します（すべての選択肢は「$section」にもあります）';
  }

  @override
  String get settingsDecoderDosMidi => 'DOSゲームのMIDI（XMI、MUS、HMI…）';

  @override
  String get playWithTitle => '再生エンジンを選ぶ…';

  @override
  String playWithAuto(String engine) {
    return '自動（$engine）';
  }

  @override
  String get playWithPlayingNow => '再生中';

  @override
  String get playWithRemember => 'この選択を記憶する';

  @override
  String get playWithRememberOn => 'このファイル（またはアルバム）を再生するたびに';

  @override
  String get playWithRememberOff => '今回の再生のみ';

  @override
  String get playWithScopeFile => 'このファイル';

  @override
  String get playWithScopeAlbum => 'アルバム全体';

  @override
  String get playWithApply => '再生';

  @override
  String playWithCurrent(String engine) {
    return 'エンジン：$engine';
  }

  @override
  String get settingsForgetPlayWith => '「再生エンジンを選ぶ」の選択を消去';

  @override
  String settingsForgetPlayWithSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '記憶された選択：$count 件',
      zero: '記憶された選択はありません',
    );
    return '$_temp0';
  }

  @override
  String get settingsForgetPlayWithBody =>
      'ファイルやアルバムに記憶したもの（エンジン、バンク、SoundFont、モデル）をすべて消去します。既定の設定で再生されるようになります。';

  @override
  String get playWithBank => '音色バンク';

  @override
  String playWithBankDefault(String name) {
    return '設定のバンク（$name）';
  }

  @override
  String get fmBankInUseTitle => '使用中のバンク';

  @override
  String fmBankInUseIntro(String name) {
    return '「$name」は次に選ばれています：';
  }

  @override
  String fmBankInUseFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個のファイル',
    );
    return '$_temp0';
  }

  @override
  String fmBankInUseAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 枚のアルバム',
    );
    return '$_temp0';
  }

  @override
  String get fmBankInUseOutro => 'これらはエンジン設定のバンクで再生されるようになります。それでも削除しますか？';

  @override
  String playWithSoundfontDefault(String name) {
    return '設定の SoundFont（$name）';
  }

  @override
  String playWithMt32Default(String model) {
    return '設定：$model';
  }

  @override
  String get playWithOptionSetting => '設定';

  @override
  String get soundfontInUseTitle => '使用中の SoundFont';

  @override
  String get soundfontInUseOutro =>
      'これらは設定の SoundFont で再生されるようになります。それでも削除しますか？';

  @override
  String get playWithTitleAlbum => 'アルバムを次で再生…';

  @override
  String get playWithSave => '保存';

  @override
  String get shortcutsTitle => 'キーボードショートカット';

  @override
  String get shortcutsSubtitle => '再生、ビジュアライザー、ウィンドウのキー';

  @override
  String get shortcutsHint =>
      'テキスト欄にフォーカスがある間、単独のキーは無視されます。ビジュアライザーのキーは表示中のみ有効です。';

  @override
  String get shortcutsGroupTransport => '再生';

  @override
  String get shortcutsGroupVisualizer => 'ビジュアライザー';

  @override
  String get shortcutsGroupWindow => 'ウィンドウとナビゲーション';

  @override
  String get shortcutsKeySpace => 'スペース';

  @override
  String get shortcutsKeyEscape => 'Esc';

  @override
  String get shortcutPlayPause => '再生 / 一時停止';

  @override
  String get shortcutPrevTrack => '前のトラック';

  @override
  String get shortcutNextTrack => '次のトラック';

  @override
  String get shortcutSeekBack10 => '10 秒戻る';

  @override
  String get shortcutSeekForward10 => '10 秒進む';

  @override
  String get shortcutSeekBack60 => '1 分戻る';

  @override
  String get shortcutSeekForward60 => '1 分進む';

  @override
  String get shortcutSeekPercent => 'トラックの 0 %…90 % へ移動';

  @override
  String get shortcutRepeat => 'リピートモード';

  @override
  String get shortcutShuffle => 'シャッフル';

  @override
  String get shortcutFavorite => 'お気に入り';

  @override
  String get shortcutSpeedDown => '遅く';

  @override
  String get shortcutSpeedUp => '速く';

  @override
  String get shortcutSpeedReset => '通常速度';

  @override
  String get shortcutVizNext => '次のビジュアライザー';

  @override
  String get shortcutVizPrev => '前のビジュアライザー';

  @override
  String get shortcutVizControls => 'ビジュアライザーの操作を表示';

  @override
  String get shortcutPmNext => 'projectM: 次のプリセット';

  @override
  String get shortcutPmPrev => 'projectM: 前のプリセット';

  @override
  String get shortcutPmLock => 'projectM: プリセットをロック';

  @override
  String get shortcutPmRandom => 'projectM: ランダム順';

  @override
  String get shortcutPmPicker => 'projectM: プリセット一覧';

  @override
  String get shortcutMiniWindow => 'ミニプレーヤー';

  @override
  String get shortcutMiniViz => 'ビジュアライザー付きミニプレーヤー';

  @override
  String get shortcutAlwaysOnTop => '常に最前面';

  @override
  String get shortcutPlayer => 'プレーヤーを開く / 閉じる';

  @override
  String get shortcutEscape => '最前面のパネルを閉じる';

  @override
  String get shortcutQueue => 'キューパネル';

  @override
  String get shortcutSearch => '検索';

  @override
  String get shortcutTabs => 'タブ（サイドバーの順）';

  @override
  String get shortcutOpenFiles => 'ファイルを開く…';

  @override
  String get shortcutLinkFolder => 'フォルダをリンク…';

  @override
  String get shortcutInfo => 'トラック情報';

  @override
  String get shortcutSettings => '設定';

  @override
  String get shortcutFullscreen => '全画面';

  @override
  String get shortcutHelp => 'この一覧';

  @override
  String get navHelp => 'ヘルプ';

  @override
  String get helpTitle => 'ヘルプ';

  @override
  String get helpDocsTitle => 'オンラインドキュメント';

  @override
  String get helpDocsSubtitle => 'rewamp.app のスクリーンショット付きガイド（英語）';

  @override
  String get sleepTimerTitle => 'スリープタイマー';

  @override
  String get sleepTimerExplain => '選んだ時間が過ぎると再生を一時停止します。最後の30秒でフェードアウトします。';

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分',
    );
    return '$_temp0';
  }

  @override
  String sleepTimerRemainingMinutes(int count) {
    return '$count分';
  }

  @override
  String sleepTimerRemainingSeconds(int count) {
    return '$count秒';
  }

  @override
  String sleepTimerActiveRemaining(String time) {
    return '残り: $time';
  }

  @override
  String get sleepTimerOff => 'オフにする';

  @override
  String get sleepTimerEnded => 'スリープタイマー終了 — 再生を一時停止しました';

  @override
  String get sleepTimerNothingToPlay => '最近再生した曲がありません';

  @override
  String get releaseNotesV15Famitracker =>
      'FamiTracker モジュール（.ftm、.0cc、.dnm）を Dn-FamiTracker 自身のエンジンで再生するようになりました。作曲者が聴いていたとおりの音で、トラック、ボイス、パターン、ネイティブの速度調整に対応。Furnace は「再生エンジンを選ぶ…」から引き続き使えます。';

  @override
  String get releaseNotesV15Radio =>
      'プレイリスト：各プレイリストに「ラジオ」と「サプライズ」ボタンを追加。プレイリスト画面からはすべてのプレイリストをまとめて再生できます。';

  @override
  String get releaseNotesV15Fades =>
      '設定 → エンジン：Game Music Emu で再生する NSF のフェードアウト時間を選べるようになり、NEZplug で再生する HES/SGC は途切れずにフェードアウトするようになりました。';

  @override
  String get releaseNotesV15Notes =>
      'ビジュアライザー：同じ高さで弾き直された音が、譜面・ピアノ・パターン表示で新しい音符として表示されるようになりました（NES と拡張音源）。';

  @override
  String get releaseNotesV15Playlists =>
      'M3U プレイリスト：ファイルブラウザから直接開けます。ヘッダーに書かれたアルバム・アーティスト・作曲者を表示し、GBS の 1 曲だけのプレイリストは正しい曲を再生します。';

  @override
  String get releaseNotesV15Intro => '設定 → 一般：起動時のイントロをスキップするオプションを追加。';

  @override
  String get releaseNotesV15Fixes =>
      '修正：同期後にお気に入りが元に戻ってしまう問題、GBA 音楽（GSF）の Square 2 オシロスコープに Wave チャンネルも表示される問題、巻き戻し後に SID フィルターが元に戻る問題、AdLib のタイトルと作者のアクセント付き文字、名前を持つチップチューンファイルでプレーヤーにアーティストが表示されない問題。';

  @override
  String get releaseNotesV15EngineFixes =>
      'その他の修正：GBA のオシロスコープが音と同期するようになり、VGM ファイルのオシロスコープで NES のサンプル（DPCM）が切れなくなり、同じパソコンに Furnace トラッカーが入っていると Furnace の曲が遅くなったりピッチスライドがずれたりする問題を修正しました。';

  @override
  String get releaseNotesV15Platforms =>
      'Android：Dolby Atmos 使用時も、音符とオシロスコープが音と同期し、再び滑らかに動きます。リンクしたフォルダでは、NSF と GBS がすべての曲を表示し、.vgz が開け、キャッシュを消去してもアーカイブ内の曲がプレイリストに残ります。Android と Linux：ライブラリ名の大文字・小文字が異なる PSF セットを再生できるようになりました。';

  @override
  String get settingsRenderBackend => 'レンダリングエンジン';

  @override
  String get settingsRenderBackendAuto => '自動';

  @override
  String get settingsRenderBackendAutoHint =>
      'Apple Silicon搭載MacではImpeller、Intel MacではSkia';

  @override
  String get settingsRenderBackendImpellerHint =>
      '最新のレンダラー。ガラス効果をフルに表示。一部のIntel Macで文字が崩れることがあります。';

  @override
  String get settingsRenderBackendSkiaHint =>
      '従来のレンダラー。Intel Macでより安全。ガラス効果は簡略化されます。';

  @override
  String settingsRenderBackendActive(String name) {
    return '使用中：$name';
  }

  @override
  String get settingsRenderBackendRestart => '次回の起動時に適用されます';

  @override
  String get carPlayNext => '次の曲';

  @override
  String get carPlayPrevious => '前の曲';

  @override
  String get settingsCarPlayCreditTitle => 'CarPlay & Siri';

  @override
  String get settingsCarPlayCreditSubtitle => '最初の貢献：Heine Kastbjerg（bstrr）';

  @override
  String get liveTitle => 'ライブ';

  @override
  String livePill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count人がオンライン',
    );
    return '$_temp0';
  }

  @override
  String liveSubOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '現在$count人がRewampを利用中',
    );
    return '$_temp0';
  }

  @override
  String liveSubListening(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count人が再生中',
    );
    return '$_temp0';
  }

  @override
  String get liveBucketNow => '再生中';

  @override
  String get liveBucketHour => 'この1時間';

  @override
  String get liveBucketToday => '今日のこれまで';

  @override
  String liveNListening(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count人が再生中',
    );
    return '$_temp0';
  }

  @override
  String liveNPlays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count回再生',
    );
    return '$_temp0';
  }

  @override
  String get liveEmpty => 'まだ表示できるものはありません。';

  @override
  String get livePrivacy => '匿名：表示されるのは曲だけで、誰が聴いているかは表示されません。';

  @override
  String get liveUnavailable => 'まだ利用できません。';

  @override
  String get settingsShareListeningTitle => 'ライブに自分の再生を表示';

  @override
  String get settingsShareListeningSubtitle =>
      '再生は引き続き統計とチャートに反映されます。ライブに表示されないだけです。';

  @override
  String get settingsLiveShowSelfTitle => 'ライブで自分の再生も見る';

  @override
  String get settingsLiveShowSelfSubtitle =>
      'ライブには通常、自分が再生中の曲は表示されません。変わるのは自分の画面だけで、他の人の表示は変わりません。';

  @override
  String get shortcutVizInfo => '曲名とプリセット名を表示';

  @override
  String get handoffTitle => '続きから再生';

  @override
  String get handoffResume => 'ここで再開';

  @override
  String get handoffDismiss => '閉じる';

  @override
  String get handoffGone => 'これらの曲は利用できなくなりました。';

  @override
  String get statsRhythm => '再生のリズム';

  @override
  String get statsFavHour => 'よく聴く時間帯';

  @override
  String get statsFavDay => 'よく聴く曜日';

  @override
  String get statsRecordDay => '最多再生日';

  @override
  String get statsStreakCurrent => '現在の連続日数';

  @override
  String get statsStreakLongest => '最長連続日数';

  @override
  String statsDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String get statsDiscovery => '新しい出会い';

  @override
  String get statsNewTracks => '新しい曲';

  @override
  String get statsNewArtists => '新しいアーティスト';

  @override
  String get statsNewAlbums => '新しいアルバム';

  @override
  String get statsDiscoveryShare => '新しい曲の再生';

  @override
  String get statsByPlatform => 'プラットフォーム別';

  @override
  String get statsVsPrevious => '前の期間との比較';

  @override
  String get statsHabits => '聴き方';

  @override
  String get statsAvgPlay => '平均再生時間';

  @override
  String get statsCompleted => '最後まで再生';

  @override
  String get statsOnRepeat => 'リピート再生';

  @override
  String get statsTop10Share => '上位10アーティストの割合';

  @override
  String get statsByEra => '年代別';

  @override
  String get statsByDevice => 'デバイス別';

  @override
  String get statsPodiumPlays => '入賞曲の再生';

  @override
  String get liveOnlyYou => 'あなたです';

  @override
  String get liveIncludingYou => 'あなたを含む';

  @override
  String get vizLayoutSolo => 'このビジュアライザーのみ表示';

  @override
  String get vizLayoutShowAll => 'すべてのビジュアライザーを表示';

  @override
  String get settingsVizLayoutReset => 'ビジュアライザーの配置をリセット';

  @override
  String get settingsVizLayoutHint =>
      '複数のビジュアライザーを組み合わせるには、ビジュアライザーのボタンを画面にドラッグします。長押しで移動、画面の外にドラッグすると削除できます。';

  @override
  String get quizTitle => 'イントロクイズ';

  @override
  String get quizPlay => 'プレイ';

  @override
  String get quizStart => 'スタート';

  @override
  String get quizNext => '次へ';

  @override
  String get quizSeeResult => '結果を見る';

  @override
  String quizRules(int count, int seconds) {
    return '全 $count 問。1 問あたり $seconds 秒：早く答えるほど高得点です。1〜4 キーで回答、Enter で次へ。';
  }

  @override
  String quizIntroShort(int count, int seconds) {
    return '$seconds 秒のクリップが $count 問、それぞれ 4 択。早く答えるほど高得点です。';
  }

  @override
  String get quizSeriesGames => 'レトロゲーム';

  @override
  String get quizSeriesScene => 'デモシーンとトラッカー';

  @override
  String get quizSeriesMicro8 => '8 ビットパソコン';

  @override
  String get quizSeriesMicro16 => '16 ビットパソコン';

  @override
  String get quizSeriesHintGames => 'ゲーム機とアーケード：ゲームを当てよう';

  @override
  String get quizSeriesHintScene => 'デモパーティーの入賞曲：曲名、作曲者、デモを当てよう';

  @override
  String get quizSeriesHintMicro8 => 'C64、Atari XL、ZX Spectrum：曲名か作曲者を当てよう';

  @override
  String get quizSeriesHintMicro16 => 'Atari ST と Amiga：ゲーム、曲名、作曲者を当てよう';

  @override
  String get quizNoStats => 'デイリーシリーズをプレイすると統計が始まります。';

  @override
  String quizStGood(int correct, int total) {
    return '正解（$correct / $total）';
  }

  @override
  String get quizStPoints => 'ポイント';

  @override
  String get quizStDone => 'プレイしたデイリーシリーズ';

  @override
  String quizStStreak(int best) {
    return '連続日数（最高：$best）';
  }

  @override
  String get quizStPerfect => 'パーフェクト';

  @override
  String quizNGames(int count) {
    return '$count 回プレイ';
  }

  @override
  String get quizPreparing => 'クリップを準備中…';

  @override
  String get quizReady => 'クリップの準備ができました。最初の1曲からタイマーが始まります。';

  @override
  String quizPrepStep(int done, int total, String mb) {
    return '$done / $total · $mb MB';
  }

  @override
  String get quizJudgeFail => 'サーバーから応答がありません。';

  @override
  String get quizRetry => '再試行';

  @override
  String get quizRankedNote => 'このゲームはランキングに反映されます。';

  @override
  String get quizUnranked => 'ランキング対象外：このシリーズはサーバーで判定されていません。';

  @override
  String get quizToday => '今日';

  @override
  String get quizBackToday => '今日';

  @override
  String quizNum(int number) {
    return '#$number';
  }

  @override
  String get quizPrevDay => '前日';

  @override
  String get quizNextDay => '翌日';

  @override
  String quizDayDone(int done, int total) {
    return '$done / $total プレイ済み';
  }

  @override
  String quizRankOf(int rank, int players) {
    return '$players 人中 $rank 位';
  }

  @override
  String quizCrowd(int players, int pct) {
    return '$players 人 · 平均 $pct %';
  }

  @override
  String get quizBoard => 'ランキング';

  @override
  String get quizTabToday => '今日';

  @override
  String get quizTabDay => 'その日';

  @override
  String get quizTabWeek => '7 日間';

  @override
  String get quizTabAll => '全期間';

  @override
  String get quizBoardSoon => 'ランキングは近日公開です。';

  @override
  String get quizBoardEmpty => 'まだ誰もプレイしていません。一番乗りしよう！';

  @override
  String quizBoardFoot(int players, int pct) {
    return '$players 人 · 平均 $pct %';
  }

  @override
  String quizBetterThan(int pct) {
    return 'プレイヤーの $pct % を上回りました';
  }

  @override
  String get quizAnonPlayer => '匿名プレイヤー';

  @override
  String get quizYou => '（あなた）';

  @override
  String quizShadowRank(int rank) {
    return '$rank位に相当します。ランキングに載るにはログインしてください。';
  }

  @override
  String get quizSignInBoard => 'ランキングに載るにはログインしてください。';

  @override
  String get quizMyStats => '自分の成績';

  @override
  String get quizTraining => '練習';

  @override
  String get quizTrainingHint => '選んだテーマからランダムに出題します。記録はされません。';

  @override
  String quizDaily(int number) {
    return 'デイリーシリーズ #$number';
  }

  @override
  String get quizFree => 'フリープレイ';

  @override
  String get quizAllSeries => 'すべてのシリーズ';

  @override
  String get quizAskAlbum => 'どのゲームまたはアルバムの曲？';

  @override
  String get quizAskArtist => '作曲者は誰？';

  @override
  String get quizAskTitle => 'この曲の名前は？';

  @override
  String get quizAskProduction => 'どのデモのサウンドトラック？';

  @override
  String quizRight(int points) {
    return '正解！ +$points';
  }

  @override
  String get quizWrong => '不正解';

  @override
  String get quizTimeUp => '時間切れ';

  @override
  String get quizPts => 'pt';

  @override
  String quizScore(int correct, int total) {
    return '$total 問中 $correct 問正解';
  }

  @override
  String get quizAlreadyDone => 'プレイ済み：このスコアが記録されます。';

  @override
  String get quizPractice => 'もう一度プレイ（練習）';

  @override
  String get quizPracticeNote => '練習プレイ：最初の挑戦のスコアが記録されます。';

  @override
  String get quizShare => '共有';

  @override
  String get quizCopied => '結果をコピーしました';

  @override
  String get quizSkipped => 'クリップを利用できないためスキップしました';

  @override
  String get quizTooFew => '現在このシリーズには再生できるクリップが足りません。';

  @override
  String get quizSignInHint => 'ログインすると、スコアをアカウントに保存してデバイス間で共有できます。';

  @override
  String quizNudge(int count) {
    return '今日のイントロクイズ：未プレイのシリーズが $count 件あります';
  }

  @override
  String get quizSetHome => 'ホームにデイリーリマインダー';

  @override
  String get quizSetHomeHelp =>
      '未プレイのデイリーシリーズがある間、ホームに小さなリンクを表示します。イントロクイズはナビゲーションバーにも残ります。';

  @override
  String get quizPrevMonth => '前の月';

  @override
  String get quizNextMonth => '次の月';

  @override
  String get quizCalAllDone => '今月はすべてプレイ済み';

  @override
  String quizCalTodo(int count) {
    return '今月の未プレイのシリーズ：$count';
  }

  @override
  String get quizLegendTodo => '未プレイ';

  @override
  String get quizLegendDone => 'プレイ済み（スコア）';

  @override
  String get quizCustom => 'カスタムクイズ';

  @override
  String get quizCustomHint =>
      'シリーズ、プラットフォーム、年、問題の種類を選んでリンクを共有すると、全員が同じクイズに挑戦できます。';

  @override
  String get quizCreate => 'クイズを作成';

  @override
  String get quizAnother => '引き直す';

  @override
  String get quizEditCriteria => '条件を変更';

  @override
  String get quizWholeCatalogue => 'カタログ全体';

  @override
  String get quizPodiumOnly => '入賞曲のみ';

  @override
  String get quizAnyPlatform => '未選択 = すべてのプラットフォーム';

  @override
  String get quizFSeries => 'シリーズ';

  @override
  String get quizFSeriesHint => '何も選ばない = カタログ全体。';

  @override
  String get quizFPlatform => 'プラットフォーム';

  @override
  String get quizFYears => '年';

  @override
  String get quizFPodium => 'コンペティション';

  @override
  String get quizFKinds => '問題';

  @override
  String get quizFLength => '長さ';

  @override
  String get quizKindNameAlbum => 'ゲームまたはアルバム';

  @override
  String get quizKindNameArtist => '作曲者';

  @override
  String get quizKindNameTitle => '曲名';

  @override
  String get quizKindNameProduction => 'デモ';

  @override
  String quizNClips(int count) {
    return '$count 問';
  }

  @override
  String get quizFCollections => 'またはコレクションを個別に選ぶ';

  @override
  String get quizPickArtists => 'アーティスト';

  @override
  String get quizPickAlbums => 'ゲーム / アルバム';

  @override
  String get quizPickGroups => 'グループ';

  @override
  String get quizPickParties => 'パーティー';

  @override
  String get quizPickChips => '音源チップ';

  @override
  String get quizPickPublishers => 'パブリッシャー';

  @override
  String get quizPickGenres => 'ゲームジャンル';

  @override
  String get quizPickSearch => '検索…(Enter ですべて追加)';

  @override
  String quizPickAdded(int count) {
    return '追加: $count';
  }

  @override
  String quizPickCapped(int max) {
    return '1リストの上限 $max に達しました';
  }

  @override
  String get quizPickNone => '見つかりませんでした';

  @override
  String get quizPickHint => '同じ一覧内：いずれか。一覧の間：すべてに一致。選んだアルバムはそのまま追加されます。';

  @override
  String get quizCounting => '集計中…';

  @override
  String quizPoolSize(int count) {
    return '$count 曲が一致：十分な数です。よく再生される曲から出題されます。';
  }

  @override
  String quizPoolThin(int count) {
    return '一致するのは $count 曲のみ：数が少ないため、同じクリップがよく出題されます。';
  }

  @override
  String quizTooNarrow(int count) {
    return '一致は $count 曲：クイズには足りません。';
  }

  @override
  String get quizTooMany => '組み合わせが多すぎます。一覧を短くしてください（最大 12 通り）。';

  @override
  String get quizSave => '保存';

  @override
  String get quizQuizName => 'クイズ名';

  @override
  String quizSavedAs(String name) {
    return '「$name」として保存しました';
  }

  @override
  String get quizSavedToast => 'クイズを保存しました';

  @override
  String get quizShareLink => 'リンクを共有';

  @override
  String get quizLinkCopied => 'リンクをコピーしました';

  @override
  String get quizMyQuizzes => 'マイクイズ';

  @override
  String get quizRemove => '削除';

  @override
  String get quizFSize => 'ダウンロードサイズ';

  @override
  String get quizFSizeHint =>
      'クリップ1つあたりの最大ダウンロード量（ファイルまたはゲームのアーカイブ）。これより重い曲は除外されます。';

  @override
  String quizSizeMax(int size) {
    return 'クリップ1つあたり最大 $size MB';
  }

  @override
  String get quizSizeNoLimit => '制限なし';

  @override
  String quizSizeConfirm(int count, String mb) {
    return 'このクイズは $count 個のクリップで $mb MB をダウンロードします。最初の問題の前にすべて読み込みます。';
  }

  @override
  String quizSizeUnknown(int count) {
    return '$count 個のクリップはサイズ不明です：読み込み時にわかります。';
  }

  @override
  String get quizMbUnit => 'MB';

  @override
  String get quizMakeTitle => 'イントロクイズを作成';

  @override
  String get searchCategoryMusicGenre => '音楽ジャンル';

  @override
  String get searchCategoryGameGenre => 'ゲームジャンル';

  @override
  String get songViewOnSite => '元のサイトで見る';

  @override
  String songAfterComposers(String names) {
    return '原曲：$names';
  }

  @override
  String get songListenOriginal => '原曲を聴く';

  @override
  String get songOriginalProduction => '元の作品';

  @override
  String get songOriginalSoundtrack => 'オリジナルサウンドトラック';

  @override
  String get albumInfo => 'アルバム情報';

  @override
  String get albumCreditArrangers => '編曲';

  @override
  String get albumCreditComposers => '作曲';

  @override
  String get albumCreditDirectors => 'ディレクター';

  @override
  String get albumCreditAssistantDirectors => 'アシスタントディレクター';

  @override
  String get albumCreditPerformers => '演奏';

  @override
  String get albumCreditArtwork => 'アートワーク';

  @override
  String get albumCreditLyrics => '作詞';

  @override
  String get albumCreditAudioEngineers => 'オーディオエンジニア';

  @override
  String songGuessedArtists(String names) {
    return '推定される作者: $names';
  }

  @override
  String get songGuessedArtistsNote =>
      'The Mod Archive がファイル名またはモジュール内のテキストから推定しました。';

  @override
  String modarchiveChartRank(int rank) {
    return 'The Mod Archive で $rank 位';
  }

  @override
  String modarchiveDownloads(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ダウンロード',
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
      other: 'お気に入り $countString',
    );
    return '$_temp0';
  }

  @override
  String modarchiveMemberRating(String rating) {
    return 'メンバー: $rating/10';
  }

  @override
  String modarchiveReviewerRating(String rating) {
    return 'レビュアー: $rating/10';
  }

  @override
  String modarchiveReviewCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'レビュー $countString 件',
    );
    return '$_temp0';
  }

  @override
  String get modarchiveFeatured => 'サイトチームのおすすめ';

  @override
  String modarchiveLicense(String license) {
    return 'ライセンス: $license';
  }

  @override
  String get quizCmpOpen => '自分の成績と比較';

  @override
  String get quizCmpTitle => '比較';

  @override
  String get quizCmpYou => 'あなた';

  @override
  String get quizCmpVs => '対';

  @override
  String get quizCmpNone => '未プレイ';

  @override
  String get quizCmpHidden => 'このプレイヤーは成績を公開していません。';

  @override
  String get quizCmpEmpty => 'この期間に比較できるものはありません。';

  @override
  String get quizCmpOnlyThem => '今日のシリーズをプレイすると、ここに自分の成績が表示されます。';

  @override
  String get quizCmpNeedPublic => '他のプレイヤーと比較するには、自分の成績を公開してください。';

  @override
  String get quizCmpPublicLabel => 'ブラインドテストの成績を公開する';

  @override
  String get quizCmpPublicHelp =>
      '他のプレイヤーが自分の成績と比較でき、あなたも相手と比較できます。オフにしても、プレイ結果はランキングに残ります。';

  @override
  String get quizCmpPoints => 'ポイント';

  @override
  String get quizCmpAccuracy => '正解数';

  @override
  String get quizCmpGames => 'プレイ回数';

  @override
  String get quizCmpSpeed => '平均回答時間';

  @override
  String get quizCmpBest => 'ベストスコア';

  @override
  String get quizCmpDuel => '直接対決';

  @override
  String get quizCmpDuelWins => '勝利数';

  @override
  String get quizCmpMetric => '指標';

  @override
  String get quizCmpSeconds => '秒';

  @override
  String get quizCmpMetricCumul => '累計ポイント';

  @override
  String get quizCmpMetricPoints => '1日のポイント';

  @override
  String get quizCmpMetricAccuracy => '正解率 (%)';

  @override
  String get quizCmpTabOverview => '概要';

  @override
  String get quizCmpTabSeries => 'シリーズ別';

  @override
  String get quizCmpTabKinds => '問題の種類別';

  @override
  String get quizCmpTabPlatforms => 'プラットフォーム別';

  @override
  String get quizCmpTabDays => '日別';

  @override
  String quizCmpDuelFoot(int games, int ties) {
    return '両者がプレイした回数: $games · 引き分け: $ties';
  }

  @override
  String get quizCmpSaveFailed => '設定を保存できませんでした。もう一度お試しください。';

  @override
  String get quizCmpToSetting => '設定を開く';

  @override
  String get iosDocumentsHint => '音楽は My Music フォルダに入れてください';

  @override
  String get artistNoCovers => 'カバーを除く';

  @override
  String get artistCovers => 'カバー';

  @override
  String get artistCoversOnly => 'カバーのみ';
}
