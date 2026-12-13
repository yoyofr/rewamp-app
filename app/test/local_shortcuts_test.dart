// Linking a folder that sits INSIDE an already linked folder must not make a
// second root: the same file would get two identities (two hearts, two search
// hits). It becomes a shortcut to that sub-folder instead — and linking the
// PARENT of existing roots turns them into its shortcuts.
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:rewamp/local_roots.dart';

void main() {
  for (final (name, c, dl) in [
    ('posix', p.posix, '/home/u/Downloads'),
    ('windows', p.windows, r'C:\Users\u\Downloads'),
  ]) {
    group('planLink ($name)', () {
      final roots = [('r1', dl)];

      test('the root itself: nothing to do', () {
        final plan = planLink(dl, roots, ctx: c);
        expect(plan.kind, LinkPlanKind.same);
        expect(plan.rootId, 'r1');
      });

      test('a folder inside a root: a shortcut, relative and portable', () {
        final plan =
            planLink(c.join(dl, 'rips', 'joshw_samples'), roots, ctx: c);
        expect(plan.kind, LinkPlanKind.inside);
        expect(plan.rootId, 'r1');
        expect(plan.relDir, 'rips/joshw_samples/');
      });

      test('a sibling with a common name prefix is a new root', () {
        final plan = planLink('${dl}2', roots, ctx: c);
        expect(plan.kind, LinkPlanKind.fresh);
        expect(plan.children, isEmpty);
      });

      test('the parent of existing roots absorbs them, and only them', () {
        final plan = planLink(c.dirname(dl), [
          ('r1', dl),
          ('r2', c.join(dl, 'deep', 'er')),
          ('r3', c.join(c.dirname(c.dirname(dl)), 'elsewhere')),
        ], ctx: c);
        expect(plan.kind, LinkPlanKind.fresh);
        expect(plan.children, [
          ('r1', 'Downloads/'),
          ('r2', 'Downloads/deep/er/'),
        ]);
      });
    });
  }

  group('LocalShortcut', () {
    test('round trip', () {
      const s = LocalShortcut(rootId: 'r1', relDir: 'a/b/', label: 'b');
      final back = LocalShortcut.fromJson(s.toJson())!;
      expect((back.rootId, back.relDir, back.label), ('r1', 'a/b/', 'b'));
    });
    test('a missing slash or label is repaired, a broken entry is dropped', () {
      final s = LocalShortcut.fromJson({'root': 'r1', 'rel': 'a/b'})!;
      expect((s.relDir, s.label), ('a/b/', 'b'));
      expect(LocalShortcut.fromJson({'root': 'r1'}), isNull);
      expect(LocalShortcut.fromJson({'rel': 'a/'}), isNull);
    });
  });
}
