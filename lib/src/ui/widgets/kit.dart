/// I pezzi con cui sono costruite tutte le schermate.
///
/// Re-esporta i componenti comuni da `metron_ui` e i pezzi di dominio da
/// `kagami_domain.dart`, mantenendo `showKagamiSheet` compatibile con le
/// schermate esistenti.
library;

import 'package:flutter/material.dart';
import 'package:metron_ui/metron_ui.dart' as metron;

import '../../l10n.dart';

export 'package:metron_ui/metron_ui.dart'
    show
        Entrance,
        KButton,
        KCard,
        KChip,
        KChipBar,
        KEmpty,
        KFigure,
        KFigureRow,
        KGhostButton,
        KGroup,
        KIconAction,
        KPress,
        KProgress,
        KRetryButton,
        KSection,
        KSegmented,
        KSheet,
        KStatCard,
        KTag,
        KTile;

export 'kagami_domain.dart'
    show AccessDuration, AccessDurationPicker, SiteIcon;

/// Il foglio che sale dal basso, con il suo titolo e la sua croce.
Future<T?> showKagamiSheet<T>(
  BuildContext context, {
  required String title,
  required Widget Function(BuildContext context) builder,
  Widget? action,
  bool scrollable = false,
}) =>
    metron.showMetronSheet<T>(
      context,
      title: title,
      builder: builder,
      action: action,
      scrollable: scrollable,
      closeTooltip: context.l10n.kitClose,
    );
