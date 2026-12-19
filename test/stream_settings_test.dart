/// Le impostazioni dello streaming dai siti si salvano e si rileggono; i
/// capitoli interi in cache si riconoscono, gli altri no.
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/src/data/db/database.dart';
import 'package:kagami/src/data/site_stream.dart';
import 'package:kagami/src/providers.dart';
import 'package:kagami/src/providers_stream.dart';
import 'package:path/path.dart' as p;

void main() {
  late KagamiDatabase db;
  late Directory root;

  setUp(() {
    db = KagamiDatabase.forTesting(NativeDatabase.memory());
    root = Directory.systemTemp.createTempSync('stream-settings');
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  ProviderContainer open() {
    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      siteChapterStoreProvider.overrideWithValue(SiteChapterStore(root)),
    ]);
    addTearDown(container.dispose);
    return container;
  }

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 50));

  test('tetto e precarico si salvano e si rileggono', () async {
    final first = open();
    expect(first.read(streamCacheBytesProvider), streamCacheDefaultBytes);
    expect(first.read(streamPrefetchOnDataProvider), isFalse);
    await first.read(streamCacheBytesProvider.notifier).set(2 << 30);
    await first.read(streamPrefetchOnDataProvider.notifier).set(true);
    first.dispose();

    final second = open();
    second.read(streamCacheBytesProvider);
    second.read(streamPrefetchOnDataProvider);
    await settle();
    expect(second.read(streamCacheBytesProvider), 2 << 30);
    expect(second.read(streamPrefetchOnDataProvider), isTrue);
  });

  test('sotto il minimo il tetto sale a 100 MB', () async {
    final container = open();
    await container.read(streamCacheBytesProvider.notifier).set(1 << 20);
    expect(container.read(streamCacheBytesProvider), 100 << 20);
  });

  test('un capitolo intero in cache si riconosce, uno a metà o assente no', () async {
    void chapter(String id, int pages, int files) {
      final dir = Directory(p.join(root.path, SiteChapterStore.keyOf('mangak', 'S1', id)))
        ..createSync(recursive: true);
      File(p.join(dir.path, SiteChapterStore.pagesFile)).writeAsStringSync(jsonEncode({
        'referer': 'https://x/',
        'pages': [for (var i = 0; i < pages; i++) {'url': 'https://x/$i'}],
      }));
      for (var i = 0; i < files; i++) {
        File(p.join(dir.path, '$i.png')).writeAsBytesSync([1]);
      }
    }

    chapter('intero', 3, 3);
    chapter('meta', 3, 2);
    final container = open();
    final cached = await container.read(
      streamCachedChaptersProvider(streamCachedKey('mangak', 'S1', ['intero', 'meta', 'assente'])).future,
    );
    expect(cached, {'intero'});
  });
}
