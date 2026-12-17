import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data_reset.dart' show dataWasReset;
import 'l10n.dart';
import 'remote_scroll.dart';
import 'splash_intro.dart' show kSplashBg;
import 'user_settings.dart';

/// Note de version montrée UNE fois, au premier lancement d'une build, dans la
/// continuité du splash.
///
/// **Bumper ce nombre = remontrer la note**, sur chaque appareil, au prochain
/// démarrage. Il est indépendant du numéro de build: une build de correction
/// n'a rien à raconter et ne doit pas rouvrir l'écran.
///
/// Beta 6: la note passe à 6 parce que son CONTENU change (trois points de
/// plus). Ni la 5.0 ni la 5.1 n'ayant été téléversées, personne n'a vu la
/// version 5 — les douze puces qu'elle portait restent donc des nouveautés
/// pour tout le monde.
///
/// **7 = beta 6.1.** La note 6 a été VUE (la beta 6 est partie sur les trois
/// canaux le 2026-09-08), donc ses vingt puces sont RETIRÉES et remplacées:
/// une version de note est un jeu de clés, et remontrer ce que le lecteur a
/// déjà lu noie ce qui a réellement changé depuis.
///
/// Portée GELÉE le 2026-09-19, toujours en **7**: la beta 6.1 (`0.6.1+13`)
/// n'avait été ni bâtie ni envoyée, donc personne n'a vu cette note — elle
/// s'élargit à dix jours de plus au lieu de passer à 8.
///
/// **8 = beta 7** (`0.7.0+15`, 2026-10-04). La 6.1 a été PUBLIÉE, donc ses
/// quinze puces sont vues et RETIRÉES. Treize puces neuves, même ordre: les
/// nouveautés (Windows, Linux X11, formats, fluidité, défilement, souris,
/// presets), puis les correctifs, le gain de chargement des pochettes en
/// dernier.
///
/// **9 = beta 8** (`0.8.0+17`, 2026-10-11). La 7 a été PUBLIÉE, ses treize
/// puces sont vues et RETIRÉES. La 7.1 (`0.7.1+16`) n'est jamais partie: ses
/// correctifs (piste PSF, playlists fusionnées, défauts des visualiseurs)
/// entrent dans cette note. Nouveautés d'abord (vitesse, Windows, formats,
/// bibliothèque, pochette, visualiseurs), correctifs ensuite.
///
/// **10 = 1.0** (`1.0.0+18`, 2026-10-19): fin de la beta. La 8 a été PUBLIÉE,
/// ses onze puces sont vues et RETIRÉES. Douze puces: fluidité (chargement hors
/// du fil UI + anneau), arcade ES5505/ES5506 et moteurs, panneau ⓘ, archives
/// déposées, piano, formats Amiga et ZX, « Ouvrir avec » Apple, puis les
/// corrections (crash `.mtc`, crossfade, pochette republiée). Le navigateur
/// Podiums en tête. Le libellé n'est plus « Beta N » mais le numéro.
///
/// **11 = 1.1** (`1.1.0+19`, 2026-11-09, complétée le 2026-11-11). La 1.0 a été PUBLIÉE (tag v1.0.0),
/// ses douze puces sont vues et RETIRÉES. Quinze puces: les nouveautés qui
/// changent l'usage d'abord (lecture automatique, dossiers liés, « Lire
/// avec… », moteurs neufs et mis à jour, minuteur de sommeil, bureau,
/// artistes synchronisés, appui long), puis les finitions (compositeurs,
/// notes et vidéos d'album, hindi, boucle infinie, visualiseurs), les corrections en dernier.
///
/// **12 = 1.2** (`1.2.0+23`, 2026-11-28). La 1.1 a été PUBLIÉE partout (le
/// 2026-11-18), ses vingt puces sont vues et RETIRÉES. Onze puces, ce qui
/// est arrivé depuis: blind test, visualiseurs en tuiles, statistiques,
/// En direct, reprise de session, The Mod Archive, artistes, effets d'intro,
/// puis les gains (dossiers liés, enchaînements) et les corrections.
///
/// **13 = 1.3** (`1.3.0+25`, 2026-12-05). La 1.2 (puis 1.2.1) a été PUBLIÉE,
/// ses onze puces sont vues et RETIRÉES. Neuf puces: comparaison de blind test,
/// remixes (OC ReMix, AmigaRemix, RKO) et reprises SID créditées « d'après »,
/// En direct, playlists fusionnées entre appareils, recherche, bureau,
/// projectM, puis les corrections (MIDI, GBS, OPL, Linux sur NVIDIA par Flutter
/// 3.50.2, playlists). Les stores ont leurs variantes (App Store sans bureau ni
/// Linux, Play en lignes courtes).
///
/// **14 = 1.3.1** (`1.3.1+26`, 2026-12-13). La 1.3 est PUBLIÉE, ses neuf
/// puces sont vues et RETIRÉES. Cinq puces, ce qui est arrivé depuis: archives
/// ouvertes comme des dossiers et dépliées à leur tour, filtre des reprises sur
/// la fiche d'artiste, radio en station partout, puis les corrections (The Mod
/// Archive, filtre SID, boucle SPC, langues) et celles propres à Android et à
/// Linux, à part pour que les stores les retirent (App Store sans Android ni
/// Linux, Play sans Linux).
///
/// **15 = 1.3.2** (`1.3.2+27`, 2026-12-15). La 1.3.1 est PUBLIÉE (Play,
/// Flathub), ses cinq puces sont vues et RETIRÉES. Cinq puces: notes refrappées
/// dans les visualiseurs, playlists M3U ouvertes depuis le navigateur avec leur
/// en-tête, option pour passer l'intro, corrections (filtre SID au rewind,
/// accents AdLib, artiste du lecteur), puis Android et Linux à part
/// (visualiseurs avec Dolby Atmos, dossiers liés, PSF). L'App Store n'ayant
/// reçu ni la 1.3.0 ni la 1.3.1, ses notes ajoutent une ligne sur la 1.3.1;
/// la note de l'app, elle, ne parle que de ce qui est neuf.
///
/// Portée ÉLARGIE le 2026-12-17, toujours en **15**, libellé **1.4**
/// (`1.4.0+28`): la 1.3.2 n'est partie nulle part, personne n'a vu cette
/// note. Quatre puces de plus, en tête les nouveautés: FamiTracker joué par
/// le moteur de Dn-FamiTracker, Radio et Surprise sur les playlists, fondus de
/// fin de libgme et de NEZplug; une ligne de corrections moteurs (oscilloscopes
/// GBA et DPCM des VGM, Furnace sur un ordinateur où le tracker est installé).
const kReleaseNotesVersion = 15;

const kReleaseNotesLabel = '1.4';

/// Les points de la note, dans l'ordre d'affichage. Une note SYNTHÉTIQUE: ce
/// que l'utilisateur verra changer, pas le journal des commits. Le dernier
/// point est l'avertissement d'effacement (voir data_reset.dart) — il est
/// délibérément en dernier et signalé, c'est la seule ligne qui demande
/// quelque chose au lecteur plutôt que de lui annoncer un gain.
List<String> releaseNotesBullets(AppLocalizations l10n) => [
      l10n.releaseNotesV15Famitracker,
      l10n.releaseNotesV15Radio,
      l10n.releaseNotesV15Fades,
      l10n.releaseNotesV15Notes,
      l10n.releaseNotesV15Playlists,
      l10n.releaseNotesV15Intro,
      l10n.releaseNotesV15Fixes,
      l10n.releaseNotesV15EngineFixes,
      l10n.releaseNotesV15Platforms,
    ];

/// L'écran lui-même: fond du splash, logo réduit, la note, un bouton.
///
/// Il reprend le fond du splash plutôt que le thème de l'app parce qu'il
/// PROLONGE l'intro — l'animation se termine, le logo remonte, le texte
/// apparaît. Basculer sur une surface Material ferait un deuxième écran là où
/// il n'y a qu'un seul moment.
class ReleaseNotesSplash extends StatefulWidget {
  final ui.Image? image;
  final VoidCallback onDismiss;

  const ReleaseNotesSplash({super.key, this.image, required this.onDismiss});

  @override
  State<ReleaseNotesSplash> createState() => _ReleaseNotesSplashState();
}

class _ReleaseNotesSplashState extends State<ReleaseNotesSplash> {
  // Le texte peut dépasser l'écran (téléviseur 960×540 dp): ↑ / ↓ le font
  // défiler à la télécommande (remote_scroll.dart), la barre de défilement
  // TOUJOURS visible dit qu'il y a une suite.
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onDismiss = widget.onDismiss;
    // Télécommande / clavier: le focus est PRIS par cet écran (FocusScope
    // autofocus) et OK / Entrée / bouton A le ferment de n'importe où dedans —
    // même si le bouton n'a pas (encore) le focus. Retour aussi.
    //
    // ⚠️ Seulement quand sa route est AU SOMMET: au premier lancement la
    // visite guidée (Onboarding, une route poussée PAR-DESSUS) peut couvrir la
    // note, et un autofocus ici VOLE le focus de la route du dessus (Flutter ne
    // vérifie que « ce scope n'a rien de focalisé ») — le bouton de la visite
    // devenait inactivable à la télécommande. La clé REMONTE le scope quand la
    // route redevient courante, ce qui rejoue l'autofocus à ce moment-là.
    final current = ModalRoute.isCurrentOf(context) ?? true;
    return FocusScope(
      key: ValueKey<bool>(current),
      autofocus: current,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.select): onDismiss,
          const SingleActivator(LogicalKeyboardKey.enter): onDismiss,
          const SingleActivator(LogicalKeyboardKey.numpadEnter): onDismiss,
          const SingleActivator(LogicalKeyboardKey.gameButtonA): onDismiss,
          const SingleActivator(LogicalKeyboardKey.goBack): onDismiss,
          const SingleActivator(LogicalKeyboardKey.escape): onDismiss,
          ...remoteScrollBindings(() => _scroll),
        },
        child: _body(context, current),
      ),
    );
  }

  Widget _body(BuildContext context, bool current) {
    final l10n = context.l10n;
    final img  = widget.image;
    final onDismiss = widget.onDismiss;
    // Texte clair imposé: le fond est sombre quel que soit le thème système.
    const fg  = Colors.white;
    final dim = Colors.white.withValues(alpha: 0.72);
    return Material(
      color: kSplashBg,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Scrollbar(
                   controller: _scroll,
                   thumbVisibility: true,
                   child: SingleChildScrollView(
                    controller: _scroll,
                    padding: const EdgeInsetsDirectional.fromSTEB(28, 32, 28, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (img != null)
                          Center(
                            child: SizedBox(
                              width: 96, height: 96,
                              child: RawImage(image: img, fit: BoxFit.contain),
                            ),
                          ),
                        const SizedBox(height: 20),
                        Text(l10n.releaseNotesTitle,
                            style: const TextStyle(
                              color: fg,
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                            )),
                        const SizedBox(height: 4),
                        Text(kReleaseNotesLabel,
                            style: TextStyle(color: dim, fontSize: 15)),
                        const SizedBox(height: 22),
                        for (final b in releaseNotesBullets(l10n))
                          _Bullet(text: b, color: fg),
                        // L'effacement est signalé à part: il ne s'annonce pas
                        // comme une nouveauté, il prévient d'une perte. Et il
                        // ne s'affiche QUE s'il a eu lieu — une première
                        // installation n'a rien perdu.
                        if (dataWasReset) ...[
                          const SizedBox(height: 14),
                          _Bullet(
                            text: l10n.releaseNotesDataReset,
                            color: dim,
                            icon: Icons.info_outline,
                          ),
                        ],
                      ],
                    ),
                  ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(28, 8, 28, 24),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      // Focus d'entrée: sans lui une télécommande (Android
                      // TV) n'avait RIEN à activer — la croix directionnelle
                      // ne part que d'un nœud focalisé, et ce bouton est le
                      // seul de l'écran. OK / Entrée le valide.
                      autofocus: current,
                      onPressed: onDismiss,
                      child: Text(l10n.releaseNotesDismiss),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  final Color color;
  final IconData icon;

  const _Bullet({
    required this.text,
    required this.color,
    this.icon = Icons.check,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: TextStyle(color: color, fontSize: 14.5, height: 1.35)),
          ),
        ],
      ),
    );
  }
}

/// Ouvre la note de version à la demande (depuis « À propos »).
///
/// Même écran qu'au premier lancement, sans le logo: hors de la continuité du
/// splash il n'y a pas d'intro à prolonger, et le rappeler ferait un deuxième
/// écran de bienvenue là où l'utilisateur a simplement demandé à relire.
Future<void> showReleaseNotes(BuildContext context) {
  return Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (ctx) =>
          ReleaseNotesSplash(onDismiss: () => Navigator.of(ctx).pop()),
    ),
  );
}

/// La note est-elle encore à montrer sur cet appareil ?
bool releaseNotesPending() =>
    UserSettings.instance.releaseNotesShown < kReleaseNotesVersion;

void markReleaseNotesShown() =>
    UserSettings.instance.releaseNotesShown = kReleaseNotesVersion;
