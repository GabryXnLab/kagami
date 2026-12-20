/// `GET /v2/health` e `kagami-server health`: lo stato del server per chi lo
/// sorveglia, sommato sugli account. Niente email, chiavi, titoli o segreti:
/// solo ore e conteggi (`docs/server-api.md`).
library;

import 'dart:io';

import 'package:kagami_archive/jobs.dart';
import 'package:kagami_archive/stores.dart' show readJsonFile;
import 'package:path/path.dart' as p;

import 'alerts.dart' show checkTooOld;
import 'config.dart' show serverVersion;
import 'worker.dart' show auditFileName, checkFileName, integrityFileName;

/// La salute dalle cartelle degli account [users].
Future<Map<String, Object?>> serverHealth(List<Directory> users, {DateTime? now}) async {
  final at = now ?? DateTime.now();
  DateTime? lastOk;
  var never = 0;
  var stale = false;
  var failed = 0;
  var ok = 0;
  int? audit;
  DateTime? auditAt;
  int? sample;
  DateTime? sampleAt;
  DateTime? newest(DateTime? a, DateTime? b) => a == null || (b != null && b.isAfter(a)) ? b : a;
  for (final user in users) {
    // check.json, audit.json e integrity.json li scrive il worker accanto alla coda.
    final archive = ArchiveFiles(user.path).directory.path;
    final check = await readJsonFile(File(p.join(archive, checkFileName)));
    if (check?['enabled'] != false) {
      final checkedAt = DateTime.tryParse('${check?['checkedAt']}');
      if (checkedAt == null) {
        never++;
      } else {
        if (lastOk == null || checkedAt.isBefore(lastOk)) lastOk = checkedAt;
        if (at.difference(checkedAt) > checkTooOld) stale = true;
      }
    }
    for (final outcome in await ArchiveFiles(user.path).history()) {
      if (at.difference(outcome.finishedAt) > const Duration(hours: 24)) continue;
      outcome.ok ? ok++ : failed++;
    }
    final audited = await readJsonFile(File(p.join(archive, auditFileName)));
    if (audited?['short'] case final num short) {
      audit = (audit ?? 0) + short.toInt();
      auditAt = newest(auditAt, DateTime.tryParse('${audited!['finishedAt']}'));
    }
    final last = (await readJsonFile(File(p.join(archive, integrityFileName))))?['last'];
    if (last is Map && last['short'] is num) {
      sample = (sample ?? 0) + (last['short'] as num).toInt();
      sampleAt = newest(sampleAt, DateTime.tryParse('${last['at']}'));
    }
  }
  String? iso(DateTime? time) => time?.toUtc().toIso8601String();
  return {
    'service': 'kagami-server',
    'version': serverVersion,
    'ok': !stale,
    'accounts': users.length,
    'check': {'lastOk': iso(lastOk), 'stale': stale, 'never': never},
    'jobs': {'failed24h': failed, 'ok24h': ok},
    'short': {'audit': audit, 'auditAt': iso(auditAt), 'sample': sample, 'sampleAt': iso(sampleAt)},
  };
}
