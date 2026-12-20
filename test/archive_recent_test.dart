// La fila degli ultimi lavori raccoglie gli esiti per serie: un lavoro
// fallito prima di leggere la serie ha solo il link, e il successo che lo
// segue non deve lasciarlo lì come «Non riuscito» (B8).
import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/src/ui/archive_server.dart' show recentOutcomes;
import 'package:kagami_archive/jobs.dart';

ArchiveOutcome outcome({required bool ok, String? key, String? url, String title = 'Infinite Mage'}) =>
    ArchiveOutcome(title: title, ok: ok, message: ok ? 'ok' : 'rotto', finishedAt: DateTime(2026, 12, 19), seriesKey: key, url: url);

void main() {
  const url = 'https://mangak.io/infinite-mage';

  test('un successo più nuovo assorbe il fallimento con lo stesso link', () {
    final recent = recentOutcomes([
      outcome(ok: true, key: 'mangak:infinite-mage', url: url),
      outcome(ok: false, url: url),
    ]);
    expect(recent, hasLength(1));
    expect(recent.single.outcome.ok, isTrue);
    expect(recent.single.runs, 2);
  });

  test('un fallimento più nuovo del successo resta in vista', () {
    final recent = recentOutcomes([
      outcome(ok: false, url: url),
      outcome(ok: true, key: 'mangak:infinite-mage', url: url),
    ]);
    expect(recent.first.outcome.ok, isFalse);
  });

  test('serie diverse restano separate', () {
    final recent = recentOutcomes([
      outcome(ok: true, key: 'mangak:a', url: 'https://mangak.io/a', title: 'A'),
      outcome(ok: false, url: 'https://mangak.io/b', title: 'B'),
    ]);
    expect(recent, hasLength(2));
  });
}
