/// I pezzi con cui sono fatti i grafici: tavolozza, riquadri, legenda e
/// calendario dell'attività.
///
/// Re-esporta le primitive di `metron_ui` e avvolge [ActivityCalendar] per
/// preservare la localizzazione dei plurali di tutte le lingue di Kagami.
library;

import 'package:flutter/material.dart';
import 'package:metron_ui/metron_ui.dart' as metron;

import '../../l10n.dart';

export 'package:metron_ui/metron_ui.dart'
    show ChartCard, ChartLegend, StatTile, chartPalette;

/// Calendario dell'attività di lettura delegato a `metron_ui` con tooltip
/// localizzati da [AppLocalizations].
class ActivityCalendar extends StatelessWidget {
  const ActivityCalendar({
    required this.perDay,
    required this.days,
    super.key,
  });

  final Map<DateTime, int> perDay;
  final int days;

  @override
  Widget build(BuildContext context) => metron.ActivityCalendar(
        perDay: perDay,
        days: days,
        tooltipBuilder: (dayLabel, count) => count == 0
            ? context.l10n.chartsDayNothing(dayLabel)
            : context.l10n.chartsDayChapters(dayLabel, count),
      );
}
