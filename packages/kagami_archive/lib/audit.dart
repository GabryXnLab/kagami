/// Il controllo d'integrità delle serie archiviate: un capitolo intero
/// (`complete: true`) con meno tavole di quelle che il sito elenca adesso è
/// **monco** — un'anteprima scritta come capitolo (MangaK, dicembre 2026: 3
/// tavole su 13). La riparazione normale non lo vede, perché per lei un
/// capitolo intero è finito; il giro lo riscarica solo se un lavoro lo
/// chiede, e allora `_alreadyThere` lo trova diverso dal sito.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

import 'drive.dart';
import 'http.dart';
import 'indexes.dart';
import 'manual.dart';
import 'model.dart';
import 'providers.dart';
import 'repair.dart' show libraryRows;
import 'stores.dart';

/// Un capitolo su Drive con meno tavole del sito.
class ShortChapter {
  const ShortChapter(this.id, this.title, {required this.stored, required this.site});

  final String id;
  final String title;

  /// Tavole nel `chapter.json`.
  final int stored;

  /// Tavole che il sito elenca adesso.
  final int site;

  Map<String, Object?> toJson() => {'id': id, 'title': title, 'stored': stored, 'site': site};
}

/// I capitoli monchi fra quelli di [archived] (per id) che [series], letta
/// dal sito, elenca ancora. Costa una richiesta per capitolo intero, una
/// ogni [delay]. Le tavole da una riserva del sito non dicono quante sono
/// davvero, e un capitolo che il sito non dà finisce in [problems]: nessuno
/// dei due ferma gli altri. La rete che manca sì.
Future<({List<ShortChapter> short, int checked, List<String> problems})> shortChapters({
  required Provider provider,
  required ProviderHttp http,
  required Series series,
  required Map<String, ArchivedChapter> archived,
  Duration delay = const Duration(milliseconds: 200),
  bool Function()? cancelled,
}) async {
  final short = <ShortChapter>[];
  final problems = <String>[];
  var checked = 0;
  for (final chapter in series.chapters) {
    final stored = archived[chapter.id];
    if (stored == null || !stored.complete || stored.pages.isEmpty) continue;
    if (cancelled?.call() ?? false) break;
    if (checked > 0 && delay > Duration.zero) await Future<void>.delayed(delay);
    checked++;
    final ChapterContent content;
    try {
      content = await provider.fetchPages(chapter, http);
    } on ProviderOffline {
      rethrow;
    } on ProviderError catch (error) {
      problems.add('${chapter.title}: $error');
      continue;
    }
    if (content.reserve != null) {
      problems.add('${chapter.title}: tavole da una riserva del sito, conteggio non affidabile');
      continue;
    }
    if (stored.pages.length < content.pages.length) {
      short.add(ShortChapter(chapter.id, chapter.title, stored: stored.pages.length, site: content.pages.length));
    }
  }
  return (short: short, checked: checked, problems: problems);
}

/// L'esito del controllo di una serie.
class AuditOutcome {
  AuditOutcome(this.key, this.title);

  final String key;
  final String title;

  /// Capitoli interi chiesti al sito.
  int checked = 0;
  final List<ShortChapter> short = [];
  final List<String> problems = [];

  /// Perché la serie non si è potuta controllare.
  String? error;

  Map<String, Object?> toJson() => {
        'key': key,
        'title': title,
        'checked': checked,
        'short': [for (final chapter in short) chapter.toJson()],
        if (problems.isNotEmpty) 'problems': problems,
        'error': ?error,
      };
}

/// Controlla la serie della riga di libreria [row] senza scrivere niente.
/// Un capitolo si abbina al sito per id: se il sito ha cambiato identità
/// alla serie, prima la riparazione.
Future<AuditOutcome> auditSeries({
  required ArchiveStore store,
  required Map<String, Object?> row,
  required Provider provider,
  required ProviderHttp http,
  PageBrowser? browser,
  Duration delay = const Duration(milliseconds: 200),
  bool Function()? cancelled,
}) async {
  final (:series, page: _) = await readSeries(provider, row['source'] as String, http, browser: browser);
  final folder = row['path'] as String;
  final manifest = await store.readJson(p.posix.join(folder, seriesManifestFile));
  if (manifest == null) throw FileSystemException('Manca il series.json', folder);
  final outcome = AuditOutcome(row['key'] as String, series.title);
  final (:short, :checked, :problems) = await shortChapters(
    provider: provider,
    http: http,
    series: series,
    archived: await store.archivedChapters(folder, manifest),
    delay: delay,
    cancelled: cancelled,
  );
  outcome
    ..checked = checked
    ..short.addAll(short)
    ..problems.addAll(problems);
  return outcome;
}

/// Le righe di libreria da rileggere dal sito, col loro provider: tutte,
/// quelle con le chiavi in [only] o quelle del sito [site]. Fuori le schede
/// manuali, i link che nessun sito riconosce e i siti dietro il browser se
/// non c'è [browser].
Future<List<({Map<String, Object?> row, String key, Provider provider})>> rowsToRead(
  ArchiveStore store, {
  Set<String>? only,
  String? site,
  PageBrowser? browser,
}) async {
  final todo = <({Map<String, Object?> row, String key, Provider provider})>[];
  for (final row in await libraryRows(store)) {
    final key = row['key'];
    final url = row['source'];
    if (key is! String || row['path'] is! String || url is! String) continue;
    if (row['provider'] == manualProvider) continue;
    if (only != null && !only.contains(key)) continue;
    final Provider provider;
    try {
      provider = selectProvider(url);
    } on ProviderError {
      continue;
    }
    if (site != null && provider.id != site) continue;
    if (provider.needsBrowser && browser == null) continue;
    todo.add((row: row, key: key, provider: provider));
  }
  return todo;
}

/// Controlla le serie della libreria in [store] (scelte come in
/// [rowsToRead]) senza scrivere niente. L'errore di una serie non ferma le
/// altre; la rete che manca, o Drive, sì.
Future<List<AuditOutcome>> auditLibrary({
  required ArchiveStore store,
  required ProviderHttp Function(Provider provider) httpFor,
  PageBrowser? browser,
  Set<String>? only,
  String? site,
  bool Function()? cancelled,
  void Function(int done, int total, String title)? progress,
  Duration delay = const Duration(milliseconds: 200),
  Duration pause = const Duration(seconds: 1),
}) async {
  final outcomes = <AuditOutcome>[];
  final todo = await rowsToRead(store, only: only, site: site, browser: browser);
  for (final (index, (:row, :key, :provider)) in todo.indexed) {
    if (cancelled?.call() ?? false) break;
    if (index > 0 && pause > Duration.zero) await Future<void>.delayed(pause);
    final title = row['title'] as String? ?? key;
    progress?.call(index, todo.length, title);
    try {
      outcomes.add(await auditSeries(
        store: store,
        row: row,
        provider: provider,
        http: httpFor(provider),
        browser: browser,
        delay: delay,
        cancelled: cancelled,
      ));
    } on ProviderOffline {
      rethrow;
    } on DriveOffline {
      rethrow;
    } on DriveAuthRequired {
      rethrow;
    } on ProviderError catch (error) {
      outcomes.add(AuditOutcome(key, title)..error = '$error');
    } on DriveException catch (error) {
      outcomes.add(AuditOutcome(key, title)..error = '$error');
    } on FileSystemException catch (error) {
      outcomes.add(AuditOutcome(key, title)..error = error.message);
    }
  }
  return outcomes;
}

/// Le prossime [size] chiavi di [keys] da controllare a rotazione: prima
/// quelle mai controllate (assenti da [lastAudit]), poi le più vecchie; a
/// pari ora vale l'ordine di [keys].
List<String> auditTurn(Iterable<String> keys, Map<String, DateTime> lastAudit, int size) {
  final never = DateTime.fromMillisecondsSinceEpoch(0);
  final ordered = keys.toSet().indexed.toList()
    ..sort((a, b) {
      final byAge = (lastAudit[a.$2] ?? never).compareTo(lastAudit[b.$2] ?? never);
      return byAge != 0 ? byAge : a.$1.compareTo(b.$1);
    });
  return [for (final (_, key) in ordered.take(size)) key];
}

/// Un [ProviderHttp] che conta le richieste: il costo del controllo.
class CountedHttp implements ProviderHttp {
  CountedHttp(this.inner);

  final ProviderHttp inner;
  int requests = 0;

  @override
  Future<HttpResult> get(String url, {int limit = 2000000, String? referer}) {
    requests++;
    return inner.get(url, limit: limit, referer: referer);
  }

  @override
  Future<bool> imageExists(String url, {required String referer}) {
    requests++;
    return inner.imageExists(url, referer: referer);
  }

  @override
  Future<Map<String, Object?>> json(String url) {
    requests++;
    return inner.json(url);
  }
}
