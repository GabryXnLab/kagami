/// Tema dell'app.
///
/// Delega al design system condiviso `metron_ui` con il preset
/// [MetronPreset.crimson] (rosso da lettore di manga su superfici neutre quasi
/// nere) e mantiene gli alias storicamente usati dalle schermate di Kagami.
library;

import 'package:flutter/material.dart';
import 'package:metron_ui/metron_ui.dart';

import '../l10n.dart';

export 'package:metron_ui/metron_ui.dart'
    show
        MetronLabels,
        MetronPreset,
        MetronThemeX,
        MetronTokens,
        MetronType,
        TagTint,
        tagHue;

export 'widgets/kagami_domain.dart' show ratingTint;

/// Alias compatibili con le schermate e i test esistenti di Kagami.
typedef KagamiTokens = MetronTokens;
typedef KagamiType = MetronType;

/// Etichette localizzate passate a `metron_ui` dalla lingua attiva di Kagami.
///
/// Il calendario attività usa comunque `tooltipBuilder` in
/// `widgets/charts.dart` per preservare i plurali di tutte le 9 lingue.
MetronLabels kagamiMetronLabels(AppLocalizations l10n) => MetronLabels(
      close: l10n.kitClose,
      emptyActivity: MetronLabels.it.emptyActivity,
      activityUnit: MetronLabels.it.activityUnit,
    );

/// [source] è il colore d'accento del sistema, quando la piattaforma lo offre:
/// entra come accento e non come tinta delle superfici.
ThemeData kagamiTheme(
  Brightness brightness, [
  Color? source,
  MetronLabels? labels,
]) =>
    metronTheme(
      brightness,
      preset: MetronPreset.crimson,
      source: source,
      labels: labels ?? kagamiMetronLabels(currentL10n()),
    );
