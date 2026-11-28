import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/viz_layout.dart';

const _modes = {'stereo', 'spectrum', 'voices', 'notes', 'piano', 'patterns', 'projectm'};

VizLayout _l(String s) => VizLayout.decode(s, _modes)!;

/// Invariants de toute disposition produite par les règles.
void _checkInvariants(VizLayout l) {
  expect(l.tiles, isNotEmpty);
  expect(l.tiles.length, lessThanOrEqualTo(4));
  expect(l.tiles.map((t) => t.mode).toSet().length, l.tiles.length,
      reason: 'un mode une seule fois: $l');
  var used = 0;
  for (final t in l.tiles) {
    final c = VizZone.cellsOf(t.zone);
    expect(used & c, 0, reason: 'chevauchement: $l');
    used |= c;
  }
  expect(used, 15, reason: 'aucun trou: $l');
}

void main() {
  test('la table de chevauchement est celle des quarts', () {
    expect(VizZone.overlaps(VizZone.left, VizZone.right), isFalse);
    expect(VizZone.overlaps(VizZone.top, VizZone.bottom), isFalse);
    expect(VizZone.overlaps(VizZone.left, VizZone.top), isTrue);
    expect(VizZone.overlaps(VizZone.left, VizZone.topLeft), isTrue);
    expect(VizZone.overlaps(VizZone.left, VizZone.topRight), isFalse);
    expect(VizZone.overlaps(VizZone.topLeft, VizZone.bottomRight), isFalse);
    for (var z = 0; z < VizZone.count; z++) {
      expect(VizZone.overlaps(VizZone.full, z), isTrue);
    }
  });

  test('ajouter sur une tuile pleine la réduit à la moitié restante', () {
    final l = VizLayout.single('stereo').place('spectrum', VizZone.right);
    expect(l.encode(), 'stereo:1,spectrum:2');
    _checkInvariants(l);
  });

  test('un quart posé sur une tuile pleine: le trou est repris', () {
    // Vue large: stéréo garde la moitié droite, le spectre reprend le bas
    // gauche resté vide (pas de quart isolé à côté d'un trou).
    final l = VizLayout.single('stereo').place('spectrum', VizZone.topLeft);
    expect(l.encode(), 'stereo:2,spectrum:1');
    // Vue haute: l'un sur l'autre.
    final p = VizLayout.single('stereo')
        .place('spectrum', VizZone.topLeft, wide: false);
    expect(p.encode(), 'stereo:3,spectrum:4');
    _checkInvariants(l);
    _checkInvariants(p);
  });

  test('glisser une moitié sur l\'autre les échange', () {
    final l = _l('stereo:1,spectrum:2').place('stereo', VizZone.right);
    expect(l.encode(), 'stereo:2,spectrum:1');
  });

  test('une moitié recouverte par un quart devient le quart restant', () {
    // Un mode NEUF arrive sur le haut gauche: la moitié gauche se réduit au
    // quart bas gauche, la droite ne bouge pas.
    final l = _l('stereo:1,spectrum:2').place('piano', VizZone.topLeft);
    expect(l.encode(), 'stereo:5,spectrum:2,piano:7');
    _checkInvariants(l);
  });

  test('une tuile déplacée sur une seule autre échange avec elle', () {
    // Le piano (bas droit) vient sur le haut gauche: la moitié gauche prend
    // la place quittée, puis le trou du bas gauche.
    final l = _l('stereo:1,spectrum:8,piano:6').place('piano', VizZone.topLeft);
    _checkInvariants(l);
    expect(l.tileOf('piano')!.zone, VizZone.topLeft);
    expect(l.tileOf('spectrum')!.zone, VizZone.topRight);
    expect(l.tileOf('stereo')!.zone, VizZone.bottom);
  });

  test('quatre quarts, puis un cinquième mode remplace celui qu\'il recouvre',
      () {
    final four = _l('stereo:7,spectrum:8,piano:5,notes:6');
    final l = four.place('patterns', VizZone.topLeft);
    _checkInvariants(l);
    expect(l.tiles.length, 4);
    expect(l.tileOf('stereo'), isNull);
    expect(l.tileOf('patterns')!.zone, VizZone.topLeft);
  });

  test('un mode plein écran chasse tout le monde', () {
    final l = _l('stereo:7,spectrum:8,piano:5,notes:6')
        .place('projectm', VizZone.full);
    expect(l.encode(), 'projectm:0');
  });

  test('retirer: les autres s\'agrandissent, la dernière ne se retire pas', () {
    final l = _l('stereo:1,spectrum:8,piano:6').remove('stereo');
    _checkInvariants(l);
    expect(l.tileOf('spectrum')!.zone, VizZone.top);
    expect(l.tileOf('piano')!.zone, VizZone.bottom);
    final one = VizLayout.single('stereo');
    expect(one.remove('stereo'), same(one));
  });

  test('la tuile active reste en tête après un déplacement', () {
    final l = _l('stereo:1,spectrum:2').place('spectrum', VizZone.top);
    expect(l.tiles.first.mode, 'stereo');
    expect(_l('stereo:1,spectrum:2').activate('spectrum').encode(),
        'spectrum:2,stereo:1');
  });

  test('toute suite de gestes garde les invariants', () {
    final modes = _modes.toList();
    var l = VizLayout.single('stereo');
    var seed = 12345;
    int next(int n) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      return seed % n;
    }
    for (var i = 0; i < 5000; i++) {
      final wide = next(2) == 0;
      if (next(5) == 0) {
        l = l.remove(modes[next(modes.length)], wide: wide);
      } else {
        l = l.place(modes[next(modes.length)], next(VizZone.count), wide: wide);
      }
      _checkInvariants(l);
    }
  });

  test('rectangles: le pixel impair va à droite et en bas', () {
    expect(VizLayout.rectOf(VizZone.full, 101, 51), (x: 0, y: 0, w: 101, h: 51));
    expect(VizLayout.rectOf(VizZone.left, 101, 51), (x: 0, y: 0, w: 50, h: 51));
    expect(VizLayout.rectOf(VizZone.right, 101, 51), (x: 50, y: 0, w: 51, h: 51));
    expect(VizLayout.rectOf(VizZone.top, 101, 51), (x: 0, y: 0, w: 101, h: 25));
    expect(VizLayout.rectOf(VizZone.bottom, 101, 51), (x: 0, y: 25, w: 101, h: 26));
    expect(VizLayout.rectOf(VizZone.bottomRight, 101, 51),
        (x: 50, y: 25, w: 51, h: 26));
    expect(VizLayout.rectOf(VizZone.topLeft, 101, 51), (x: 0, y: 0, w: 50, h: 25));
  });

  test('zone la plus proche et tuile sous le doigt', () {
    expect(VizLayout.nearestZone(0.5, 0.5), VizZone.full);
    expect(VizLayout.nearestZone(0.1, 0.5), VizZone.left);
    expect(VizLayout.nearestZone(0.9, 0.9), VizZone.bottomRight);
    expect(VizLayout.nearestZone(0.5, 0.05), VizZone.top);
    final l = _l('stereo:1,spectrum:8,piano:6');
    expect(l.tileAt(0.2, 0.9)!.mode, 'stereo');
    expect(l.tileAt(0.8, 0.2)!.mode, 'spectrum');
    expect(l.tileAt(0.8, 0.8)!.mode, 'piano');
  });

  test('chaînes invalides', () {
    expect(VizLayout.decode(null, _modes), isNull);
    expect(VizLayout.decode('', _modes), isNull);
    expect(VizLayout.decode('stereo', _modes), isNull);
    expect(VizLayout.decode('stereo:9', _modes), isNull);
    expect(VizLayout.decode('inconnu:0', _modes), isNull);
    expect(VizLayout.decode('stereo:1,stereo:2', _modes), isNull);
    expect(VizLayout.decode('stereo:1,spectrum:7', _modes), isNull,
        reason: 'chevauchement');
    expect(VizLayout.decode('stereo:1, spectrum:2', _modes)!.encode(),
        'stereo:1,spectrum:2');
  });
}
