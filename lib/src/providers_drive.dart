/// Drive: la cartella scelta, l'accesso, la cache delle tavole e il repository.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import 'data/cloud.dart';
import 'data/drive.dart';
import 'data/drive_library.dart';
import 'data/drive_ownership.dart';
import 'data/library.dart';
import 'data/network.dart';
import 'data/sources/remote_router.dart';
import 'providers.dart';

/// La cartella di Drive che contiene la libreria, come la si mostra.
class DriveFolder {
  const DriveFolder({required this.id, required this.name});

  factory DriveFolder.parse(String value) {
    final json = jsonDecode(value) as Map<String, Object?>;
    return DriveFolder(id: json['id'] as String, name: json['name'] as String);
  }

  final String id;
  final String name;

  String encode() => jsonEncode({'id': id, 'name': name});
}

/// La cartella di Drive scelta. Sta fra le impostazioni del database, non
/// fra le preferenze del telefono: così viaggia con il backup e con
/// l'account, e su un telefono nuovo la libreria compare al primo accesso.
class DriveFolderNotifier extends AsyncNotifier<DriveFolder?> {
  static const String _key = 'drive.folder';

  @override
  Future<DriveFolder?> build() async {
    final value = await ref.watch(userRepositoryProvider).readSetting(_key);
    if (value == null || value.isEmpty) return null;
    try {
      return DriveFolder.parse(value);
    } on FormatException {
      return null;
    }
  }

  Future<void> choose(DriveFolder? folder) async {
    state = AsyncData(folder);
    await ref
        .read(userRepositoryProvider)
        .writeSetting(_key, folder?.encode() ?? '');
  }
}

final driveFolderProvider =
    AsyncNotifierProvider<DriveFolderNotifier, DriveFolder?>(
  DriveFolderNotifier.new,
);

final driveAuthProvider = Provider<DriveAuth>(
  (ref) => DriveAuth(account: () => ref.read(cloudAccountProvider).account?.email),
);

/// Quanto spazio possono occupare le tavole lette da Drive.
class DriveCacheLimit extends AsyncNotifier<int> {
  static const String _key = 'drive.cacheLimit';

  /// Un gigabyte: una quarantina di capitoli di webtoon. Con i capitoli
  /// finiti che se ne vanno da soli dopo tre giorni, quello che resta è il
  /// seguito delle serie a metà e poco altro, e ci sta largo.
  static const int standard = 1 << 30;

  @override
  Future<int> build() async =>
      int.tryParse(
        await ref.watch(userRepositoryProvider).readSetting(_key) ?? '',
      ) ??
      standard;

  Future<void> set(int bytes) async {
    state = AsyncData(bytes);
    await ref.read(userRepositoryProvider).writeSetting(_key, '$bytes');
    await ref.read(driveFileCacheProvider).setLimit(bytes);
  }
}

final driveCacheLimitProvider =
    AsyncNotifierProvider<DriveCacheLimit, int>(DriveCacheLimit.new);

/// Una cache sola per tutta la vita dell'app: il conto dei byte sta in
/// memoria, e due istanze se lo contenderebbero.
final driveFileCacheProvider = Provider<DriveFileCache>((ref) {
  final directories = ref.watch(appDirectoriesProvider);
  final cache = DriveFileCache(
    Directory(p.join(directories.cache, 'drive')),
    limitBytes: DriveCacheLimit.standard,
  );
  ref.listen(
    driveCacheLimitProvider,
    (_, limit) => limit.whenData(cache.setLimit),
    fireImmediately: true,
  );
  unawaited(cache.ready());
  return cache;
});

/// Chi smista gli indirizzi remoti fra il Drive dell'account e le altre
/// sorgenti: uno per l'app, ed è lui il [RemoteFiles] che lettore e copertine
/// trovano. Nasce quando la prima sorgente remota si collega.
final remoteRouterProvider = Provider<RemoteRouter>((ref) {
  final router = RemoteRouter();
  RemoteFiles.instance = router;
  ref.onDispose(() {
    if (identical(RemoteFiles.instance, router)) RemoteFiles.instance = null;
  });
  return router;
});

/// La libreria su Drive, quando c'è un account e una cartella.
final driveRepositoryProvider = Provider<DriveRepository?>((ref) {
  if (!cloudAvailable) return null;
  final signedIn = ref.watch(cloudAccountProvider.select((s) => s.signedIn));
  // Solo l'id: la sincronizzazione d'avvio rilegge la cartella dal database,
  // e un oggetto nuovo per la stessa cartella rifarebbe il repository —
  // cioè la libreria di Drive riletta da zero a ogni apertura.
  final folderId =
      ref.watch(driveFolderProvider.select((folder) => folder.value?.id));
  if (!signedIn || folderId == null) return null;
  final auth = ref.watch(driveAuthProvider);
  final client = DriveClient(auth.token, network: NetworkMonitor.instance);
  final repository = DriveRepository(
    client: client,
    folderId: folderId,
    stateDirectory: p.join(ref.watch(appDirectoriesProvider).support, 'drive'),
    files: ref.watch(driveFileCacheProvider),
  );
  final files = DriveFiles(repository);
  final router = ref.watch(remoteRouterProvider)..primary = files;
  // La cache sa cosa buttare solo sapendo cosa si è letto. Lo stato si
  // pubblica all'avvio e uscendo dal lettore — mai mentre si scorre — ed è
  // il momento giusto per rifare i conti.
  ref.listen(readingProvider, (_, reading) {
    final data = reading.value;
    if (data == null) return;
    unawaited(files.sweep((series, chapter) {
      final state = data.of(series);
      final finished = state.readChapters.contains(chapter);
      return (
        finished: finished,
        resumePage: finished ? null : state.positions[chapter]?.page,
      );
    }));
  }, fireImmediately: true);
  ref.onDispose(() {
    if (identical(router.primary, files)) router.primary = null;
    files.dispose();
    client.close();
  });
  return repository;
});

final driveFilesProvider = Provider<DriveFiles?>((ref) {
  ref.watch(driveRepositoryProvider);
  final files = ref.watch(remoteRouterProvider).primary;
  return files is DriveFiles ? files : null;
});

/// Se la cartella della libreria su Drive è dell'account: Kagami vi cancella
/// solo allora (FASE-5b §5). `null` senza Drive o se Drive non ha risposto:
/// niente cancellazioni su Drive, e la pulizia lo richiede al giro dopo.
final driveFolderOwnedProvider = FutureProvider<bool?>((ref) async {
  final drive = ref.watch(driveRepositoryProvider);
  if (drive == null) return null;
  final users = ref.watch(userRepositoryProvider);
  return resolveFolderOwnership(
    folderId: drive.folderId,
    stored: await users.readSetting(driveFolderOwnedKey),
    ask: drive.client.owned,
    save: (value) => users.writeSetting(driveFolderOwnedKey, value),
  );
});
