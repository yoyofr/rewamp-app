// Two devices edited the same playlist between two syncs.
//
// The push used to settle it by sending the local list over the account's:
// whatever the other device had done was gone. The lists are now merged
// against the one both devices last agreed on, so an addition and a removal
// made on either side both survive.
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/local_db.dart';
import 'package:rewamp/playlist_sync.dart';
import 'package:rewamp/rewamp_db.dart';

List<String> merge(List<String>? base, List<String> local, List<String> remote) {
  final plan =
      PlaylistSync.mergeEntryKeys(base: base, local: local, remote: remote);
  return [for (final s in plan) s.remote ? remote[s.index] : local[s.index]];
}

void main() {
  group('three-way merge', () {
    test('an addition on each side: both are kept', () {
      expect(merge(['a', 'b'], ['a', 'b', 'x'], ['a', 'b', 'y']),
          ['a', 'b', 'x', 'y']);
    });

    test('removed there, untouched here: it goes', () {
      expect(merge(['a', 'b', 'c'], ['a', 'b', 'c', 'x'], ['a', 'c']),
          ['a', 'c', 'x']);
    });

    test('removed here, still there: it stays removed', () {
      expect(merge(['a', 'b', 'c'], ['a', 'c'], ['a', 'b', 'c', 'y']),
          ['a', 'c', 'y']);
    });

    test('an entry added there lands after the one that preceded it', () {
      expect(merge(['a', 'b', 'c'], ['a', 'b', 'c', 'x'], ['a', 'y', 'b', 'c']),
          ['a', 'y', 'b', 'c', 'x']);
    });

    test('added at the top there, nothing before it: top', () {
      expect(merge(['a', 'b'], ['b', 'a'], ['y', 'a', 'b']), ['y', 'b', 'a']);
    });

    test('reordered here: the local order wins', () {
      expect(merge(['a', 'b', 'c'], ['c', 'b', 'a'], ['a', 'b', 'c', 'y']),
          ['c', 'y', 'b', 'a']);
    });

    test('reordered there only: their order, our addition kept', () {
      expect(merge(['a', 'b', 'c'], ['a', 'b', 'c', 'x'], ['c', 'b', 'a']),
          ['c', 'x', 'b', 'a']);
    });

    test('duplicates are distinct entries', () {
      // Base holds A twice; the other device removed one of them.
      expect(merge(['a', 'b', 'a'], ['a', 'b', 'a', 'x'], ['a', 'b']),
          ['a', 'b', 'x']);
      // A second copy added here survives a remote edit.
      expect(merge(['a', 'b'], ['a', 'b', 'a'], ['a', 'b', 'y']),
          ['a', 'b', 'a', 'y']);
    });

    test('the same addition on both sides is not doubled', () {
      expect(merge(['a'], ['a', 'x'], ['a', 'x']), ['a', 'x']);
    });

    test('no recorded base: nothing is dropped', () {
      // A removal cannot be told from an addition, so both lists are kept.
      expect(merge(null, ['a', 'c', 'x'], ['a', 'b', 'c']),
          ['a', 'b', 'c', 'x']);
    });

    test('merging again with the same inputs changes nothing', () {
      final base = ['a', 'b', 'c'];
      final remote = ['a', 'c', 'y'];
      final once = merge(base, ['a', 'b', 'c', 'x'], remote);
      expect(merge(base, once, remote), once);
    });

    test('nothing moved there: the local list comes back as it is', () {
      final plan = PlaylistSync.mergeEntryKeys(
          base: ['a', 'b'], local: ['b', 'x'], remote: ['a', 'b']);
      expect([for (final s in plan) (s.remote, s.index)],
          [(false, 0), (false, 1)]);
    });
  });

  group('one track, several spellings', () {
    // Measured on one account: the device that added the entry decides how it
    // is written, and a merge comparing the spellings doubled the entries.
    const album = '73692bd0-9d27-5ca2-a9ec-06f457bb6d56';
    List<String> keys(List<String> raws, [Set<String> archives = const {}]) =>
        PlaylistSync.comparableKeys(raws, archives);

    test('a member of an archive album: bare id or id#rank', () {
      final here = PlaylistSync.rawIdentity(album, 'CA013R_00001066.txtp', 0);
      final there =
          PlaylistSync.rawIdentity('$album#1', 'x/CA013R_00001066.txtp', 1);
      const archives = {'ca013r_00001066.txtp'};
      expect(keys([here], archives), keys([there], archives));
    });

    test('a member of an RSN: its id, or none', () {
      final here = PlaylistSync.rawIdentity(
          '542b80f0-43ce-5174-8973-c156fe85590c#5', 'Chrono Trigger.rsn', 5);
      final there = PlaylistSync.rawIdentity(null, 'Chrono Trigger.rsn', 5);
      expect(keys([here]), keys([there]));
    });

    test('two subsongs of one file stay two entries', () {
      const sid = '0bef28fb-974e-576f-be15-1e7bc23f1c97';
      final a = PlaylistSync.rawIdentity(sid, 'Yie_Ar_Kung_Fu.sid', 18);
      final b = PlaylistSync.rawIdentity(sid, 'Yie_Ar_Kung_Fu.sid', 0);
      expect(keys([a]), isNot(keys([b])));
    });

    test('two files of one archive album stay two entries', () {
      const id = '1e73e68a-c63f-5dad-a4ef-0a3defda614d';
      final a = PlaylistSync.rawIdentity(id, '116 Harvest.spc', 0);
      final b = PlaylistSync.rawIdentity(id, '124 Nostalgia.spc', 0);
      const archives = {'116 harvest.spc', '124 nostalgia.spc'};
      expect(keys([a], archives), isNot(keys([b], archives)));
    });

    test('no name: the id and the subsong', () {
      final a = PlaylistSync.rawIdentity(album, null, 2);
      final b = PlaylistSync.rawIdentity(album, '', 3);
      expect(keys([a]), isNot(keys([b])));
      expect(keys([a]), keys([PlaylistSync.rawIdentity('$album#9', null, 2)]));
    });

    test('a subsong with its file name, or without', () {
      const mod = '7b9df3ff-0000-5000-8000-000000000000';
      final named = PlaylistSync.rawIdentity(mod, 'mdat.monkey island', 4);
      final bare = PlaylistSync.rawIdentity(mod, null, 4);
      final all = [named, bare];
      expect(PlaylistSync.comparableKeys([bare], const {}, universe: all),
          PlaylistSync.comparableKeys([named], const {}, universe: all));
      // Another subsong of the same file does not borrow that name.
      final other = PlaylistSync.rawIdentity(mod, null, 5);
      expect(
          PlaylistSync.comparableKeys([other], const {}, universe: all),
          isNot(PlaylistSync.comparableKeys([named], const {}, universe: all)));
    });

    test('an entry that is never sent keeps a key of its own', () {
      expect(keys(['L:12']), ['L:12']);
    });
  });

  group('an entry with no file name', () {
    const song = '05fa3d70-5477-5551-a898-59e9c59f4516';

    test('with a rank in its id, the subsong travels', () {
      final pl = PlaylistSync.payloadOf(
          const PlaylistEntry(rowId: 1, songId: '$song#4'));
      expect(pl!.songId, song);
      expect(pl.extRef, isNotNull);
      expect(pl.extRef!.subsongIdx, 4);
      expect(pl.extRef!.toJson()['file_name'], '');
    });

    test('with a subsong index, the subsong travels', () {
      final pl = PlaylistSync.payloadOf(
          const PlaylistEntry(rowId: 1, songId: song, subsongIdx: 7));
      expect(pl!.extRef!.subsongIdx, 7);
    });

    test('with neither, it stays a bare id', () {
      final pl =
          PlaylistSync.payloadOf(const PlaylistEntry(rowId: 1, songId: song));
      expect(pl!.songId, song);
      expect(pl.extRef, isNull);
    });
  });

  group('the refusal of a bare entry', () {
    test('names its song', () {
      expect(
          PlaylistSync.refusedBareSong(const RewampRpcException(
              '23514',
              'playlist entry on multi-track song '
                  '05FA3D70-5477-5551-a898-59e9c59f4516 needs an ext_ref',
              400)),
          '05fa3d70-5477-5551-a898-59e9c59f4516');
    });

    test('any other 23514 is not one', () {
      expect(
          PlaylistSync.refusedBareSong(
              const RewampRpcException('23514', 'ext_ref too large', 400)),
          isNull);
      expect(PlaylistSync.refusedBareSong(StateError('x')), isNull);
    });
  });
}
