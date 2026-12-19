// Il controllo d'integrità: un capitolo intero su Drive con 3 tavole e il
// sito che ne elenca 13 (la riserva d'anteprima di MangaK, dicembre 2026) è
// monco; l'audit lo conta senza scrivere, la riparazione con `pages` lo
// rimette in coda, e il giro lo riscarica.
import 'dart:io';

import 'package:kagami_archive/archiver.dart';
import 'package:kagami_archive/audit.dart';
import 'package:kagami_archive/jobs.dart';
import 'package:kagami_archive/providers/mangak.dart';
import 'package:kagami_archive/repair.dart';
import 'package:kagami_archive/stores.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'archive_fakes.dart';

void main() {
  late Directory temporary;
  late FakeMangaK http;
  final provider = MangaK();

  setUp(() async {
    temporary = await Directory.systemTemp.createTemp('kagami-audit');
    http = FakeMangaK();
  });

  tearDown(() => temporary.delete(recursive: true));

  LocalStore store() => LocalStore(p.join(temporary.path, 'library'));

  Future<void> archive({Set<String>? ids}) async {
    final series = await provider.fetchSeries('https://mangak.io/test-series', http);
    final result = await Archiver(
      provider: provider,
      http: http,
      store: store(),
      scratch: Directory(p.join(temporary.path, 'scratch')),
      images: FakeImageTools(),
      delay: Duration.zero,
    ).download(series, ids: ids);
    expect(result.failed, isEmpty);
  }

  /// Il sito che adesso dà 13 tavole al capitolo 1, archiviato con 3.
  Future<void> preview() async {
    http.urls[1] = [for (var i = 1; i <= 3; i++) 'https://rx.qvzre.org/p$i.webp'];
    for (final url in http.urls[1]!) {
      http.images[url] = webp(80, 120, url);
    }
    await archive();
    http.urls[1] = [for (var i = 1; i <= 13; i++) 'https://rx.qvzre.org/p$i.webp'];
    for (final url in http.urls[1]!) {
      http.images[url] = webp(80, 120, url);
    }
  }

  /// Ogni file della libreria con la sua ora di modifica.
  Future<Map<String, DateTime>> snapshot() async => {
        await for (final entity in Directory(p.join(temporary.path, 'library')).list(recursive: true))
          if (entity is File) entity.path: await entity.lastModified(),
      };

  Future<List<AuditOutcome>> audit() => auditLibrary(
        store: store(),
        httpFor: (_) => http,
        delay: Duration.zero,
        pause: Duration.zero,
      );

  test('il capitolo con meno tavole del sito è monco, e l\'audit non scrive', () async {
    await preview();
    final before = await snapshot();
    final [outcome] = await audit();
    expect(outcome.error, isNull);
    expect(outcome.checked, 2);
    expect([for (final chapter in outcome.short) chapter.toJson()], [
      {'id': 'C1', 'title': 'Chapter 1', 'stored': 3, 'site': 13},
    ]);
    expect(await snapshot(), before);
  });

  test('la riparazione con pages lo rimette in coda, e dopo il giro non è più monco', () async {
    await preview();
    final files = ArchiveFiles(p.join(temporary.path, 'user'));
    final target = ArchiveTarget(destination: ArchiveDestination.phone, root: p.join(temporary.path, 'library'));
    final plain = await repairLibrary(
      store: store(),
      httpFor: (_) => http,
      scratch: Directory(p.join(temporary.path, 'scratch')),
      files: files,
      target: target,
      delay: Duration.zero,
      pause: Duration.zero,
    );
    expect(plain.single.short, isNull);
    expect(await files.jobs(), isEmpty, reason: 'la riparazione normale non vede i monchi');

    final [outcome] = await repairLibrary(
      store: store(),
      httpFor: (_) => http,
      scratch: Directory(p.join(temporary.path, 'scratch')),
      files: files,
      target: target,
      delay: Duration.zero,
      pause: Duration.zero,
      pages: true,
    );
    expect(outcome.short!.map((chapter) => chapter.id), ['C1']);
    expect(outcome.incomplete, ['C1']);
    expect(outcome.toJson()['short'], [
      {'id': 'C1', 'title': 'Chapter 1', 'stored': 3, 'site': 13},
    ]);
    final [job] = await files.jobs();
    expect(job.ids, {'C1'});

    await archive(ids: job.ids);
    final [after] = await audit();
    expect(after.short, isEmpty);
  });

  test('auditTurn: prima le mai controllate, poi le più vecchie, in ordine', () {
    final at = DateTime(2026, 12, 1);
    final last = {'a': at, 'b': at.subtract(const Duration(days: 1)), 'c': at};
    expect(auditTurn(['a', 'b', 'c', 'd', 'e'], last, 3), ['d', 'e', 'b']);
    expect(auditTurn(['a', 'c'], last, 3), ['a', 'c']);
    expect(auditTurn(const [], last, 3), isEmpty);
  });

  test('CountedHttp conta le richieste del controllo', () async {
    await preview();
    final counted = CountedHttp(http);
    await auditLibrary(store: store(), httpFor: (_) => counted, delay: Duration.zero, pause: Duration.zero);
    // La pagina della serie, l'elenco dei capitoli e una pagina per capitolo intero.
    expect(counted.requests, 4);
  });
}
