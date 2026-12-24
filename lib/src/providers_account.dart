/// Copie di sicurezza, account e sincronizzazione dei dati personali.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/backend.dart';
import 'data/backup.dart';
import 'data/backup_folder.dart' show BackupFolderChosen;
import 'data/cloud.dart';
import 'data/db/account_databases.dart' show AccountSlots;
import 'data/reader_store.dart';
import 'providers_backup.dart' show backupFolderProvider;
import 'providers.dart';

/// Lo slot le cui copie si fanno e si elencano: quello del database.
final backupSlotProvider = Provider<String>((ref) => ref.watch(databaseSlotProvider));

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(databaseProvider)),
);

/// Copia automatica nello spazio dell'app (mai nella libreria, che si
/// condivide). È accesa di suo: protegge da una fusione o un ripristino
/// sbagliati, non dalla perdita del telefono, che è compito dell'account o di
/// «Esporta».
class AutoBackup extends AsyncNotifier<bool> {
  static const String _key = 'backup.auto';

  @override
  Future<bool> build() async =>
      await ref.watch(userRepositoryProvider).readSetting(_key) != 'false';

  Future<void> set(bool value) async {
    state = AsyncData(value);
    await ref.read(userRepositoryProvider).writeSetting(_key, '$value');
  }
}

final autoBackupProvider =
    AsyncNotifierProvider<AutoBackup, bool>(AutoBackup.new);

/// Fa la copia se è ora di farla. Si guarda una volta all'avvio: è un lavoro
/// da qualche centinaio di kilobyte, non una cosa da ripetere.
final autoBackupRunProvider = FutureProvider<void>((ref) async {
  if (!await ref.watch(autoBackupProvider.future)) return;
  final folder = await ref.watch(backupFolderProvider.future);
  await ref.watch(backupServiceProvider).autoBackup(
        ref.watch(appDirectoriesProvider).support,
        slot: ref.watch(backupSlotProvider),
        extraDirectory: folder is BackupFolderChosen ? folder.path : null,
      );
});

/// L'accesso con Google e il viaggio dei dati personali.
final cloudAuthProvider = Provider<CloudAuth>((ref) => const CloudAuth());

/// La riga del lettore nel backend.
final readerStoreProvider = Provider<ReaderStore>((ref) => SupabaseReaderStore(backend));

final cloudSyncProvider = Provider<CloudSync>((ref) {
  final auth = ref.watch(cloudAuthProvider);
  return CloudSync(
    ref.watch(backupServiceProvider),
    ref.watch(userRepositoryProvider),
    ref.watch(readerStoreProvider),
    slot: ref.watch(databaseSlotProvider),
    sessionUid: () => auth.current?.id,
  );
});

/// Chi ha fatto l'accesso, e com'è andata l'ultima sincronizzazione.
///
/// La sincronizzazione avviene in tre momenti e nessun altro: all'avvio,
/// quando si esce dall'app, e quando la si chiede. Un'app che manda su i dati
/// a ogni pagina girata terrebbe la radio accesa per tutta la lettura, che è
/// il modo più rapido di trasformare un lettore in un consumo di batteria.
class CloudAccountNotifier extends Notifier<CloudStatus> {
  @override
  CloudStatus build() {
    if (!cloudAvailable) return const CloudStatus();
    final auth = ref.watch(cloudAuthProvider);
    final subscription = auth.changes().listen(
          (account) => state = account == null
              ? const CloudStatus()
              : state.copyWith(account: account),
        );
    ref.onDispose(subscription.cancel);
    unawaited(_restoreLastSync());
    return CloudStatus(account: auth.current);
  }

  Future<void> _restoreLastSync() async {
    final last = await ref.read(cloudSyncProvider).lastSync();
    if (last != null) state = state.copyWith(lastSyncAt: last);
  }

  Future<void> signIn() async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final account = await ref.read(cloudAuthProvider).signIn();
      if (account == null) {
        state = state.copyWith(busy: false);
        return;
      }
      // Un altro account fa cambiare slot e smontare questo contenitore; se
      // è ancora qui, la guardia di `CloudSync` non manda il suo file nella
      // riga del nuovo account.
      if (!ref.mounted) return;
      state = state.copyWith(account: account);
      await _run();
    } on Exception catch (error) {
      if (ref.mounted) state = state.copyWith(busy: false, error: cloudMessage(error));
    }
  }

  /// Uscire manda su quello che si ha prima di dimenticare chi si era:
  /// altrimenti l'ultima lettura resterebbe su un telefono solo. Poi si torna
  /// ai dati dell'uso senza account, che smonta questo contenitore. Vale anche
  /// con la sessione persa: lì non si manda su niente e si cambia solo slot.
  Future<void> signOut() async {
    final slots = ref.read(accountSlotsProvider);
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(cloudSyncProvider).sync();
    } on Exception catch (_) {
      // Uscire deve riuscire anche senza rete: i dati restano qui, e la
      // prossima sincronizzazione li ritroverà.
    }
    await _leave(slots);
  }

  Future<void> _leave(AccountSlots slots) async {
    await ref.read(cloudAuthProvider).signOut();
    ref.read(driveAuthProvider).forget();
    state = const CloudStatus();
    await slots.leave();
  }

  Future<void> syncNow() => _run();

  /// Per quando l'app passa in secondo piano: se ne sta già facendo una, è
  /// quella a mandare su i dati.
  Future<void> pushNow() async {
    if (!state.signedIn || state.busy) return;
    await _run();
  }

  /// Smette di tenerne copia: la riga in rete sparisce e l'accesso si chiude.
  /// I dati di questo telefono non si toccano.
  Future<void> forget() async {
    final slots = ref.read(accountSlotsProvider);
    state = state.copyWith(busy: true, clearError: true);
    try {
      // La sessione non è di questo slot: la riga che si toglierebbe è di un
      // altro, e lo slot sta già cambiando.
      if (!await ref.read(cloudSyncProvider).forget()) {
        if (ref.mounted) state = state.copyWith(busy: false);
        return;
      }
    } on Exception catch (error) {
      state = state.copyWith(busy: false, error: cloudMessage(error));
      return;
    }
    await _leave(slots);
  }

  Future<void> _run() async {
    if (!state.signedIn) return;
    state = state.copyWith(busy: true, clearError: true);
    try {
      final result = await ref.read(cloudSyncProvider).sync();
      if (!ref.mounted) return;
      if (result == null) {
        state = state.copyWith(busy: false);
        return;
      }
      final (:at, :merged) = result;
      state = state.copyWith(busy: false, lastSyncAt: at);
      // Fondere ha riscritto il database sotto l'app: la fotografia in memoria
      // va rifatta, altrimenti la libreria mostra ancora quella di prima.
      if (merged) {
        ref.invalidate(readingProvider);
        // La cartella di Drive viaggia con le impostazioni: su un telefono
        // nuovo è ciò che fa comparire la libreria al primo accesso.
        ref.invalidate(driveFolderProvider);
        ref.invalidate(serverLinkProvider);
      }
    } on Exception catch (error) {
      if (ref.mounted) state = state.copyWith(busy: false, error: cloudMessage(error));
    }
  }

}

final cloudAccountProvider =
    NotifierProvider<CloudAccountNotifier, CloudStatus>(
  CloudAccountNotifier.new,
);

/// La sincronizzazione d'avvio: una sola, come la copia automatica. È quella
/// che fa trovare il segno di lettura dell'altro telefono già al suo posto.
final cloudSyncRunProvider = FutureProvider<void>((ref) async {
  // Solo `signedIn`: lo stato intero cambia a ogni sincronizzazione — in
  // corso, finita, data dell'ultima — e osservarlo la rilanciava all'infinito,
  // una fusione nel database e un invio dopo l'altro finché l'app era aperta.
  if (!ref.watch(cloudAccountProvider.select((status) => status.signedIn))) {
    return;
  }
  await ref.read(cloudAccountProvider.notifier).syncNow();
});
