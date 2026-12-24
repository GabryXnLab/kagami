/// Il server collegato: collegamento, inviti e la sua coda.
library;

import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kagami_archive/remote.dart';

import 'data/cloud.dart';
import 'data/notifications.dart';
import 'data/server_access.dart';
import 'data/server_error_text.dart';
import 'data/user_repository.dart';
import 'l10n.dart';
import 'providers.dart';

/// Il server che scarica al posto del telefono: il suo indirizzo. Sta fra
/// le impostazioni del database, quindi viaggia con backup e account come la
/// cartella di Drive: su un telefono nuovo il server è già collegato, e chi
/// chiama lo dice l'account, non il telefono.
class ServerLinkNotifier extends AsyncNotifier<ServerLink?> {
  static const String _key = 'server.link';

  @override
  Future<ServerLink?> build() async {
    final value = await ref.watch(userRepositoryProvider).readSetting(_key);
    if (value == null || value.isEmpty) return null;
    try {
      return ServerLink.fromJson(jsonDecode(value) as Map<String, Object?>);
    } on Object {
      return null;
    }
  }

  Future<void> choose(ServerLink? link) async {
    state = AsyncData(link);
    await ref
        .read(userRepositoryProvider)
        .writeSetting(_key, link == null ? '' : jsonEncode(link.toJson()));
  }

  bool _adopting = false;

  /// Il primo contatto riuscito di un collegamento di prima dei biglietti
  /// ([ServerLink.legacy]): ne salva l'id del server e di chi è, una volta,
  /// così il collegamento non resta senza accesso e un altro server non può
  /// più prenderne il posto.
  ///
  /// Il server è «mio» ([me] è l'`owner`) solo se dice di esserlo, ed è tutto
  /// ciò che si può sapere di un collegamento che non ricorda come è nato: un
  /// server che mente lo dichiara proprio. Il danno è già fatto, però: un
  /// collegamento di prima gli ha già dato il token a ogni richiesta, e
  /// `owner` non estende niente a un server nuovo, perché solo [ServerLink.fromJson]
  /// produce collegamenti `legacy` e linkServer scrive sempre il suo. Chi non
  /// dice di essere il proprio resta con `owner` vuoto («non è mio»): niente
  /// token da qui in poi. Una lettura che fallisce non scrive niente: non
  /// aver potuto chiedere non è «non è mio».
  Future<void> adopt(ServerClient client, String? me) async {
    final link = state.value;
    if (_adopting || link == null || !link.legacy || client.link.url != link.url) return;
    final email = me?.toLowerCase();
    if (email == null || email.isEmpty) return;
    _adopting = true;
    try {
      final hello = await client.hello();
      final info = await client.info();
      final mine = info.isOwner && info.owner?.toLowerCase() == email;
      if (state.value != link) return;
      await choose(ServerLink(link.url, id: hello.id, owner: mine ? email : ''));
    } on Object {
      // Non ha risposto, ha rifiutato o il client è già chiuso: si riprova al
      // prossimo contatto.
    } finally {
      _adopting = false;
    }
  }
}

final serverLinkProvider =
    AsyncNotifierProvider<ServerLinkNotifier, ServerLink?>(ServerLinkNotifier.new);

final serverAccessProvider = Provider<ServerAccess>((ref) => const ServerAccess());

/// Un client per [link] con il token dell'account di adesso.
ServerClient serverClient(Ref ref, ServerLink link) {
  final access = ref.read(serverAccessProvider);
  final client = ServerClient(link, access.idToken);
  if (link.legacy) {
    unawaited(ref.read(serverLinkProvider.notifier).adopt(client, ref.read(cloudAccountProvider).account?.email));
  }
  return client;
}

/// Gli inviti ai server degli altri per l'account con cui si è fatto
/// l'accesso: letti all'avvio, quando l'app torna in primo piano e quando il
/// canale in tempo reale dice che qualcosa è cambiato. Una lettura fallita
/// lascia l'elenco di prima (non è «nessun invito»); un backend senza la
/// tabella vuol dire funzione non disponibile, e non si riprova.
final serverInvitesProvider = StreamProvider<List<ServerInvite>>((ref) {
  final email = ref.watch(cloudAccountProvider.select((status) => status.account?.email));
  if (!cloudAvailable || email == null || email.isEmpty) return Stream.value(const []);
  final resumed = StreamController<void>();
  final lifecycle = AppLifecycleListener(onResume: () => resumed.add(null));
  ref.onDispose(() {
    lifecycle.dispose();
    unawaited(resumed.close());
  });
  return watchServerInvites(ref.watch(serverAccessProvider), email, resumed: resumed.stream);
});

/// Dà notizia di un invito una volta sola: gli id già annunciati stanno fra
/// le impostazioni, così un secondo telefono con lo stesso account non
/// ripete la notifica dopo la sincronizzazione.
Future<void> announceServerInvites(UserRepository user, List<ServerInvite> invites, {String? linked}) async {
  const key = 'server.invites.seen';
  final seen = {...(await user.readSetting(key) ?? '').split(',').where((id) => id.isNotEmpty)};
  final fresh = [for (final invite in invites) if (!seen.contains(invite.id) && invite.url != linked) invite];
  if (fresh.isEmpty) return;
  for (final invite in fresh) {
    await ArrivalNotifications.instance.invite(
      invite.id,
      title: currentL10n().dataServerInviteTitle(invite.sender),
      text: currentL10n().dataServerInviteText(invite.serverName),
    );
  }
  await user.writeSetting(key, {...seen, for (final invite in fresh) invite.id}.join(','));
}

/// Avvisa, una volta sola, che l'accesso al server di un altro scade fra
/// meno di tre giorni. L'id sta fra le impostazioni (server e data insieme: un
/// rinnovo ne fa un altro), come per gli inviti. L'app lo controlla quando
/// legge il server, non ad app chiusa.
Future<void> announceAccessExpiry(UserRepository user, ServerInfo info, ServerLink link, {DateTime? now}) async {
  final expiresAt = info.expiresAt;
  if (info.isOwner || info.expired || expiresAt == null) return;
  if (expiresAt.difference(now ?? DateTime.now()) > const Duration(days: 3)) return;
  const key = 'server.expiry.seen';
  final id = '${link.url}@${expiresAt.toUtc().toIso8601String()}';
  final seen = {...(await user.readSetting(key) ?? '').split(',').where((id) => id.isNotEmpty)};
  if (seen.contains(id)) return;
  final l10n = currentL10n();
  await ArrivalNotifications.instance.invite(
    'expiry-${id.hashCode}',
    title: l10n.dataServerExpiryTitle(info.name),
    text: l10n.dataServerExpiryText(expiresAt.toLocal()),
  );
  await user.writeSetting(key, {...seen, id}.join(','));
}

/// Il server come lo mostra «Scarica un manga».
class RemoteArchiveView {
  const RemoteArchiveView({
    this.link,
    this.info,
    this.queue = const RemoteQueue(),
    this.ongoing = const [],
    this.users = const [],
    this.error,
    this.unauthorized = false,
  });

  final ServerLink? link;

  /// L'ultima presentazione del server; `null` finché non ha risposto.
  final ServerInfo? info;
  final RemoteQueue queue;
  final List<RemoteSeries> ongoing;

  /// Gli account ammessi, solo per il proprietario.
  final List<ServerUser> users;

  /// Perché l'ultima richiesta non è andata, se non è andata.
  final String? error;
  final bool unauthorized;

  /// Se gli si possono mandare lavori adesso.
  bool get ready => error == null && (info?.ready ?? false);

  RemoteArchiveView copyWith({
    ServerInfo? info,
    RemoteQueue? queue,
    List<RemoteSeries>? ongoing,
    List<ServerUser>? users,
    String? error,
    bool clearError = false,
    bool? unauthorized,
  }) =>
      RemoteArchiveView(
        link: link,
        info: info ?? this.info,
        queue: queue ?? this.queue,
        ongoing: ongoing ?? this.ongoing,
        users: users ?? this.users,
        error: clearError ? null : error ?? this.error,
        unauthorized: unauthorized ?? this.unauthorized,
      );
}

/// Chiede al server a che punto è, ogni tre secondi finché la schermata è
/// aperta. Il server non spinge niente: un canale aperto apposta terrebbe
/// sveglia la radio anche a schermata chiusa, e chi guarda la coda la guarda
/// da qui.
class RemoteArchiveController extends Notifier<RemoteArchiveView> {
  ServerClient? _client;
  Timer? _timer;
  int _tick = 0;
  String? _lastOutcome;

  @override
  RemoteArchiveView build() {
    final link = ref.watch(serverLinkProvider).value;
    if (link == null) return const RemoteArchiveView();
    // Un altro account è un altro utente per il server: coda, Drive e
    // permessi si rileggono da capo.
    final email = ref.watch(cloudAccountProvider.select((status) => status.account?.email));
    if (email == null) {
      return RemoteArchiveView(link: link, error: currentL10n().dataServerSignInRequired, unauthorized: true);
    }
    final client = _client = serverClient(ref, link);
    // Cambiando chi controlla, il controllo del server va riletto.
    ref.listen(archiveEngineProvider, (_, _) => unawaited(refresh(full: true)));
    _tick = 0;
    _lastOutcome = null;
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => unawaited(refresh()));
    ref.onDispose(() {
      _timer?.cancel();
      client.close();
      if (identical(_client, client)) _client = null;
    });
    unawaited(refresh(full: true));
    return RemoteArchiveView(link: link);
  }

  /// La coda sempre; presentazione, serie in corso e utenti ogni mezzo
  /// minuto, o dopo un gesto che le cambia.
  Future<void> refresh({bool full = false}) async {
    final client = _client;
    if (client == null) return;
    final every = full || _tick++ % 10 == 0;
    try {
      // Scaduto, il server risponde `403 expired` a quasi tutto: la
      // presentazione si chiede ogni volta, per accorgersi del rinnovo.
      final info = every || state.info == null || state.info!.expired ? await client.info() : null;
      if (info != null) unawaited(announceAccessExpiry(ref.read(userRepositoryProvider), info, client.link));
      if (info != null && info.expired) {
        if (!ref.mounted || client != _client) return;
        state = state.copyWith(info: info, error: currentL10n().serverAccessExpired, unauthorized: false);
        return;
      }
      final queue = await client.queue();
      final ongoing = every ? await client.ongoing() : null;
      final users = every && (info ?? state.info)?.isOwner == true ? await client.users() : null;
      if (!ref.mounted || client != _client) return;
      // Una serie finita sul server è su Drive: la libreria si rilegge.
      final latest = queue.history.firstOrNull;
      final marker = latest == null ? '' : '${latest.finishedAt}';
      if (_lastOutcome != null && marker != _lastOutcome) {
        ref.read(driveRepositoryProvider)?.refresh();
        ref.invalidate(libraryCatalogProvider);
      }
      _lastOutcome = marker;
      final aligned = info == null ? null : await _align(client, info);
      if (!ref.mounted || client != _client) return;
      state = state.copyWith(
        info: aligned,
        queue: queue,
        ongoing: ongoing,
        users: users,
        clearError: true,
        unauthorized: false,
      );
    } on ServerException catch (error) {
      if (!ref.mounted || client != _client) return;
      // Scaduto da un attimo: la presentazione, che passa anche da scaduti,
      // lo dice con i suoi dati.
      if (error is ServerExpired) unawaited(refresh(full: true));
      state = state.copyWith(
        error: serverErrorText(error),
        unauthorized: error is ServerUnauthorized || error is ServerForbidden,
      );
    }
  }

  ServerClient get _live => _client ?? (throw ServerException(state.error ?? currentL10n().dataServerNotLinked));

  Future<RemoteJob> enqueue({
    required String url,
    required String title,
    String? start,
    Set<String>? ids,
    int? delayMs,
    String? snapshot,
    int? ahead,
  }) async {
    final job = await _live.enqueue(
      url: url,
      title: title,
      start: start,
      ids: ids,
      delayMs: delayMs,
      snapshot: snapshot,
      ahead: ahead,
    );
    await refresh();
    return job;
  }

  Future<void> cancel(RemoteJob job) async {
    await _live.cancel(job.id);
    await refresh();
  }

  Future<void> clearHistory() async {
    await _live.clearHistory();
    await refresh();
  }

  /// Smette di seguire la serie: il server la dimentica e il controllo
  /// automatico, di chiunque sia, non la guarda più.
  Future<void> forget(RemoteSeries series) async {
    await _live.forget(series.key);
    await ref.read(unfollowedProvider.notifier).unfollow(series.key);
    await refresh(full: true);
  }

  Future<void> check() => _live.check();

  /// L'ora del controllo quotidiano del server per questo account; acceso o
  /// spento lo decide [archiveEngineProvider].
  Future<void> configureCheck({required int minutes}) async {
    final check = await _live.configureCheck(minutes: minutes);
    final info = state.info?.withCheck(check);
    if (info == null) return;
    state = state.copyWith(info: info);
  }

  /// Il controllo del server segue [archiveEngineProvider]: acceso se le
  /// serie le controlla lui, spento se le controlla il telefono. Si rimette
  /// in riga qui se la scelta è cambiata senza che il server rispondesse.
  Future<ServerInfo> _align(ServerClient client, ServerInfo info) async {
    final check = await alignServerCheck(
      client,
      ref.read(archiveEngineProvider),
      ref.read(unfollowedProvider).value ?? const {},
      check: info.check,
      knowsUnfollowed: info.unfollowed,
    );
    return check == null ? info : info.withCheck(check);
  }

  /// Dice al server di scrivere nella cartella di Drive che legge l'app.
  Future<void> useFolder(DriveFolder folder) async {
    final chosen = await _live.chooseFolder(folder.id);
    final info = state.info;
    if (info != null) {
      state = state.copyWith(info: info.withDrive(authorized: info.driveAuthorized, id: chosen.id, name: chosen.name));
    }
    await refresh(full: true);
  }

  /// Ammette un account e lo avvisa: l'invito lo trova la sua app. Con
  /// [expiresAt] l'accesso scade (il server deve saperlo: `expiry`).
  Future<void> addUser(String email, {DateTime? expiresAt}) async {
    final user = await _live.addUser(email, expiresAt: expiresAt);
    await refresh(full: true);
    final link = state.link;
    if (link == null) return;
    try {
      await ref
          .read(serverAccessProvider)
          .invite(to: user.email, url: link.url, serverName: state.info?.name ?? 'Kagami Server');
    } on Exception {
      throw ServerException(currentL10n().dataServerUserNotNotified(user.email, link.url.toString()));
    }
  }

  /// Cambia la scadenza di un account; `null` la toglie. Un accesso scaduto riparte.
  Future<void> renewUser(ServerUser user, DateTime? expiresAt) async {
    await _live.renewUser(user.email, expiresAt);
    await refresh(full: true);
  }

  Future<void> removeUser(ServerUser user) async {
    await _live.removeUser(user.email);
    await refresh(full: true);
    final link = state.link;
    if (link == null) return;
    try {
      await ref.read(serverAccessProvider).withdraw(user.email, link.url);
    } on Exception {
      // L'invito rimasto non apre niente: il server non lo ammette più.
    }
  }

  /// Scollega il server da questo account. Chi non è il proprietario gli
  /// fa anche dimenticare il suo Drive e la sua coda; il proprietario no,
  /// perché il suo permesso è quello del comando di avvio.
  Future<void> unlink() async {
    final client = _client;
    if (client != null && state.info?.isOwner == false) {
      try {
        await client.forgetDrive();
      } on ServerException {
        // Anche spento o irraggiungibile il server si scollega: il permesso
        // lo si può togliere anche da myaccount.google.com.
      }
    }
    await ref.read(serverLinkProvider.notifier).choose(null);
  }
}

final remoteArchiveProvider =
    NotifierProvider.autoDispose<RemoteArchiveController, RemoteArchiveView>(
  RemoteArchiveController.new,
);
