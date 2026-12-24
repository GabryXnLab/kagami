/// I download dei capitoli sul telefono.
library;

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/downloads.dart';
import 'data/drive.dart';
import 'data/network.dart';
import 'providers_sources.dart' show downloadOriginProvider;
import 'l10n.dart';
import 'providers.dart';

/// La chiave di un capitolo nella coda dei download.
String downloadKey(String seriesKey, String chapterId) => '$seriesKey\u0000$chapterId';

/// I download in corso e in coda, per capitolo.
///
/// Un capitolo alla volta — dentro, quattro tavole alla volta: un capitolo
/// che finisce presto vale più di dieci che avanzano insieme, perché si può
/// cominciare a leggerlo. Chi ne esce con un errore resta in elenco col suo
/// errore finché non lo si riprova o lo si toglie.
class DownloadsNotifier extends Notifier<Map<String, DownloadProgress>> {
  final List<({String series, String chapter, String destination})> _queue = [];
  final Set<String> _cancelled = {};
  bool _running = false;

  @override
  Map<String, DownloadProgress> build() => const {};

  void enqueue(String seriesKey, Iterable<String> chapterIds, String destination) {
    final added = <String, DownloadProgress>{};
    for (final chapterId in chapterIds) {
      final key = downloadKey(seriesKey, chapterId);
      final current = state[key];
      if (current != null && current.error == null) continue;
      _cancelled.remove(key);
      _queue.add((series: seriesKey, chapter: chapterId, destination: destination));
      added[key] = const DownloadProgress(done: 0, total: 0, queued: true);
    }
    if (added.isEmpty) return;
    state = {...state, ...added};
    unawaited(_drain());
  }

  void cancel(String seriesKey, String chapterId) {
    final key = downloadKey(seriesKey, chapterId);
    _cancelled.add(key);
    _queue.removeWhere((job) => downloadKey(job.series, job.chapter) == key);
    state = {...state}..remove(key);
  }

  Future<void> _drain() async {
    if (_running) return;
    _running = true;
    final finished = <String, ({String series, String destination, String source})>{};
    final remembered = <String>{};
    try {
      while (_queue.isNotEmpty) {
        final job = _queue.removeAt(0);
        final key = downloadKey(job.series, job.chapter);
        try {
          final (:source, :destination) = await _download(job.series, job.chapter, job.destination, key);
          // Un contenitore smaltito (app chiusa, test finito) non ha più
          // stato da aggiornare: dopo ogni attesa si guarda se c'è ancora.
          if (!ref.mounted) return;
          state = {...state}..remove(key);
          finished[job.series] =
              (series: job.series, destination: destination, source: source);
          // Al primo capitolo la serie si scrive subito fra quelle scaricate:
          // se l'app si chiude a metà di «scarica tutti», quello che è sceso
          // si ritrova comunque.
          if (remembered.add(job.series)) await _finishSeries(finished[job.series]!);
          if (!ref.mounted) return;
          // Il capitolo si legge dal telefono appena è sul telefono, non a
          // fine coda.
          ref.invalidate(seriesChaptersProvider(job.series));
        } on DownloadCancelled {
          if (!ref.mounted) return;
          state = {...state}..remove(key);
        } on Object catch (error) {
          if (!ref.mounted) return;
          if (_cancelled.contains(key)) continue;
          if (!isNetworkFailure(error)) {
            state = {
              ...state,
              key: DownloadProgress(done: 0, total: 0, error: error),
            };
            if (_queue.every((next) => next.series != job.series) &&
                finished.containsKey(job.series)) {
              await _finishSeries(finished.remove(job.series)!);
            }
            continue;
          }
          // Senza rete un download non è fallito, è fermo: resta in testa alla
          // coda e riparte quando la rete torna. Le tavole già scese restano
          // nella cartella `.part`, e anche quella a metà riprende dal byte
          // dove si era interrotta.
          final current = state[key];
          state = {
            ...state,
            key: DownloadProgress(
              done: current?.done ?? 0,
              total: current?.total ?? 0,
              waiting: true,
            ),
          };
          _queue.insert(0, job);
          await NetworkMonitor.instance.whenOnline();
          // Una rete che torna a scatti non va presa d'assalto al primo segno.
          await Future<void>.delayed(const Duration(seconds: 2));
          if (!ref.mounted) return;
          continue;
        }
        if (_queue.every((next) => next.series != job.series) &&
            finished.containsKey(job.series)) {
          await _finishSeries(finished.remove(job.series)!);
        }
      }
    } finally {
      _running = false;
    }
  }

  /// Scarica un capitolo dalla sorgente che lo serve e ne ridà l'id, con la
  /// cartella dove è finito: quella che la sorgente impone, se lo fa.
  Future<({String source, String destination})> _download(
    String seriesKey,
    String chapterId,
    String destination,
    String key,
  ) async {
    final entry = ref.read(seriesEntryProvider(seriesKey));
    final chapters = await settledFuture(ref.listen(seriesChaptersProvider(seriesKey).future, (_, _) {}));
    final source = chapters?.sourceOf(chapterId);
    final origin = source == null ? null : ref.read(downloadOriginProvider(source));
    if (entry == null || origin == null) {
      throw DriveException(currentL10n().dataDriveNotLinked);
    }
    final index = await origin.shelf.loadSeries(entry);
    final chapter = index?.chapters.firstWhereOrNull((row) => row.id == chapterId);
    final pages = (await origin.shelf.loadPages(entry))?.of(chapterId) ?? const [];
    if (chapter == null) throw DriveException(currentL10n().dataChapterNotOnDrive);
    final target = origin.destination ?? destination;
    await ChapterDownloader(origin).download(
      destination: target,
      entry: entry,
      chapter: chapter,
      pages: pages,
      cancelled: () => _cancelled.contains(key),
      onPage: (done, total) => state = {
        ...state,
        key: DownloadProgress(done: done, total: total),
      },
    );
    return (source: source!, destination: target);
  }

  Future<void> _finishSeries(
    ({String series, String destination, String source}) job,
  ) async {
    final origin = ref.read(downloadOriginProvider(job.source));
    final entry = ref.read(seriesEntryProvider(job.series));
    if (origin == null || entry == null) return;
    try {
      await ChapterDownloader(origin)
          .finishSeries(destination: job.destination, entry: entry);
    } on Object {
      // I capitoli sono già al loro posto: senza indici accanto si leggono
      // lo stesso finché c'è la sorgente, e il prossimo download li riscrive.
    }
    if (ref.mounted) ref.invalidate(libraryCatalogProvider);
  }
}

final downloadsProvider =
    NotifierProvider<DownloadsNotifier, Map<String, DownloadProgress>>(
  DownloadsNotifier.new,
);

/// Dove vanno i download: la cartella scelta, se c'è; altrimenti lo spazio
/// privato dell'app, se l'utente l'ha già preferito a una cartella.
/// `null` vuol dire che bisogna chiederglielo.
class DownloadPlace extends AsyncNotifier<bool> {
  static const String _key = 'downloads.private';

  @override
  Future<bool> build() async =>
      await ref.watch(userRepositoryProvider).readSetting(_key) == 'true';

  Future<void> preferPrivate() async {
    state = const AsyncData(true);
    await ref.read(userRepositoryProvider).writeSetting(_key, 'true');
  }
}

final downloadPrivateProvider =
    AsyncNotifierProvider<DownloadPlace, bool>(DownloadPlace.new);
