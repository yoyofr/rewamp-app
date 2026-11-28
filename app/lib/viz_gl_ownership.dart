import 'package:flutter/widgets.dart';
import 'package:rewamp_audio/rewamp_audio.dart';

/// Who tears down the visualizer's GL context.
///
/// The four visualizers (stereo, voices, notes, projectM) are separate widgets,
/// but they all render through ONE shared EGL context and one Flutter texture.
/// So when a switch replaced one widget with another, the outgoing widget's
/// dispose destroyed the context — and the incoming one rebuilt an identical
/// one: new context, new pixel buffers, shaders recompiled, and on ANGLE/Metal
/// the pipeline state built at the first draw. That was the several hundred
/// milliseconds between tapping a viz button and seeing anything change.
///
/// While VizSelectorWidget is on screen it owns that teardown: the children skip
/// it, so a switch reuses the live context and texture, and the selector releases
/// them when the visualizer itself goes away.
///
/// A plain global rather than a widget parameter because the thing being owned is
/// itself a process-wide singleton — threading a flag through four constructors
/// would only disguise that.
bool kVizGlOwnedBySelector = false;

// ── Tuile HÉBERGÉE (docs/viz_layout_plan.md) ────────────────────────────────
// Dans une disposition à plusieurs visualiseurs, UN hôte (VizLayoutView) tient
// la texture et le rendu; chaque widget de mode est monté par-dessus SA tuile
// avec `hosted: true` et ne garde que ce qui lui est propre: ses réglages, ses
// gestes, ses habillages Flutter. Il ne s'enregistre pas, ne redimensionne
// pas, ne rend pas et ne consomme pas `vizFrameDue`.

/// Identifiant de texture d'un widget hébergé: non négatif (les widgets
/// lisent `_gpuTextureId >= 0` comme « le chemin GL est en service »), jamais
/// donné à un `Texture`.
const int kVizHostedTextureId = 0x3fffffff;

/// Ce qu'un widget hébergé met à la place de sa `Texture`: transparent, mais
/// OPAQUE au toucher — un `SizedBox` nu ne reçoit aucun geste.
const Widget kVizHostedFill =
    ColoredBox(color: Color(0x00000000), child: SizedBox.expand());

// L'avance de décodage est UN réglage du moteur: à plusieurs tuiles c'est la
// plus grande demande qui vaut, pas la dernière écrite.
final Map<Object, double> _hostedLookahead = {};

/// Demande d'avance de décodage d'un widget de mode. Seul ([hosted] faux):
/// comme avant, il écrit le réglage. Hébergé: sa demande rejoint celles des
/// autres tuiles et le moteur reçoit la plus grande.
void vizSetLookahead(
    RewampAudio audio, Object owner, bool hosted, double seconds) {
  if (!hosted) {
    audio.setLookaheadSeconds(seconds);
    return;
  }
  _hostedLookahead[owner] = seconds;
  _applyHostedLookahead(audio);
}

/// À appeler au `dispose` d'un widget hébergé.
void vizDropLookahead(RewampAudio audio, Object owner) {
  if (_hostedLookahead.remove(owner) == null) return;
  _applyHostedLookahead(audio);
}

void _applyHostedLookahead(RewampAudio audio) {
  var m = 0.0;
  for (final v in _hostedLookahead.values) {
    if (v > m) m = v;
  }
  audio.setLookaheadSeconds(m);
}

/// Un geste de DISPOSITION tient le pointeur (déplacement d'une tuile, bouton
/// de mode appuyé). Les observateurs HORS arène doivent se taire: le
/// `Listener` de fermeture du lecteur voit le pointeur quoi que l'arène ait
/// décidé, et repliait le lecteur pendant qu'on déplaçait une tuile vers le
/// bas (2026-11-22).
bool kVizLayoutGestureActive = false;
