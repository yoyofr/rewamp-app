// Old extractions of linked-folder archives lived in
// `<cache>/local_archives/<stem>_<size>/`. The migration must find, from that
// folder name alone, the one linked archive it came from — and refuse to
// guess when two fit.
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:rewamp/linked_archive_migration.dart';
import 'package:rewamp/local_roots.dart';
import 'package:rewamp/rewamp_db.dart';

void main() {
  test('the extraction folder of a stored path', () {
    for (final (c, base, path, dir) in [
      (p.posix, '/c/local_archives', '/c/local_archives/Zelda_12/sub/a.spc',
          '/c/local_archives/Zelda_12'),
      (p.windows, r'C:\c\local_archives',
          r'C:\c\local_archives\Zelda_12\a.spc', r'C:\c\local_archives\Zelda_12'),
    ]) {
      expect(oldExtractionDirOf(path, base, ctx: c), dir);
      expect(oldExtractionDirOf(c.join(c.dirname(base), 'x.mod'), base, ctx: c),
          isNull);
    }
  });

  test('the key gives back stem and size; the LAST underscore splits', () {
    expect(parseOldExtractionKey('Zelda (NDS)_123456'), ('Zelda (NDS)', 123456));
    expect(parseOldExtractionKey('a_b_c_7'), ('a_b_c', 7));
    expect(parseOldExtractionKey('nounderscore'), isNull);
    expect(parseOldExtractionKey('name_notanumber'), isNull);
  });

  test('the key written then is the key recomputed now', () {
    // Characters the cache key sanitises must round-trip through the helper.
    expect(RewampDb.localArchiveCacheKey('Zelda: Spirit?.zip', 42),
        'Zelda_ Spirit__42');
  });

  group('the one archive a folder came from', () {
    const e = LinkedEntry.new;
    test('same stem and size, an archive: found', () {
      final hit = uniqueArchiveFor('Zelda_42', [
        e('r1', 'Games/Zelda.zip', size: 42),
        e('r1', 'Games/Other.zip', size: 42),
        e('r1', 'Games/Zelda.mod', size: 42), // not an archive
      ]);
      expect(hit?.relPath, 'Games/Zelda.zip');
    });
    test('two archives fit: no guess', () {
      expect(
          uniqueArchiveFor('Zelda_42', [
            e('r1', 'A/Zelda.zip', size: 42),
            e('r2', 'B/Zelda.7z', size: 42),
          ]),
          isNull);
    });
    test('none fits', () {
      expect(uniqueArchiveFor('Zelda_42', [e('r1', 'Zelda.zip', size: 43)]),
          isNull);
      expect(uniqueArchiveFor('Zelda_42', const []), isNull);
    });
  });
}
