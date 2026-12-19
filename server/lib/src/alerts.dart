/// Cosa del server diventa un evento per [ErrorReporter], e con quale
/// impronta (tabella in `docs/server.md`, «Gli errori su un servizio
/// compatibile Sentry»). L'impronta è sito + fase + campo: lo stesso guasto
/// su cento capitoli è una issue sola.
///
/// Il capitolo monco ha l'impronta `['chapter', sito, fase]`: sia quello che
/// il campione del controllo trova su Drive ([ServerAlerts.shortChapters]),
/// sia le tavole che l'archiviatore rifiuta perché da una riserva del sito
/// (campo `chapter#n` del guasto, in [ServerAlerts.jobFailed]).
library;

import 'dart:convert';
import 'dart:io';

import 'package:kagami_archive/audit.dart' show AuditOutcome;
import 'package:kagami_archive/jobs.dart';
import 'package:kagami_archive/model.dart' show SiteFault;
import 'package:kagami_archive/probe.dart';
import 'package:kagami_archive/providers.dart' show selectProvider;
import 'package:kagami_archive/stores.dart' show readJsonFile, writeAtomically;
import 'package:path/path.dart' as p;

import 'reporter.dart';

/// Oltre questo una serie ferma alla verifica del sito non è più «da passare
/// dall'app quando capita»: nessuno l'ha vista.
const Duration gatedTooLong = Duration(days: 2);

/// Un controllo giornaliero che non riesce da più di così è saltato almeno un giorno.
const Duration checkTooOld = Duration(hours: 26);

/// Gli eventi di un account. Non dicono quale: email e chiavi restano fuori.
class ServerAlerts {
  ServerAlerts(this.reporter, Directory directory) : _gatedFile = File(p.join(directory.path, 'gated-since.json'));

  final ErrorReporter reporter;
  final File _gatedFile;

  static String _site(String? url) {
    if (url == null) return 'unknown';
    try {
      return selectProvider(url).id;
    } on Object {
      return 'unknown';
    }
  }

  /// Un lavoro finito male. Senza [fault] la fase dice solo dove: `series`
  /// se la serie non si è letta, `chapter` se alcuni capitoli non sono riusciti.
  Future<void> jobFailed(ArchiveOutcome outcome, {SiteFault? fault}) async {
    if (outcome.ok) return;
    final site = _site(outcome.url);
    final phase = fault?.phase ?? (outcome.seriesKey == null ? 'series' : 'chapter');
    final field = fault?.field ?? '-';
    // Tavole da una riserva, rifiutate: lo stesso guasto dei capitoli monchi.
    final reserve = field.startsWith('chapter#');
    await reporter.capture(
      reserve
          ? '$site: tavole da una riserva del sito, capitolo non scritto'
          : fault == null
              ? '$site: lavoro non riuscito'
              : '$site: il sito è cambiato ($fault)',
      fingerprint: reserve ? ['chapter', site, phase] : ['job', site, phase, field],
      tags: {'site': site, 'phase': phase, 'field': field, 'kind': reserve ? 'chapter' : 'job'},
      extra: {
        'series': outcome.title,
        'seriesKey': ?outcome.seriesKey,
        'message': outcome.message,
        'fault.detail': ?fault?.detail,
      },
    );
  }

  /// Un guasto del codice durante un lavoro (`ArchiveRunner.onError`).
  Future<void> crashed(Object error, StackTrace stack) => reporter.capture(
        'Errore nel giro: ${error.runtimeType}',
        fingerprint: ['crash', '${error.runtimeType}'],
        tags: {'kind': 'crash'},
        error: error,
        stack: stack,
      );

  /// Una serie che la riparazione non ha potuto riparare.
  Future<void> repairFailed(String key, String title, String error) {
    final site = key.split(':').first;
    return reporter.capture(
      '$site: riparazione non riuscita',
      fingerprint: ['repair', site],
      tags: {'site': site, 'kind': 'repair'},
      extra: {'series': title, 'seriesKey': key, 'message': error},
    );
  }

  /// I capitoli monchi del campione del controllo: un evento per sito.
  Future<void> shortChapters(List<AuditOutcome> outcomes) async {
    final bySite = <String, List<AuditOutcome>>{};
    for (final outcome in outcomes) {
      if (outcome.short.isNotEmpty) (bySite[outcome.key.split(':').first] ??= []).add(outcome);
    }
    for (final MapEntry(key: site, value: series) in bySite.entries) {
      final total = series.fold(0, (sum, outcome) => sum + outcome.short.length);
      await reporter.capture(
        '$site: $total capitoli monchi su Drive',
        level: 'warning',
        fingerprint: ['chapter', site, 'pages'],
        tags: {'site': site, 'phase': 'pages', 'kind': 'chapter'},
        extra: {
          'series': [
            for (final outcome in series.take(20))
              '${outcome.title}: ${[for (final chapter in outcome.short.take(5)) '${chapter.title} ${chapter.stored}/${chapter.site}'].join(', ')}',
          ],
        },
      );
    }
  }

  /// Le serie ferme alla verifica adesso ([current], dopo `recordGated`):
  /// ricorda da quando lo sono e segnala, per sito, quelle ferme da più di
  /// [gatedTooLong].
  Future<void> gated(List<GatedSeries> current, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    final previous = (await readJsonFile(_gatedFile))?['since'];
    final since = <String, DateTime>{
      for (final entry in current)
        entry.key: (previous is Map ? DateTime.tryParse('${previous[entry.key]}') : null) ?? at,
    };
    await writeAtomically(_gatedFile, utf8.encode(jsonEncode({
      'since': {for (final MapEntry(:key, :value) in since.entries) key: value.toUtc().toIso8601String()},
    })));
    final old = <String, List<GatedSeries>>{};
    for (final entry in current) {
      if (at.difference(since[entry.key]!) > gatedTooLong) {
        (old[entry.key.split(':').first] ??= []).add(entry);
      }
    }
    for (final MapEntry(key: site, value: series) in old.entries) {
      await reporter.capture(
        '$site: ${series.length} serie ferme alla verifica del sito da più di ${gatedTooLong.inDays} giorni',
        level: 'warning',
        fingerprint: ['gated', site],
        tags: {'site': site, 'kind': 'gated'},
        extra: {'series': [for (final entry in series.take(20)) entry.title]},
      );
    }
  }

  /// Il controllo giornaliero non è riuscito: [reason] è l'impronta
  /// (`crash`, `not-done`).
  Future<void> checkFailed(String reason, String message, {Object? error, StackTrace? stack}) => reporter.capture(
        'Controllo giornaliero non riuscito: $message',
        fingerprint: ['check', reason],
        tags: {'kind': 'check', 'reason': reason},
        error: error,
        stack: stack,
      );

  /// Le serie che il controllo non ha potuto leggere, verifica del sito esclusa.
  Future<void> checkSeriesFailed(List<({String title, String error})> failed) async {
    if (failed.isEmpty) return;
    await reporter.capture(
      'Controllo giornaliero: ${failed.length} serie non lette',
      level: 'warning',
      fingerprint: ['check', 'series'],
      tags: {'kind': 'check', 'reason': 'series'},
      extra: {'series': [for (final entry in failed.take(20)) '${entry.title}: ${entry.error}']},
    );
  }

  /// Il giro bloccato che fa ripartire il server (`ServerWorker.stuck`).
  Future<void> stuck(String why) => reporter.capture(
        'Giro bloccato, il server si riavvia: $why',
        fingerprint: ['stuck'],
        tags: {'kind': 'stuck'},
      );
}

/// `probe`: un evento per sito `changed` o degradato.
Future<void> reportProbe(ErrorReporter reporter, List<SiteProbe> results) async {
  for (final result in results) {
    final changed = result.status == ProbeStatus.changed;
    if (!changed && result.degraded.isEmpty) continue;
    final status = changed ? 'changed' : 'degraded';
    final phase = result.fault?.phase ?? result.phase ?? '-';
    final field = result.fault?.field ?? (changed ? '-' : result.degraded.join(','));
    await reporter.capture(
      changed ? '${result.site}: il sito è cambiato (${result.fault ?? result.message})' : '${result.site}: degradato',
      level: changed ? 'error' : 'warning',
      fingerprint: ['probe', result.site, status, phase, field],
      tags: {'site': result.site, 'kind': 'probe', 'status': status, 'phase': phase, 'origin': result.origin},
      extra: {
        'message': result.message,
        'degraded': result.degraded,
        'version': ?result.version,
        'fault.detail': ?result.fault?.detail,
      },
    );
  }
}
