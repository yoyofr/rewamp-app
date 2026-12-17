import 'dart:math';

import 'package:flutter/widgets.dart';

import 'rewamp_db.dart' show SearchResult, OnPlayAlbum;

/// Radio d'une LISTE: le bouton 📻 d'un écran (portée d'une collection, d'un
/// artiste, de facettes de recherche, d'un podium…) tire au hasard DANS cette
/// portée, côté serveur.
///
/// Elle tirait UNE page de 50 et la jouait comme un album: arrivée au 50e
/// morceau, la file était finie et la radio s'arrêtait (retour auteur du
/// 2026-11-01). Une radio ne finit pas, et ne déroule pas non plus 50
/// morceaux dans la file: AppShell tient une FENÊTRE glissante (3 devant, 8
/// derrière, comme la radio de l'accueil) nourrie par un tampon que la
/// station recharge lot par lot à la MÊME source, sans sortir de la portée.
///
/// La source est une page `(graine, décalage, taille)` du tri `random`: une
/// graine FIXE donne un ordre stable et paginable, donc les lots successifs ne
/// se répètent pas tant que la portée n'est pas épuisée; épuisée, on repart
/// sur une graine neuve (nouveau tour, un autre ordre).
///
/// ⚠️ La page doit CAPTURER les critères de l'écran au moment du geste, pas
/// relire ses champs à chaque lot: changer de facette après coup ne doit pas
/// changer la station, et l'écran peut être fermé depuis longtemps.
typedef StationPage = Future<List<SearchResult>> Function(
    String seed, int offset, int limit);

/// La suite d'une station: le lot suivant, vide si la portée ne rend plus
/// rien (hors ligne, portée vide).
typedef StationNext = Future<List<SearchResult>> Function();

/// Démarre une station sur la file. Posé une fois par AppShell; null hors de
/// l'app (tests) ⇒ repli sur une lecture finie du premier lot.
Future<void> Function(BuildContext context, List<SearchResult> first,
    StationNext next)? globalOnStartStation;

/// 📻 sur des pistes déjà connues, de nature MÊLÉE: les `TrackRecord` d'une
/// playlist de l'utilisateur (fichiers d'ici ou entrées à télécharger) et les
/// `SearchResult` d'une playlist du serveur. Chaque piste est sa propre
/// entité ([DeckStation]): un tour les joue toutes, dans un ordre neuf.
/// Posé une fois par AppShell; null hors de l'app.
Future<void> Function(BuildContext context, List<Object> items)?
    globalStartItemsStation;

/// Taille d'un lot demandé au serveur. Il va dans le TAMPON de la station,
/// pas dans la file.
const int kStationBatch = 50;

/// Le curseur d'une station: graine + décalage, nouveau tour à l'épuisement.
class RandomStation {
  final StationPage page;
  final int batch;
  final Random _rand;
  String _seed;
  int _offset = 0;

  RandomStation(this.page, {this.batch = kStationBatch, Random? rand})
      : _rand = rand ?? Random(),
        _seed = '';

  String _newSeed() =>
      '${DateTime.now().microsecondsSinceEpoch}${_rand.nextInt(1 << 20)}';

  /// Le lot suivant. Un lot COURT dit que la portée est épuisée: le tour
  /// suivant repart d'une graine neuve. Un lot VIDE au milieu d'un tour
  /// (portée qui a rétréci entre-temps) est retenté une fois en début de tour.
  Future<List<SearchResult>> next() async {
    if (_seed.isEmpty) _seed = _newSeed();
    var rows = await page(_seed, _offset, batch);
    if (rows.isEmpty && _offset > 0) {
      _seed = _newSeed();
      _offset = 0;
      rows = await page(_seed, 0, batch);
    }
    if (rows.length < batch) {
      _seed = _newSeed();
      _offset = 0;
    } else {
      _offset += rows.length;
    }
    return rows;
  }
}

/// Taille d'un lot d'une station sur une liste EN MÉMOIRE ([DeckStation]):
/// la fenêtre de la file (3 devant + la piste en cours). Petit exprès: chaque
/// entité tirée peut coûter une requête au serveur pour se déplier.
const int kDeckBatch = 4;

/// Une station sur une liste FINIE déjà à l'écran (palmarès, onglet d'une
/// recherche, liste d'artistes, de productions, dossier local…), là où la
/// portée n'a pas de tri `random` côté serveur.
///
/// Ces boutons 📻 mélangeaient la liste et la jouaient comme un album: toute
/// la liste dans la file, et la radio s'arrêtait au bout (retour auteur du
/// 2026-12-12, depuis le navigateur de fichiers locaux). Ici chaque lot ne
/// rend que [batch] entrées; AppShell les sert à la même fenêtre glissante
/// que les autres stations.
///
/// Chaque [entities] se déplie par [fetch] (une piste se rend elle-même, un
/// album ses pistes), UNE fois, mémorisé. Un tour = chaque entité une fois,
/// dans un ordre neuf; chaque entité distribue SES entrées dans un ordre
/// mélangé, sans répétition avant d'avoir tout donné. Une seule entité
/// (l'album d'un artiste) = toutes ses pistes dans le désordre, en boucle.
/// Une entité qui ne rend rien (ou lève) est écartée pour de bon; toutes
/// écartées ⇒ lot vide, la station s'arrête.
class DeckStation<T, R> {
  final List<T> entities;
  final Future<List<R>> Function(T) fetch;
  final int batch;
  final Random _rand;
  final Map<int, List<R>> _rows = {};
  final Map<int, List<R>> _decks = {};
  final Set<int> _dead = {};
  List<int> _order = [];

  DeckStation(this.entities, this.fetch,
      {this.batch = kDeckBatch, Random? rand})
      : _rand = rand ?? Random();

  Future<List<R>> next() async {
    final out = <R>[];
    // Borné: une liste dont les entités meurent une à une ne tourne pas sans
    // fin.
    var guard = batch + entities.length;
    while (out.length < batch && guard-- > 0) {
      if (_dead.length >= entities.length) break;
      if (_order.isEmpty) {
        _order = [
          for (var i = 0; i < entities.length; i++)
            if (!_dead.contains(i)) i,
        ]..shuffle(_rand);
      }
      final i = _order.removeLast();
      var rows = _rows[i];
      if (rows == null) {
        try {
          rows = await fetch(entities[i]);
        } catch (_) {
          rows = const [];
        }
        _rows[i] = rows;
      }
      if (rows.isEmpty) {
        _dead.add(i);
        continue;
      }
      var deck = _decks[i];
      if (deck == null || deck.isEmpty) {
        deck = _decks[i] = List.of(rows)..shuffle(_rand);
      }
      out.add(deck.removeLast());
    }
    return out;
  }
}

/// Le geste 📻 complet: premier lot, puis la station prend la file. Rend
/// faux si la portée est vide (rien n'a été lancé).
Future<bool> startRandomStation(
  BuildContext context,
  StationPage page, {
  OnPlayAlbum? fallback,
}) =>
    startStation(context, RandomStation(page).next, fallback: fallback);

/// 📻 sur une liste en mémoire: voir [DeckStation].
Future<bool> startDeckStation<T>(
  BuildContext context,
  List<T> entities,
  Future<List<SearchResult>> Function(T) fetch, {
  OnPlayAlbum? fallback,
}) =>
    startStation(context, DeckStation<T, SearchResult>(entities, fetch).next,
        fallback: fallback);

/// 📻 sur des LIGNES déjà prêtes (pistes, albums conteneurs): chacune est sa
/// propre entité.
Future<bool> startRowsStation(
  BuildContext context,
  List<SearchResult> rows, {
  OnPlayAlbum? fallback,
}) =>
    startDeckStation<SearchResult>(context, rows, (r) async => [r],
        fallback: fallback);

/// Premier lot de [next], puis la station prend la file.
Future<bool> startStation(
  BuildContext context,
  StationNext next, {
  OnPlayAlbum? fallback,
}) async {
  final first = await next();
  if (first.isEmpty || !context.mounted) return false;
  final start = globalOnStartStation;
  if (start != null) {
    await start(context, first, next);
  } else {
    await fallback?.call(context, first);
  }
  return true;
}

/// L'entrée qu'une RADIO retient d'un fichier à sous-chansons ou d'un album
/// déplié: UNE, tirée au hasard — une radio enchaîne des morceaux, pas les
/// quarante entrées d'un même fichier. Même règle sur le web (`_one`).
///
/// Une entrée plus courte que [minMs] (seuil des sous-chansons trop courtes,
/// 0 = désactivé) n'est tirée que si rien d'autre ne reste; une durée
/// inconnue passe. [entries] ne doit pas être vide. Pur.
T pickRadioEntry<T>(
  List<T> entries, {
  required int? Function(T) durationMs,
  int minMs = 0,
  Random? random,
}) {
  if (entries.length == 1) return entries.first;
  final long = [
    for (final e in entries)
      if (durationMs(e) == null || durationMs(e)! >= minMs) e,
  ];
  final pool = long.isEmpty ? entries : long;
  return pool[(random ?? Random()).nextInt(pool.length)];
}
