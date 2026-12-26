/// Chi scarica e chi controlla (telefono o server) e ciò che il controllo trova.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kagami_archive/health.dart' show SiteHealth;
import 'package:kagami_archive/jobs.dart';
import 'package:kagami_archive/remote.dart';

import 'archive/device.dart';
import 'data/cloud.dart';
import 'data/catalog_sync.dart' show catalogProvider;
import 'data/user_sites.dart' show noServerSites, serverCatalogOlder, serverSitesProvider;
import 'providers.dart';

/// Chi scarica e chi controlla: le serie nuove, «man mano» e il controllo
/// delle serie seguite li fa tutti il server collegato o tutti il telefono,
/// mai metà e metà — due controlli sulla stessa cartella di Drive
/// scaricherebbero due volte gli stessi capitoli.
enum ArchiveEngine { phone, server }

/// La scelta dell'utente, fra le impostazioni del database come il
/// collegamento al server; `null` finché non l'ha fatta.
class ArchiveEngineNotifier extends AsyncNotifier<ArchiveEngine?> {
  static const String _key = 'archive.engine';

  @override
  Future<ArchiveEngine?> build() async {
    final value = await ref.watch(userRepositoryProvider).readSetting(_key);
    return ArchiveEngine.values.where((engine) => engine.name == value).firstOrNull;
  }

  Future<void> choose(ArchiveEngine engine) async {
    state = AsyncData(engine);
    await ref.read(userRepositoryProvider).writeSetting(_key, engine.name);
  }
}

final archiveEngineChoiceProvider =
    AsyncNotifierProvider<ArchiveEngineNotifier, ArchiveEngine?>(ArchiveEngineNotifier.new);

/// Chi scarica e controlla adesso: il server solo se è collegato. Senza una
/// scelta fatta, il server collegato, come prima che ci fosse la scelta.
final archiveEngineProvider = Provider<ArchiveEngine>((ref) {
  if (ref.watch(serverLinkProvider).value == null) return ArchiveEngine.phone;
  return ref.watch(archiveEngineChoiceProvider).value ?? ArchiveEngine.server;
});

/// Le serie che l'utente ha smesso di seguire («Smetti di seguire»): il
/// controllo automatico non le guarda più, da qualunque parte giri. Stanno
/// fra le impostazioni del database, quindi in backup e account; al server
/// le porta [ArchiveEngineSync]. Riscaricare la serie la fa seguire di nuovo.
class UnfollowedNotifier extends AsyncNotifier<Set<String>> {
  static const String _key = 'archive.unfollowed';

  @override
  Future<Set<String>> build() async {
    final value = await ref.watch(userRepositoryProvider).readSetting(_key);
    if (value == null || value.isEmpty) return const {};
    try {
      return {...(jsonDecode(value) as List).whereType<String>()};
    } on FormatException {
      return const {};
    }
  }

  Future<void> unfollow(String key) async => _write({...await future, key});

  Future<void> follow(String key) async {
    final current = await future;
    if (current.contains(key)) await _write({...current}..remove(key));
  }

  Future<void> _write(Set<String> keys) async {
    state = AsyncData(keys);
    await ref.read(userRepositoryProvider).writeSetting(_key, jsonEncode([...keys]));
  }
}

final unfollowedProvider = AsyncNotifierProvider<UnfollowedNotifier, Set<String>>(UnfollowedNotifier.new);

/// L'ora del controllo quotidiano del telefono per chi non l'ha scelta: il
/// controllo c'è sempre, come quello del server.
const int defaultCheckMinutes = 4 * 60;

/// Ciò che decide il controllo, quando tutto è letto: prima, il server di
/// partenza e l'elenco vuoto sono solo ipotesi.
typedef _CheckPlan = ({
  ArchiveEngine engine,
  bool serverHasUserSites,
  bool serverCatalogOlder,
  Set<String> unfollowed,
  String? driveFolder,
  String? localRoot,
  ServerLink? link,
});

final _checkPlanProvider = Provider<_CheckPlan?>((ref) {
  final unfollowed = ref.watch(unfollowedProvider);
  if (ref.watch(serverLinkProvider).isLoading ||
      ref.watch(archiveEngineChoiceProvider).isLoading ||
      ref.watch(driveFolderProvider).isLoading ||
      unfollowed.isLoading) {
    return null;
  }
  final signedIn = ref.watch(cloudAccountProvider.select((status) => status.signedIn));
  return (
    engine: ref.watch(archiveEngineProvider),
    // Finché non risponde è «no»: quei siti restano al telefono ([serverSitesProvider]).
    serverHasUserSites: (ref.watch(serverSitesProvider).value ?? noServerSites).userSites,
    serverCatalogOlder: serverCatalogOlder(
      ref.watch(serverSitesProvider).value ?? noServerSites,
      ref.watch(catalogProvider).serial,
    ),
    unfollowed: unfollowed.value ?? const {},
    // La cartella può arrivare da un backup anche in una build senza
    // backend, dove Drive non si può aprire.
    driveFolder: cloudAvailable && signedIn ? ref.watch(driveFolderProvider).value?.id : null,
    localRoot: ref.watch(libraryRootProvider),
    // Il collegamento cambia quando il primo contatto lo adotta: il file del controllo va riscritto.
    link: ref.watch(serverLinkProvider).value,
  );
});

/// Porta la scelta di chi controlla dove la leggono quelli che non hanno il
/// database: il file del controllo del telefono, letto anche ad app chiusa
/// ([ArchiveFiles.writeScope]), la catena del controllo quotidiano e,
/// quando cambia, il controllo del server con le serie escluse. Vive
/// accanto alla shell.
class ArchiveEngineSync extends Notifier<void> {
  @override
  void build() {
    ref.listen(_checkPlanProvider, (previous, plan) {
      if (plan == null) return;
      final changed = previous != null &&
          (previous.engine != plan.engine || !const SetEquality<String>().equals(previous.unfollowed, plan.unfollowed));
      unawaited(_apply(plan, changed: changed));
    }, fireImmediately: true);
  }

  Future<void> _apply(_CheckPlan plan, {required bool changed}) async {
    final files = ref.read(archiveFilesProvider);
    final server = plan.engine == ArchiveEngine.server;
    final link = ref.read(serverLinkProvider).value;
    await files.writeScope(CheckScope(
      toServer: server,
      driveFolder: plan.driveFolder,
      localRoot: plan.localRoot,
      unfollowed: plan.unfollowed,
      userSitesOnPhone: server && !plan.serverHasUserSites,
      catalogOnPhone: server && plan.serverCatalogOlder,
      server: server ? link?.url.toString() : null,
      serverId: server ? link?.id : null,
      serverOwner: server ? link?.owner : null,
    ));
    // Il controllo del telefono si accoda da solo giorno dopo giorno; se un
    // giro è morto prima di farlo, la catena si rimette qui. Con il server
    // il giro resta, ma chiede solo al server quali serie aspettano la
    // verifica: due ore dopo, perché trovi il controllo della notte già
    // fatto quando le ore dei due coincidono, come di partenza.
    final settings = await files.settings();
    final minutes = settings.minutes ?? defaultCheckMinutes;
    await const ArchiveScheduler().apply(
      CheckSettings(minutes: server ? (minutes + 120) % (24 * 60) : minutes, wifiOnly: settings.wifiOnly),
      keep: !changed,
    );
    if (!changed || link == null) return;
    final client = serverClient(ref, link);
    try {
      await alignServerCheck(client, plan.engine, plan.unfollowed);
    } on ServerException {
      // Lo rimette in riga la schermata del server, alla prossima apertura.
    } on IOException {
      // Lo stesso, senza rete.
    } finally {
      client.close();
    }
  }
}

final archiveEngineSyncProvider = NotifierProvider<ArchiveEngineSync, void>(ArchiveEngineSync.new);

/// La salute dei siti, da chi controlla: il file del telefono o la risposta
/// del server. `null` se non si è potuto chiedere (server spento, senza
/// rete): non è «tutti sani», e chi propone di riparare un sito tornato
/// sano non deve scambiarlo per tale.
final siteHealthProvider = FutureProvider.autoDispose<Map<String, SiteHealth>?>((ref) async {
  if (ref.watch(archiveEngineProvider) == ArchiveEngine.phone) {
    return ref.watch(archiveFilesProvider).health.load();
  }
  final link = ref.watch(serverLinkProvider).value;
  if (link == null) return null;
  final client = serverClient(ref, link);
  try {
    return (await client.info()).check.sites;
  } on ServerException {
    return null;
  } on IOException {
    return null;
  } finally {
    client.close();
  }
});

/// I siti rotti (`ProviderChanged`, o tutte le serie che falliscono), da chi
/// controlla.
final brokenSitesProvider = FutureProvider.autoDispose<Map<String, SiteHealth>>((ref) async {
  final sites = await ref.watch(siteHealthProvider.future) ?? const <String, SiteHealth>{};
  return {for (final MapEntry(:key, :value) in sites.entries) if (value.broken) key: value};
});

/// Le serie che il controllo ha trovato ferme alla verifica di un sito, da
/// chi controlla: il file del telefono o, con il server, la sua risposta.
/// Un server che non sa dirlo (`verify`) non ne ha.
final gatedSeriesProvider = FutureProvider.autoDispose<List<GatedSeries>>((ref) async {
  if (ref.watch(archiveEngineProvider) == ArchiveEngine.phone) {
    return ref.watch(archiveFilesProvider).gated();
  }
  final link = ref.watch(serverLinkProvider).value;
  if (link == null) return const [];
  final client = serverClient(ref, link);
  try {
    final info = await client.info();
    return info.verify ? info.check.gated : const [];
  } on ServerException {
    return const [];
  } on IOException {
    return const [];
  } finally {
    client.close();
  }
});

/// Accende o spegne il controllo quotidiano del server secondo [engine] e
/// gli dà le serie escluse, se non è già così ([check], com'è adesso). Con il
/// server controlla tutta la libreria su Drive, perché anche le serie
/// scaricate dal telefono le segue lui. Un server che non conosce
/// `unfollowed` ([knowsUnfollowed] falso) l'elenco lo ignora: non glielo si
/// ripete a ogni giro.
Future<RemoteCheck?> alignServerCheck(
  ServerClient client,
  ArchiveEngine engine,
  Set<String> unfollowed, {
  RemoteCheck? check,
  bool knowsUnfollowed = true,
}) async {
  final server = engine == ArchiveEngine.server;
  final same = !knowsUnfollowed || const SetEquality<String>().equals(check?.unfollowed, unfollowed);
  if (check != null && same && (server ? check.enabled && check.library : !check.enabled)) return null;
  return client.configureCheck(enabled: server, library: server ? true : null, unfollowed: unfollowed);
}
