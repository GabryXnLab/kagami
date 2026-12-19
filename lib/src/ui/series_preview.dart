/// L'anteprima rapida di una serie, dalla pressione lunga nella home e in una
/// raccolta: a che punto si è e i gesti di tutti i giorni, senza aprire la
/// scheda. Le azioni sono quelle della scheda, con le stesse funzioni.
library;

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/library.dart' show SeriesChapters;
import '../format/malf.dart';
import '../format/reading.dart';
import '../l10n.dart';
import '../providers.dart';
import '../providers_sources.dart' show downloadOriginProvider;
import 'drive_ui.dart';
import 'library_screen.dart';
import 'reader_screen.dart';
import 'series_screen.dart';
import 'theme.dart';
import 'widgets/collection_sheet.dart';
import 'widgets/kit.dart';
import 'widgets/series_cover.dart';

/// Apre l'anteprima al centro, sopra la schermata appena sfocata; un tocco
/// fuori la chiude.
Future<void> showSeriesPreview(BuildContext context, String seriesKey) =>
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.32),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => SeriesPreview(seriesKey: seriesKey, host: context),
      transitionBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return AnimatedBuilder(
          animation: curved,
          // La sfocatura cresce con l'entrata: piena dal primo fotogramma
          // sarebbe uno strappo.
          builder: (_, child) => BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6 * curved.value, sigmaY: 6 * curved.value),
            child: child,
          ),
          child: FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
              child: child,
            ),
          ),
        );
      },
    );

/// Da dove si riparte: il capitolo lasciato a metà, altrimenti il primo non
/// letto fra i leggibili, altrimenti niente.
ChapterEntry? resumeChapter(List<ChapterEntry> chapters, SeriesState state) {
  final readable = chapters.where((c) => c.isReadable).toList()
    ..sort((a, b) => a.order.compareTo(b.order));
  final progress = state.progress;
  if (progress != null && !state.readChapters.contains(progress.chapterId)) {
    for (final chapter in readable) {
      if (chapter.id == progress.chapterId) return chapter;
    }
  }
  for (final chapter in readable) {
    if (!state.readChapters.contains(chapter.id)) return chapter;
  }
  return null;
}

class SeriesPreview extends ConsumerWidget {
  const SeriesPreview({required this.seriesKey, required this.host, super.key});

  final String seriesKey;

  /// Chi ha aperto l'anteprima: lettore e scheda si aprono da lì, dopo averla
  /// chiusa.
  final BuildContext host;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signals = ref.watch(seriesSignalsProvider(seriesKey));
    if (signals == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final muted = context.tokens.muted;
    final entry = signals.entry;
    final state = signals.state;
    final reading = ref.read(readingProvider.notifier);
    final sources = ref.watch(seriesChaptersProvider(seriesKey)).value;
    final target = resumeChapter(sources?.index.chapters ?? const [], state);
    final next = _nextToDownload(ref, sources, state);
    final downloading = next != null &&
        ref.watch(downloadsProvider.select((all) => all.containsKey(downloadKey(seriesKey, next))));
    final total = [signals.readCount, entry.chapterCount, entry.archivedChapterCount]
        .reduce((a, b) => a > b ? a : b);

    void leave(void Function(BuildContext host) then) {
      Navigator.of(context).pop();
      if (host.mounted) then(host);
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Material(
            type: MaterialType.transparency,
            child: KCard(
              radius: 26,
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            width: 92,
                            height: 131,
                            child: CoverImage(entry: entry, width: 92),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.title,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: KagamiType.title(17, weight: 700),
                              ),
                              const SizedBox(height: 8),
                              _Fact(
                                icon: shelfIcons[state.status]!,
                                text: shelfLabels[state.status]!,
                              ),
                              if (state.rating != null)
                                _Fact(
                                  icon: LucideIcons.star,
                                  text: l10n.seriesRatingOutOfTen(state.rating!),
                                  tint: context.tokens.warning,
                                ),
                              if (entry.latestChapterNumber != null)
                                _Fact(
                                  icon: LucideIcons.bookCopy,
                                  text: l10n.previewLatestChapter(entry.latestChapterNumber!),
                                ),
                              if (signals.isNew)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Row(
                                    children: [
                                      NewChaptersDot(count: signals.newChapters, size: 18),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          l10n.previewNewChapters(signals.newChapters),
                                          style: KagamiType.label(size: 12, color: context.colors.primary),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    KProgress(value: signals.fraction, height: 5),
                    const SizedBox(height: 6),
                    Text(
                      l10n.previewProgress(signals.readCount, total),
                      style: KagamiType.body(12, color: muted),
                    ),
                    const SizedBox(height: 14),
                    KButton(
                      label: target == null
                          ? l10n.homeRead
                          : l10n.previewResume(target.label()),
                      icon: LucideIcons.play,
                      expand: true,
                      height: 46,
                      onPressed: target == null
                          ? null
                          : () => leave((host) => openReader(
                                host,
                                seriesKey: seriesKey,
                                chapterId: target.id,
                              )),
                    ),
                    const SizedBox(height: 12),
                    KChipBar(
                      children: [
                        for (final shelf in shelfLabels.entries)
                          KChip(
                            label: shelf.value,
                            icon: shelfIcons[shelf.key],
                            active: shelf.key == state.status,
                            onTap: () => reading.setStatus(seriesKey, shelf.key),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: KGhostButton(
                            label: state.rating == null
                                ? l10n.seriesRatingButton
                                : l10n.seriesRatingOutOfTen(state.rating!),
                            icon: LucideIcons.star,
                            expand: true,
                            height: 46,
                            onPressed: () => _rate(context, reading, state.rating),
                          ),
                        ),
                        const SizedBox(width: 10),
                        KIconAction(
                          icon: LucideIcons.listPlus,
                          tooltip: l10n.seriesCollections,
                          size: 46,
                          onPressed: () => showCollectionSheet(context, [seriesKey]),
                        ),
                        const SizedBox(width: 10),
                        KIconAction(
                          icon: downloading ? LucideIcons.loaderCircle : LucideIcons.download,
                          tooltip: l10n.previewDownloadNext,
                          size: 46,
                          active: downloading,
                          onPressed: next == null || downloading
                              ? null
                              : () => downloadChapters(context, ref, seriesKey, [next]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    KGhostButton(
                      label: l10n.previewOpenSeries,
                      icon: LucideIcons.arrowUpRight,
                      expand: true,
                      height: 46,
                      onPressed: () => leave((host) => openSeries(host, seriesKey)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Come il voto della scheda: lo stesso foglio, -1 per toglierlo. Sta qui
  /// e non è condiviso perché `series_screen.dart` lo tiene privato.
  Future<void> _rate(BuildContext context, Reading reading, int? current) async {
    final chosen = await showRatingSheet(context, current);
    if (chosen == null) return;
    await reading.setRating(seriesKey, chosen < 0 ? null : chosen);
  }

  /// Il primo capitolo non letto che si può portare sul telefono: lo stesso
  /// criterio del pulsante «Scarica» della scheda (la sorgente lo permette).
  String? _nextToDownload(WidgetRef ref, SeriesChapters? sources, SeriesState state) {
    if (sources == null) return null;
    final ordered = [...sources.index.chapters]..sort((a, b) => a.order.compareTo(b.order));
    for (final chapter in ordered) {
      if (state.readChapters.contains(chapter.id)) continue;
      final source = sources.sourceOf(chapter.id);
      if (source != null && ref.watch(downloadOriginProvider(source)) != null) return chapter.id;
    }
    return null;
  }
}

/// Una riga di dettaglio: icona tenue e testo breve.
class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text, this.tint});

  final IconData icon;
  final String text;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final muted = context.tokens.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: tint ?? muted),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KagamiType.label(size: 12, color: muted),
            ),
          ),
        ],
      ),
    );
  }
}
