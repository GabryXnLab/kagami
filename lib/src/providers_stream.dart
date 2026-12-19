/// Le impostazioni della lettura in streaming dai siti (FASE-B6, §3 e §4) e
/// quali capitoli sono già interi nella sua cache.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/site_stream.dart' show SiteChapterStore;
import 'providers.dart' show userRepositoryProvider;

/// Il tetto della cache delle tavole lette dai siti, in byte.
const int streamCacheDefaultBytes = 500 * 1024 * 1024;

/// I tetti fra cui scegliere; il minimo è il primo.
const List<int> streamCacheChoices = [100 << 20, 200 << 20, 500 << 20, 1 << 30, 2 << 30];

const String _cacheKey = 'stream.cacheBytes';
const String _prefetchKey = 'stream.prefetchOnData';

/// Sincrono, perché il lettore lo legge con `ref.read`: parte dal valore
/// predefinito e si allinea al disco appena letto.
class StreamCacheBytes extends Notifier<int> {
  @override
  int build() {
    _load();
    return streamCacheDefaultBytes;
  }

  Future<void> _load() async {
    final saved = int.tryParse(await ref.read(userRepositoryProvider).readSetting(_cacheKey) ?? '');
    if (saved != null && ref.mounted) state = saved < streamCacheChoices.first ? streamCacheChoices.first : saved;
  }

  Future<void> set(int bytes) async {
    state = bytes < streamCacheChoices.first ? streamCacheChoices.first : bytes;
    await ref.read(userRepositoryProvider).writeSetting(_cacheKey, '$state');
  }
}

final streamCacheBytesProvider = NotifierProvider<StreamCacheBytes, int>(StreamCacheBytes.new);

/// «Precarica anche con i dati»: il capitolo dopo, su una rete a consumo.
class StreamPrefetchOnData extends Notifier<bool> {
  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final saved = await ref.read(userRepositoryProvider).readSetting(_prefetchKey);
    if (saved != null && ref.mounted) state = saved == '1';
  }

  Future<void> set(bool value) async {
    state = value;
    await ref.read(userRepositoryProvider).writeSetting(_prefetchKey, value ? '1' : '0');
  }
}

final streamPrefetchOnDataProvider =
    NotifierProvider<StreamPrefetchOnData, bool>(StreamPrefetchOnData.new);

/// Il negozio dello streaming; si sostituisce nelle prove.
final siteChapterStoreProvider = Provider<SiteChapterStore?>((ref) => SiteChapterStore.instance);

/// Chiave di [streamCachedChaptersProvider]: sito, serie e capitoli da
/// controllare, separati da `\u0000` (una stringa, perché la famiglia la confronti).
String streamCachedKey(String siteId, String seriesId, Iterable<String> chapterIds) =>
    [siteId, seriesId, ...chapterIds].join('\u0000');

/// Fra i capitoli della chiave, quelli interi nella cache dello streaming.
/// Legge il disco: si calcola una volta per scheda e si invalida alla
/// chiusura del lettore, non a ogni ricostruzione di una riga.
final streamCachedChaptersProvider = FutureProvider.autoDispose.family<Set<String>, String>((ref, key) async {
  final store = ref.watch(siteChapterStoreProvider);
  if (store == null) return const {};
  final parts = key.split('\u0000');
  return {
    for (final id in parts.skip(2))
      if (store.isCachedOffline(parts[0], parts[1], id)) id,
  };
});
