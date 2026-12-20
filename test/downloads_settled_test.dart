/// La coda dei download non resta ferma quando i capitoli della serie, che
/// nessuno guarda, si invalidano mentre caricano.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/src/providers.dart';

// Ogni rilettura del catalogo dà un valore nuovo, come le sue liste.
var _reloads = 0;
final _catalog = Provider<int>((ref) => _reloads++);

void main() {
  test('capitoli invalidati mentre caricano: il download va avanti', () async {
    final gates = <Completer<void>>[];
    final container = ProviderContainer(overrides: [
      seriesEntryProvider('k').overrideWithValue(null),
      seriesChaptersProvider('k').overrideWith((ref) async {
        ref.watch(_catalog);
        final gate = Completer<void>();
        gates.add(gate);
        await gate.future;
        return null;
      }),
    ]);
    addTearDown(container.dispose);
    // Il catalogo è guardato dalla griglia; la scheda della serie no.
    container.listen(_catalog, (_, _) {});
    container.read(downloadsProvider.notifier).enqueue('k', ['C1'], '/tmp');
    await pumpEventQueue();
    expect(gates, hasLength(1));
    container.invalidate(_catalog);
    await pumpEventQueue();
    for (var round = 0; round < 3; round++) {
      for (final gate in gates) {
        if (!gate.isCompleted) gate.complete();
      }
      await pumpEventQueue();
    }
    // Senza sorgente il capitolo esce con il suo errore, non resta in coda.
    expect(container.read(downloadsProvider)[downloadKey('k', 'C1')]?.error, isNotNull);
  });
}
