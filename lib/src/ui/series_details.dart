/// Scheda della serie: dettagli, sinossi, ritmo di uscita e serie simili.
part of 'series_screen.dart';

class _Details extends ConsumerWidget {
  const _Details({required this.seriesKey, required this.signals});

  final String seriesKey;
  final SeriesSignals signals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = signals.entry;
    final metadata = ref.watch(seriesManifestProvider(seriesKey)).value;
    final description = metadata?['description'] as String?;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (description != null && description.isNotEmpty) ...[
          KSection(context.l10n.seriesSynopsis),
          _Description(text: description),
          const SizedBox(height: 20),
        ],
        _Pace(seriesKey: seriesKey, signals: signals),
        // Generi e tag portano alla libreria già filtrata: da qui "altre
        // così" è una domanda sola, non un giro dai filtri.
        if (entry.genres.isNotEmpty) ...[
          KSection(context.l10n.seriesGenres),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final genre in entry.genres)
                KTag(
                  label: genre,
                  onTap: () => _browse(context, ref, genre: genre),
                ),
            ],
          ),
          const SizedBox(height: 20),
        ],
        if (entry.tags.isNotEmpty) ...[
          KSection(
            context.l10n.seriesTags,
            trailing: Text(
              '${entry.tags.length}',
              style: KagamiType.label(size: 12, color: context.tokens.muted),
            ),
          ),
          _TagCloud(
            tags: entry.tags,
            onTap: (tag) => _browse(context, ref, tag: tag),
          ),
          const SizedBox(height: 20),
        ],
        if (entry.authors.isNotEmpty || entry.artists.isNotEmpty) ...[
          KSection(context.l10n.seriesCreators),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final person in {...entry.authors, ...entry.artists})
                KTag(
                  label: person,
                  icon: LucideIcons.penTool,
                  onTap: () => _browse(context, ref, author: person),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// I tag, che su certe serie sono quaranta: se ne mostrano i primi e il
/// resto a richiesta, perché la scheda non diventi un muro di etichette.
class _TagCloud extends StatefulWidget {
  const _TagCloud({required this.tags, required this.onTap});

  final List<String> tags;
  final ValueChanged<String> onTap;

  @override
  State<_TagCloud> createState() => _TagCloudState();
}

class _TagCloudState extends State<_TagCloud> {
  static const _shown = 18;

  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final hidden = _all ? 0 : math.max(0, widget.tags.length - _shown);
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final tag in widget.tags.take(widget.tags.length - hidden))
            KTag(label: tag, prefix: '#', onTap: () => widget.onTap(tag)),
          if (hidden > 0)
            KChip(
              label: context.l10n.seriesMoreTags(hidden),
              icon: LucideIcons.plus,
              onTap: () => setState(() => _all = true),
            ),
        ],
      ),
    );
  }
}

/// Apre la libreria filtrata su un valore, tornando alla griglia: il tag
/// chiede "altre così" e la risposta è la libreria, non un'altra schermata.
void _browse(
  BuildContext context,
  WidgetRef ref, {
  String? genre,
  String? tag,
  String? author,
}) {
  ref.read(libraryFilterProvider.notifier).only(
        genre: genre,
        tag: tag,
        author: author,
      );
  ref.read(shellTabProvider.notifier).show(ShellTab.library);
  Navigator.of(context).popUntil((route) => route.isFirst);
}

/// Quanto resta da leggere e ogni quanto arriva un capitolo.
///
/// La stima è dichiaratamente grossolana — tre tavole al minuto, che è il
/// passo con cui si legge un capitolo senza rileggerlo — e serve a decidere se
/// c'è tempo adesso, non a misurare niente.
class _Pace extends ConsumerWidget {
  const _Pace({required this.seriesKey, required this.signals});

  final String seriesKey;
  final SeriesSignals signals;

  static const double _pagesPerMinute = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(seriesIndexProvider(seriesKey)).value;
    if (index == null) return const SizedBox.shrink();
    final (chapters: unread, :pages) = unreadLoad(index.readable, signals.state.readChapters);
    final next = nextExpectedChapter(index.chapters);
    if (pages == 0 && next == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          if (pages > 0)
            Expanded(
              child: KStatCard(
                icon: LucideIcons.hourglass,
                label: context.l10n.seriesPaceToRead,
                value: _time(context.l10n, pages / _pagesPerMinute),
                caption: context.l10n.seriesPaceCaption(unread, pages),
              ),
            ),
          if (pages > 0 && next != null) const SizedBox(width: 10),
          if (next != null)
            Expanded(
              child: KStatCard(
                icon: LucideIcons.calendarClock,
                label: context.l10n.seriesPaceNext,
                value: _when(context.l10n, next),
                caption: context.l10n.seriesPaceNextCaption,
              ),
            ),
        ],
      ),
    );
  }

  static String _time(AppLocalizations l10n, double minutes) {
    if (minutes < 60) return l10n.seriesDurationMinutes(minutes.round());
    final hours = minutes / 60;
    if (hours < 24) return l10n.seriesDurationHours(hours.round());
    return l10n.seriesDurationDays((hours / 24).round());
  }

  static String _when(AppLocalizations l10n, DateTime expected) {
    final days = expected.difference(DateTime.now().toUtc()).inDays;
    if (days < -14) return l10n.seriesWhenLate;
    if (days < 0) return l10n.seriesWhenExpected;
    if (days == 0) return l10n.seriesWhenToday;
    if (days == 1) return l10n.seriesWhenTomorrow;
    if (days < 14) return l10n.seriesWhenInDays(days);
    return l10n.seriesWhenInWeeks((days / 7).round());
  }
}

/// La sinossi, tagliata a quattro righe con il suo "leggi tutto": una
/// descrizione lunga fra il titolo e i capitoli allontana i capitoli.
class _Description extends StatefulWidget {
  const _Description({required this.text});

  final String text;

  @override
  State<_Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<_Description> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.topCenter,
            child: Text(
              widget.text,
              maxLines: _expanded ? null : 4,
              overflow: _expanded ? null : TextOverflow.ellipsis,
              style: KagamiType.body(14, height: 1.5),
            ),
          ),
          const SizedBox(height: 6),
          KPress(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _expanded
                      ? context.l10n.seriesShowLess
                      : context.l10n.seriesShowMore,
                  style: KagamiType.label(
                    size: 13,
                    color: context.colors.primary,
                  ),
                ),
                Icon(
                  _expanded
                      ? LucideIcons.chevronUp
                      : LucideIcons.chevronDown,
                  size: 16,
                  color: context.colors.primary,
                ),
              ],
            ),
          ),
        ],
      );
}

/// Serie della libreria che condividono generi e tag con questa: il modo di
/// dire "altre così" senza chiedere niente a nessuno.
class _Similar extends ConsumerWidget {
  const _Similar({required this.seriesKey});

  final String seriesKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider);
    final me = ref.watch(seriesEntryProvider(seriesKey));
    if (library == null || me == null) return const SizedBox.shrink();
    final mine = {...me.genres, ...me.tags};
    if (mine.isEmpty) return const SizedBox.shrink();

    final series = similarSeries(
      ref.watch(shownSignalsProvider),
      seriesKey: seriesKey,
      traits: mine,
    );
    if (series.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
          child: KSection(context.l10n.seriesSimilar),
        ),
        SizedBox(
          height: 214,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: series.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, position) => SizedBox(
              width: 108,
              child: SeriesCover(
                signals: series[position],
                onTap: () => Navigator.of(context).pushReplacement(
                  seriesRoute(series[position].entry.key),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
