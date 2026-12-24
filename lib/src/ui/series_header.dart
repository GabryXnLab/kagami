/// Scheda della serie: copertina, pulsanti sopra di lei e identità.
part of 'series_screen.dart';

/// Dove sta la serie, fra le pastiglie della scheda. Come sulla copertina,
/// compare solo quando Drive c'è.
class _PlacePill extends ConsumerWidget {
  const _PlacePill({required this.seriesKey});

  final String seriesKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final place = ref.watch(seriesPlaceProvider(seriesKey));
    final drive = ref.watch(libraryProvider.select((l) => l?.hasDrive ?? false));
    if (!drive || place == null) return const SizedBox.shrink();
    return KChip(
      label: switch (place) {
        SeriesPlace.local => context.l10n.seriesPlaceLocal,
        SeriesPlace.drive => context.l10n.seriesPlaceDrive,
        SeriesPlace.mixed => context.l10n.seriesPlaceMixed,
      },
      icon: placeIcons(place).last,
    );
  }
}

/// La copertina a tutta larghezza, che sfuma nel fondo. Il titolo non ci sta
/// sopra: sta sotto, dove lo si legge senza combattere con la tavola.
class _Cover extends StatelessWidget {
  const _Cover({required this.signals});

  final SeriesSignals signals;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final entry = signals.entry;
    return SliverAppBar(
      expandedHeight: 340,
      pinned: true,
      stretch: true,
      leading: const _GlassBack(),
      actions: [SeriesSocialAction(signals: signals), _GlassMute(signals: signals), _GlassRemove(entry: entry)],
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'cover:${entry.key}',
              flightShuttleBuilder: coverFlight,
              child: CoverImage(
                entry: entry,
                full: true,
                width: MediaQuery.sizeOf(context).width,
              ),
            ),
            // La copertina continua sotto il titolo: la sfumatura serve a
            // renderlo leggibile su qualunque tavola.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    scheme.surface.withValues(alpha: 0.35),
                    scheme.surface.withValues(alpha: 0.2),
                    scheme.surface.withValues(alpha: 0.85),
                    scheme.surface,
                  ],
                  stops: const [0, 0.35, 0.82, 1],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Il ritorno indietro sopra la copertina: un tondo scuro, perché una freccia
/// nuda su una tavola chiara sparisce.
class _GlassBack extends StatelessWidget {
  const _GlassBack();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(6),
        child: KPress(
          onTap: () => Navigator.of(context).maybePop(),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
            child: const Icon(LucideIcons.arrowLeft,
                size: 19, color: Colors.white),
          ),
        ),
      );
}

/// Silenzia le notifiche dei capitoli nuovi di questa serie. Sta sulla
/// copertina, di fronte al ritorno, perché è una scelta sulla serie intera e
/// non un gesto di lettura; il pallino sulle copertine resta comunque.
class _GlassMute extends ConsumerWidget {
  const _GlassMute({required this.signals});

  final SeriesSignals signals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = signals.state.muted;
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Tooltip(
        message: muted
            ? context.l10n.seriesMuteTooltipOn
            : context.l10n.seriesMuteTooltipOff,
        child: KPress(
          onTap: () {
            ref.read(readingProvider.notifier).toggleMuted(signals.entry.key);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    muted
                        ? context.l10n.seriesMuteUnmuted
                        : context.l10n.seriesMuteMuted,
                  ),
                ),
              );
          },
          child: Container(
            width: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
            child: Icon(
              muted ? LucideIcons.bellOff : LucideIcons.bell,
              size: 19,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

/// Toglie la serie dalla libreria, anche da Drive. Accanto alla campanella,
/// perché anche questa è una scelta sulla serie intera.
class _GlassRemove extends ConsumerWidget {
  const _GlassRemove({required this.entry});

  final SeriesEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 6, 6, 6),
        child: Tooltip(
          message: context.l10n.removeSeriesAction,
          child: KPress(
            onTap: () async {
              final navigator = Navigator.of(context);
              if (await confirmRemoveSeries(context, ref, [entry])) navigator.maybePop();
            },
            child: Container(
              width: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.trash2, size: 19, color: Colors.white),
            ),
          ),
        ),
      );
}

/// Chi è questa serie: stato, tipo, lingua, titolo, chi l'ha fatta.
class _Identity extends StatelessWidget {
  const _Identity({required this.signals});

  final SeriesSignals signals;

  @override
  Widget build(BuildContext context) {
    final entry = signals.entry;
    final muted = context.tokens.muted;
    final people = {...entry.authors, ...entry.artists}.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _ReleasePill(status: entry.releaseStatus),
            _PlacePill(seriesKey: entry.key),
            if (entry.type != null) KTag(label: entry.type!),
            if (entry.language != null)
              KTag(label: entry.language!.toUpperCase()),
            if (entry.latestChapterArchivedAt != null)
              KChip(label: '${entry.latestChapterArchivedAt!.toLocal().year}'),
          ],
        ),
        const SizedBox(height: 16),
        Text(entry.title, style: KagamiType.display(27)),
        if (people.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            people.join(' · '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: KagamiType.body(13.5, color: muted),
          ),
        ],
      ],
    );
  }
}

/// Lo stato di pubblicazione, con il pallino acceso quando la serie è viva.
class _ReleasePill extends StatelessWidget {
  const _ReleasePill({required this.status});

  final ReleaseStatus status;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final tint = switch (status) {
      ReleaseStatus.ongoing => tokens.success,
      ReleaseStatus.completed => tokens.info,
      ReleaseStatus.hiatus => tokens.warning,
      ReleaseStatus.cancelled => tokens.danger,
      ReleaseStatus.unknown => tokens.muted,
    };
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tint.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            releaseLabels[status]!.toUpperCase(),
            style: KagamiType.overline(size: 11, color: tint),
          ),
        ],
      ),
    );
  }
}
