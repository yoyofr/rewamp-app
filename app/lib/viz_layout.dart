/// Disposition des visualiseurs: plusieurs visualiseurs dans la même vue
/// (docs/viz_layout_plan.md). Modèle et règles PURES — aucun import Flutter,
/// tout se teste sans moteur (`test/viz_layout_test.dart`).
///
/// Une disposition = 1 à 4 tuiles `{mode, zone}`. Les zones sont celles de
/// Modizer, numéros gardés:
///
/// ```
///   7 4 8      0 plein
///   1 0 2      1/2 gauche/droite, 3/4 bas/haut
///   5 3 6      5-8 quarts
/// ```
///
/// Invariants, tenus par [VizLayout.place] / [VizLayout.remove]:
/// deux tuiles ne se chevauchent jamais, un mode n'apparaît qu'une fois, et
/// aucune tuile ne reste petite à côté d'un trou qu'elle pourrait prendre.
library;

/// Zones nommées (les numéros voyagent jusqu'au moteur: `rewamp_viz_set_layout`).
abstract final class VizZone {
  static const full = 0;
  static const left = 1;
  static const right = 2;
  static const bottom = 3;
  static const top = 4;
  static const bottomLeft = 5;
  static const bottomRight = 6;
  static const topLeft = 7;
  static const topRight = 8;

  static const count = 9;

  // Une zone = un ensemble de QUARTS (haut-gauche 1, haut-droit 2,
  // bas-gauche 4, bas-droit 8). Tout le reste s'en déduit.
  static const _cells = <int>[15, 5, 10, 12, 3, 4, 8, 1, 2];

  static bool isValid(int zone) => zone >= 0 && zone < count;

  static int cellsOf(int zone) => _cells[zone];

  /// La zone qui couvre exactement ces quarts, ou null (trois quarts, une
  /// diagonale, rien).
  static int? ofCells(int cells) {
    final i = _cells.indexOf(cells);
    return i < 0 ? null : i;
  }

  static bool overlaps(int a, int b) => (_cells[a] & _cells[b]) != 0;

  static bool isQuarter(int zone) => zone >= bottomLeft;
  static bool isHalf(int zone) => zone >= left && zone <= top;
}

/// Une tuile: un visualiseur ([mode] = `VizEffect.name`) dans une zone.
class VizTile {
  final String mode;
  final int zone;
  const VizTile(this.mode, this.zone);

  VizTile inZone(int z) => VizTile(mode, z);

  @override
  bool operator ==(Object other) =>
      other is VizTile && other.mode == mode && other.zone == zone;

  @override
  int get hashCode => Object.hash(mode, zone);

  @override
  String toString() => '$mode:$zone';
}

/// Rectangle d'une zone en pixels, origine en haut à gauche.
typedef VizRect = ({int x, int y, int w, int h});

class VizLayout {
  /// Ordre = ordre de dessin; la première est la tuile ACTIVE.
  final List<VizTile> tiles;

  const VizLayout._(this.tiles);

  /// Une seule tuile plein écran: la disposition de qui n'y a jamais touché.
  factory VizLayout.single(String mode) =>
      VizLayout._(List.unmodifiable([VizTile(mode, VizZone.full)]));

  /// Construit depuis des tuiles déjà valides; null si elles ne le sont pas
  /// (zone inconnue, mode en double, chevauchement, vide).
  static VizLayout? of(List<VizTile> tiles) {
    if (tiles.isEmpty || tiles.length > 4) return null;
    final seen = <String>{};
    var used = 0;
    for (final t in tiles) {
      if (!VizZone.isValid(t.zone) || !seen.add(t.mode)) return null;
      final c = VizZone.cellsOf(t.zone);
      if (used & c != 0) return null;
      used |= c;
    }
    return VizLayout._(List.unmodifiable(tiles));
  }

  bool get isSingle => tiles.length == 1;

  VizTile? tileOf(String mode) {
    for (final t in tiles) {
      if (t.mode == mode) return t;
    }
    return null;
  }

  /// La tuile qui couvre ce point (fractions 0..1 de la vue, origine en haut
  /// à gauche), ou null s'il tombe dans un trou.
  VizTile? tileAt(double fx, double fy) {
    final cell = (fx < 0.5 ? 1 : 2) << (fy < 0.5 ? 0 : 2);
    for (final t in tiles) {
      if (VizZone.cellsOf(t.zone) & cell != 0) return t;
    }
    return null;
  }

  // ── Règles ───────────────────────────────────────────────────────────────

  /// Pose [mode] en [zone] (déplacement s'il y est déjà, ajout sinon).
  ///
  /// Une tuile que la zone chevauche est, dans cet ordre:
  ///  1. ÉCHANGÉE — elle prend la zone que [mode] quitte — si elle est seule à
  ///     chevaucher et que cette zone est libre pour elle;
  ///  2. RÉDUITE à ce qui reste de sa zone (une moitié gauche recouverte par
  ///     un quart haut-gauche devient quart bas-gauche);
  ///  3. retirée, s'il ne lui reste rien.
  /// Puis les trous sont repris ([_grow]). [wide] = la vue est plus large que
  /// haute: à choix égal on préfère alors des tuiles côte à côte.
  VizLayout place(String mode, int zone, {bool wide = true}) {
    if (!VizZone.isValid(zone)) return this;
    final from = tileOf(mode)?.zone;
    if (from == zone) return this;

    final others = [for (final t in tiles) if (t.mode != mode) t];
    final target = VizZone.cellsOf(zone);
    final hit = [for (final t in others) if (VizZone.overlaps(t.zone, zone)) t];

    final kept = <VizTile>[];
    if (hit.length == 1 && from != null && !VizZone.overlaps(from, zone)) {
      // Échange: la zone quittée est libre par construction (elle était à
      // [mode]) et ne touche pas la zone visée.
      for (final t in others) {
        kept.add(identical(t, hit.first) ? t.inZone(from) : t);
      }
    } else {
      for (final t in others) {
        if (!hit.contains(t)) {
          kept.add(t);
          continue;
        }
        final rest = _largestZoneIn(VizZone.cellsOf(t.zone) & ~target, wide);
        if (rest != null) kept.add(t.inZone(rest));
      }
    }
    // La tuile posée en DERNIER: les autres reprennent les trous avant elle,
    // elle garde la taille qu'on vient de lui donner si quelqu'un d'autre peut
    // combler.
    final grown = _grow([...kept, VizTile(mode, zone)], wide);
    // …mais elle reste en tête si elle y était (tuile active), sinon à sa
    // place d'origine ou en fin.
    return VizLayout._(List.unmodifiable(_reorder(grown, tiles, mode)));
  }

  /// Retire [mode]; les autres reprennent sa place. La dernière tuile ne se
  /// retire pas.
  VizLayout remove(String mode, {bool wide = true}) {
    if (tiles.length <= 1 || tileOf(mode) == null) return this;
    final rest = [for (final t in tiles) if (t.mode != mode) t];
    return VizLayout._(List.unmodifiable(_grow(rest, wide)));
  }

  /// Passe [mode] en tête (tuile active) sans rien déplacer.
  VizLayout activate(String mode) {
    final t = tileOf(mode);
    if (t == null || identical(tiles.first, t)) return this;
    return VizLayout._(List.unmodifiable(
        [t, for (final o in tiles) if (!identical(o, t)) o]));
  }

  static List<VizTile> _reorder(
      List<VizTile> grown, List<VizTile> before, String placed) {
    final byMode = {for (final t in grown) t.mode: t};
    final out = <VizTile>[
      for (final t in before)
        if (byMode.containsKey(t.mode)) byMode.remove(t.mode)!,
    ];
    out.addAll(byMode.values); // le mode ajouté, s'il est neuf
    return out;
  }

  /// La plus grande zone contenue dans ces quarts, ou null.
  static int? _largestZoneIn(int cells, bool wide) {
    if (cells == 0) return null;
    for (final z in _bySize(wide)) {
      final c = VizZone.cellsOf(z);
      if (c & ~cells == 0) return z;
    }
    return null;
  }

  // Du plus grand au plus petit; à taille égale, côte à côte d'abord si la
  // vue est large, l'un sur l'autre sinon.
  static List<int> _bySize(bool wide) => wide
      ? const [0, 1, 2, 4, 3, 7, 8, 5, 6]
      : const [0, 4, 3, 1, 2, 7, 8, 5, 6];

  /// Chaque tuile s'agrandit tant qu'elle ne chevauche rien (quart → moitié →
  /// plein), dans l'ordre de la liste, jusqu'à ce que plus rien ne bouge.
  static List<VizTile> _grow(List<VizTile> tiles, bool wide) {
    final out = [...tiles];
    var changed = true;
    while (changed) {
      changed = false;
      for (var i = 0; i < out.length; i++) {
        final mine = VizZone.cellsOf(out[i].zone);
        var used = 0;
        for (var j = 0; j < out.length; j++) {
          if (j != i) used |= VizZone.cellsOf(out[j].zone);
        }
        for (final z in _bySize(wide)) {
          final c = VizZone.cellsOf(z);
          if (c == mine) break; // plus rien de plus grand
          if (c & mine == mine && c & used == 0) {
            out[i] = out[i].inZone(z);
            changed = true;
            break;
          }
        }
      }
    }
    return out;
  }

  // ── Géométrie ────────────────────────────────────────────────────────────

  /// Rectangle de [zone] dans une vue de [w]×[h] pixels. Moitiés à `w ~/ 2`,
  /// `h ~/ 2`: le pixel impair va à la tuile de droite / du bas — la MÊME
  /// règle que `layout_zone_rect` côté moteur.
  static VizRect rectOf(int zone, int w, int h) {
    final c = VizZone.cellsOf(zone);
    final hw = w ~/ 2, hh = h ~/ 2;
    final hasLeft = c & 5 != 0, hasRight = c & 10 != 0;
    final hasTop = c & 3 != 0, hasBottom = c & 12 != 0;
    final x = hasLeft ? 0 : hw;
    final y = hasTop ? 0 : hh;
    final right = hasRight ? w : hw;
    final bottom = hasBottom ? h : hh;
    return (x: x, y: y, w: right - x, h: bottom - y);
  }

  /// La zone dont le CENTRE est le plus proche du point (fractions 0..1):
  /// règle de Modizer pour choisir la cible d'un glisser.
  static int nearestZone(double fx, double fy) {
    const centres = <(double, double)>[
      (0.5, 0.5), (0.25, 0.5), (0.75, 0.5), (0.5, 0.75), (0.5, 0.25),
      (0.25, 0.75), (0.75, 0.75), (0.25, 0.25), (0.75, 0.25),
    ];
    var best = 0;
    var bestD = double.infinity;
    for (var z = 0; z < centres.length; z++) {
      final dx = fx - centres[z].$1, dy = fy - centres[z].$2;
      final d = dx * dx + dy * dy;
      if (d < bestD) {
        bestD = d;
        best = z;
      }
    }
    return best;
  }

  // ── Persistance ──────────────────────────────────────────────────────────

  /// `mode:zone,mode:zone` — la première est la tuile active.
  String encode() => tiles.join(',');

  /// Null si la chaîne n'est pas une disposition valide ([knownModes] = les
  /// noms acceptés): l'appelant retombe sur [VizLayout.single].
  static VizLayout? decode(String? s, Set<String> knownModes) {
    if (s == null || s.trim().isEmpty) return null;
    final tiles = <VizTile>[];
    for (final part in s.split(',')) {
      final kv = part.trim().split(':');
      if (kv.length != 2) return null;
      final zone = int.tryParse(kv[1]);
      if (zone == null || !knownModes.contains(kv[0])) return null;
      tiles.add(VizTile(kv[0], zone));
    }
    return of(tiles);
  }

  @override
  bool operator ==(Object other) =>
      other is VizLayout &&
      other.tiles.length == tiles.length &&
      [for (var i = 0; i < tiles.length; i++) tiles[i] == other.tiles[i]]
          .every((e) => e);

  @override
  int get hashCode => Object.hashAll(tiles);

  @override
  String toString() => encode();
}
