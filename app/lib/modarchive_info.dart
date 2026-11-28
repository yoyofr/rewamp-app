// The Mod Archive's data, as the client shows it (server: `get_artist_details
// .modarchive`, `modarchive_modules`, `artists[].guessed`).
//
// Three rules from the server contract, each easy to break by accident:
//  - a figure the server sends as null is shown as NOTHING — never « 0 »
//    (outside its top 200 an artist has no figures, and most modules have no
//    rating);
//  - a module rating only means something when its `_total` is above 0;
//  - wherever their data is shown, The Mod Archive is CREDITED with a link,
//    and only their page is opened from here: everything else goes through our
//    API (no ModArchive key in the client).
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:url_launcher/url_launcher.dart';

import 'l10n.dart';
import 'rewamp_db.dart' show ArtistModArchive, ModArchiveModule, RewampDb;

const String kModArchiveName = 'The Mod Archive';
const String kModArchiveHome = 'https://modarchive.org/';

String _rating(BuildContext context, double v) => NumberFormat.decimalPatternDigits(
        locale: Localizations.localeOf(context).toLanguageTag(), decimalDigits: 1)
    .format(v);

Future<void> _open(String url) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {/* nothing to open with: the credit text stays */}
}

/// The credit: « The Mod Archive » as a link (the given page, or the site).
class ModArchiveCredit extends StatelessWidget {
  final String? url;
  const ModArchiveCredit({super.key, this.url});

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            visualDensity: VisualDensity.compact,
          ),
          icon: const Icon(Icons.open_in_new, size: 16),
          label: const Text(kModArchiveName),
          onPressed: () => _open(url ?? kModArchiveHome),
        ),
      );
}

/// The artist's chart rank, or null outside the chart — for the header line.
String? modArchiveRankLabel(BuildContext context, ArtistModArchive? m) {
  final r = m?.chartPosition;
  return r == null ? null : context.l10n.modarchiveChartRank(r);
}

/// The artist's figures (only those the server knows) and the link.
class ModArchiveArtistInfo extends StatelessWidget {
  final ArtistModArchive info;
  final TextStyle? style;
  const ModArchiveArtistInfo({super.key, required this.info, this.style});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bits = <String>[
      if (modArchiveRankLabel(context, info) case final r?) r,
      if (info.modules case final n?) l10n.artistModules(n),
      if (info.downloads case final n?) l10n.modarchiveDownloads(n),
      if (info.memberRating case final v?)
        l10n.modarchiveMemberRating(_rating(context, v)),
      if (info.reviewerRating case final v?)
        l10n.modarchiveReviewerRating(_rating(context, v)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (bits.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text('$kModArchiveName: ${bits.join('  ·  ')}', style: style),
          ),
        ModArchiveCredit(url: info.url),
      ],
    );
  }
}

/// A module's record: downloads, favourites, ratings, featured, licence —
/// fetched by md5 when the widget is built for a new one. Renders nothing when
/// the file has no record (most files of the catalogue).
class ModArchiveModuleInfo extends StatefulWidget {
  final String md5;
  final TextStyle? style;
  const ModArchiveModuleInfo({super.key, required this.md5, this.style});

  @override
  State<ModArchiveModuleInfo> createState() => _ModArchiveModuleInfoState();
}

class _ModArchiveModuleInfoState extends State<ModArchiveModuleInfo> {
  static final Map<String, ModArchiveModule?> _cache = {};
  ModArchiveModule? _m;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(ModArchiveModuleInfo old) {
    super.didUpdateWidget(old);
    if (old.md5 != widget.md5) {
      _m = null;
      _load();
    }
  }

  Future<void> _load() async {
    final md5 = widget.md5;
    if (_cache.containsKey(md5)) {
      _m = _cache[md5];
      return;
    }
    final m = await RewampDb.getModArchiveModule(md5);
    _cache[md5] = m;
    if (mounted && widget.md5 == md5) setState(() => _m = m);
  }

  @override
  Widget build(BuildContext context) {
    final m = _m;
    if (m == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final bits = <String>[
      if (m.hits case final n?) l10n.modarchiveDownloads(n),
      if (m.favoured case final n? when n > 0) l10n.modarchiveFavoured(n),
      if (m.commentRating case final v? when m.commentTotal > 0)
        '${l10n.modarchiveMemberRating(_rating(context, v))} '
            '(${l10n.modarchiveReviewCount(m.commentTotal)})',
      if (m.reviewRating case final v? when m.reviewTotal > 0)
        l10n.modarchiveReviewerRating(_rating(context, v)),
      if (m.featured) l10n.modarchiveFeatured,
      if (m.license case final lic?) l10n.modarchiveLicense(lic),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final b in bits) Text(b, style: widget.style),
        ModArchiveCredit(url: m.url),
      ],
    );
  }
}
