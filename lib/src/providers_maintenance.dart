/// I lavori che tengono in ordine i dati quando la libreria cambia.
library;

import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kagami_archive/stores.dart' show LocalStore;

import 'data/adoption.dart';
import 'data/drive_library.dart';
import 'data/library.dart';
import 'data/library_repository.dart';
import 'data/library_view.dart';
import 'format/reading.dart';
import 'providers.dart';

/// Riempie le raccolte con regole man mano che la libreria e lo stato
/// cambiano. Aspetta che la libreria sia letta: prima di allora non sa quali
/// serie ci sono, e non deve scambiare «non so» per «non c'è».
class CollectionAutoFill extends Notifier<void> {
  Timer? _soon;

  @override
  void build() {
    ref.listen(librarySignalsProvider, (_, _) => _schedule());
    ref.listen(readingProvider, (_, _) => _schedule());
    ref.onDispose(() => _soon?.cancel());
  }

  void _schedule() {
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 1), () => unawaited(_run()));
  }

  Future<void> _run() async {
    if (ref.read(libraryIndexProvider).value == null) return;
    final reading = ref.read(readingProvider).value;
    if (reading == null) return;
    final library = ref.read(librarySignalsProvider);
    var changed = false;
    final next = <Collection>[];
    for (final collection in reading.collections) {
      final synced = collection.rules.isEmpty && collection.autoKeys.isEmpty
          ? collection
          : syncAutoMembers(collection, library);
      if (!identical(synced, collection)) changed = true;
      next.add(synced);
    }
    if (!changed) return;
    await ref.read(readingProvider.notifier).replaceCollectionsAuto(next);
  }
}

final collectionAutoFillProvider =
    NotifierProvider<CollectionAutoFill, void>(CollectionAutoFill.new);

/// Porta i dati personali dalle chiavi vecchie di una serie adottata da chi
/// archivia a quella nuova (`adoptFormerKeys`) ogni volta che la libreria si
/// ricarica. Aspetta un catalogo senza avvisi: con una sorgente che non ha
/// risposto la riga adottata potrebbe mancare, e «non so» non è «non c'è».
class IdentityAdoption extends Notifier<void> {
  Future<void> _work = Future.value();

  @override
  void build() {
    ref.listen(libraryCatalogProvider, (_, next) {
      final catalog = next.value;
      if (catalog == null || catalog.notices.isNotEmpty) return;
      _work = _work.then((_) => _run(catalog)).catchError((Object _) {});
    }, fireImmediately: true);
  }

  Future<void> _run(LibraryCatalog catalog) async {
    final library = ref.read(libraryProvider);
    if (library == null) return;
    // Prima i file sul telefono, poi i dati: le due cose non dipendono l'una
    // dall'altra, ma un catalogo riletto deve trovare le copie già al loro posto.
    final drive = library.shelves.whereType<DriveRepository>().firstOrNull;
    var copies = 0;
    if (drive != null) {
      for (final phone in library.shelves.whereType<LibraryRepository>()) {
        copies += await adoptDownloadedCopies(
          series: catalog.index.series,
          phone: phone,
          storeOf: () => LocalStore(phone.root, hideFromGallery: !phone.private),
          fresh: (entry) async {
            try {
              final text = await drive.seriesText(entry, 'series.json');
              final data = text == null ? null : jsonDecode(text);
              return data is Map<String, Object?> ? data : null;
            } on Exception {
              return null;
            }
          },
        );
      }
    }
    final repository = ref.read(userRepositoryProvider);
    final moved = await adoptFormerKeys(
      series: catalog.index.series,
      keysWithData: repository.keysWithData,
      loadIndex: (entry) async => (await library.loadSeries(
        entry,
        catalog.holders[entry.key] ?? const <LibraryShelf>[],
      ))
          ?.index,
      move: (from, to, chapters) =>
          ref.read(readingProvider.notifier).moveSeries(from, to, chapters: chapters),
      keep: ownedKeys(catalog),
    );
    if (moved > 0) ref.invalidate(seriesActivityProvider);
    if (copies > 0) ref.invalidate(libraryCatalogProvider);
  }
}

final identityAdoptionProvider = NotifierProvider<IdentityAdoption, void>(IdentityAdoption.new);
