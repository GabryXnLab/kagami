import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// `rename` non attraversa i volumi. Questi file scrivono un temporaneo accanto
/// alla destinazione, quindi non serve ripiegare sulla copia: la guardia ferma
/// una rinomina che parta da un'altra cartella (lo spazio temporaneo dell'app,
/// per esempio) verso una scelta dall'utente.
void main() {
  final beside = RegExp(
    r"final (\w+) = File\('\$\{(\w+)\.path\}\.(?:part|tmp)'\);"
    r'(?:(?!\bfinal \1\b)[\s\S])*?await \1\.rename\(\2\.path\);',
  );

  for (final name in ['backup_folder', 'auto_cleanup', 'catalog_sync']) {
    test('$name rinomina solo il temporaneo accanto alla destinazione', () {
      final source = File('lib/src/data/$name.dart').readAsStringSync();
      final renames = RegExp(r'\.rename(?:Sync)?\(').allMatches(source).length;
      expect(renames, isPositive);
      expect(beside.allMatches(source).length, renames);
    });
  }
}
