// Blind test — le rappel DISCRET de l'accueil (webapp/pages.js quizNudge):
// une pastille « Blind test · N » à côté de « ● N en ligne » tant qu'une
// série du jour reste à jouer, rien sinon. Réglage `quizHome` (Réglages → Général,
// activé par défaut comme sur le web); l'onglet Blind test, lui, reste.
import 'dart:async';

import 'package:flutter/material.dart';

import 'l10n.dart';
import 'quiz_service.dart';
import 'text_measure_memo.dart';
import 'user_settings.dart';

/// Posé par AppShell: ouvrir l'onglet Blind test.
VoidCallback? quizOpenHook;

class QuizHomeNudge extends StatefulWidget {
  const QuizHomeNudge({super.key});

  @override
  State<QuizHomeNudge> createState() => _QuizHomeNudgeState();
}

class _QuizHomeNudgeState extends State<QuizHomeNudge> {
  static const double _kChipChrome = 64, _kGap = 6, _kIconW = 44;
  final _memo = TextMeasureMemo();

  @override
  void initState() {
    super.initState();
    // Résultats locaux, puis ceux du compte (une série jouée sur le web
    // éteint le rappel ici aussi). `sync` se borne lui-même à 2 min.
    unawaited(
        QuizService.instance.load().then((_) => QuizService.instance.sync()));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable:
          Listenable.merge([QuizService.instance, UserSettings.instance]),
      builder: (context, _) {
        final n = UserSettings.instance.quizHome && quizOpenHook != null
            ? QuizService.instance.todayLeft()
            : 0;
        if (n == 0) return const SizedBox.shrink();
        final cs = Theme.of(context).colorScheme;
        final l10n = context.l10n;
        final label = '${l10n.quizTitle} · $n';
        // Pastille COMPACTE, posée à côté de « ● N en ligne » sur la ligne de
        // titre de la 1re section: une ligne à elle décalait tout l'accueil.
        // Sans la place pour son libellé (téléphone étroit, titre long, police
        // agrandie), elle se replie en icône + badge. La phrase complète reste
        // en infobulle / lecteur d'écran dans les deux formes.
        return LayoutBuilder(builder: (context, box) {
          final style = ChipTheme.of(context).labelStyle ??
              Theme.of(context).textTheme.labelLarge ??
              const TextStyle(fontSize: 14);
          final textW = _memo
              .measure(label, style, Directionality.of(context),
                  textScaler: MediaQuery.textScalerOf(context), maxLines: 1)
              .width;
          // Avatar 18 + rembourrages et bordure d'un ActionChip compact, avec
          // une marge et l'écart avec la pastille suivante.
          // Même l'icône n'a pas la place: rien plutôt qu'un débordement.
          if (box.maxWidth < _kIconW) return const SizedBox.shrink();
          final full = textW + _kChipChrome + _kGap <= box.maxWidth;
          final Widget chip = full
              ? ActionChip(
                  avatar:
                      Icon(Icons.quiz_outlined, size: 16, color: cs.primary),
                  label: Text(label, maxLines: 1),
                  onPressed: () => quizOpenHook?.call(),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                )
              : InkResponse(
                  onTap: () => quizOpenHook?.call(),
                  radius: 18,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Badge.count(
                      count: n,
                      child: Icon(Icons.quiz_outlined,
                          size: 20, color: cs.primary),
                    ),
                  ),
                );
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: _kGap),
            child: Tooltip(message: l10n.quizNudge(n), child: chip),
          );
        });
      },
    );
  }
}
