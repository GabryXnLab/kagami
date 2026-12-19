/// I gesti che riguardano Drive: collegarlo, sceglierne la cartella, dire
/// dove vanno i download e cosa non ha funzionato.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/drive.dart';
import '../data/library.dart';
import '../data/library_repository.dart';
import '../data/network.dart';
import '../format/malf.dart';
import '../l10n.dart';
import '../data/sources/source.dart';
import '../providers.dart';
import '../providers_sources.dart';
import 'drive_received_sheet.dart';
import 'theme.dart';
import 'widgets/kit.dart';

/// Collega Drive da capo: accesso, permesso sui file, cartella.
///
/// Sono tre passi perché sono tre cose diverse per Google: chi sei, cosa
/// l'app può leggere, e dove sta la libreria. Ognuno si salta se è già fatto.
Future<void> connectDrive(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  if (!ref.read(cloudAccountProvider).signedIn) {
    await ref.read(cloudAccountProvider.notifier).signIn();
    if (!ref.read(cloudAccountProvider).signedIn) return;
  }
  try {
    await ref.read(driveAuthProvider).authorize();
  } on DriveAuthRequired {
    return;
  } on DriveException catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(error.message)));
    return;
  }
  if (!context.mounted) return;
  final folder = await showKagamiSheet<DriveFolder>(
    context,
    title: context.l10n.driveFolderSheetTitle,
    scrollable: true,
    builder: (_) => const DriveFolderBrowser(),
  );
  if (folder == null) return;
  await ref.read(driveFolderProvider.notifier).choose(folder);
}

/// Il permesso sui file, chiesto da un avviso: l'account c'è già.
Future<void> authorizeDrive(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(driveAuthProvider).authorize();
  } on DriveAuthRequired {
    return;
  } on DriveException catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(error.message)));
    return;
  }
  reloadLibrary(ref);
}

/// Dove scaricare. La cartella scelta, se c'è; altrimenti si chiede una volta
/// se sceglierne una, e chi preferisce di no ha lo spazio dell'app — che però
/// sparisce disinstallando, ed è per questo che la cartella si propone prima.
///
/// `null` se l'utente ha rinunciato.
Future<String?> downloadDestination(BuildContext context, WidgetRef ref) async {
  final root = ref.read(libraryRootProvider);
  if (root != null) return root;
  final private = ref.read(appDirectoriesProvider).privateLibrary;
  if (await ref.read(downloadPrivateProvider.future)) return private;
  if (!context.mounted) return null;
  final folder = await showKagamiSheet<bool>(
    context,
    title: context.l10n.driveDestinationTitle,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.driveDestinationBody,
            style: KagamiType.body(13.5, height: 1.5, color: context.tokens.muted),
          ),
          const SizedBox(height: 20),
          KButton(
            label: context.l10n.driveChooseFolder,
            icon: LucideIcons.folderOpen,
            expand: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 10),
          KGhostButton(
            label: context.l10n.driveInAppSpace,
            icon: LucideIcons.smartphone,
            expand: true,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    ),
  );
  if (folder == null) return null;
  if (!folder) {
    await ref.read(downloadPrivateProvider.notifier).preferPrivate();
    return private;
  }
  final location = await ref.read(libraryLocationProvider.future);
  if (!await location.hasAccess() && !await location.requestAccess()) {
    return null;
  }
  final chosen = await location.choose();
  if (chosen != null) ref.read(libraryRootProvider.notifier).select(chosen);
  return chosen;
}

/// Scarica dei capitoli di una serie, chiedendo prima dove se serve.
Future<void> downloadChapters(
  BuildContext context,
  WidgetRef ref,
  String seriesKey,
  Iterable<String> chapterIds,
) async {
  final ids = chapterIds.toList(growable: false);
  if (ids.isEmpty) return;
  // Da una libreria condivisa la cartella la decide la sorgente: non si chiede.
  final chapters = ref.read(seriesChaptersProvider(seriesKey)).value;
  final imposed = {
    for (final id in ids)
      switch (chapters?.sourceOf(id)) {
        final source? => ref.read(downloadOriginProvider(source))?.destination,
        null => null,
      },
  };
  final destination = imposed.length == 1 && imposed.single != null
      ? imposed.single
      : await downloadDestination(context, ref);
  if (destination == null) return;
  ref.read(downloadsProvider.notifier).enqueue(seriesKey, ids, destination);
}

/// Il navigatore delle cartelle di Drive.
///
/// Su Android non c'è un selettore di sistema per le cartelle di Drive: si
/// scende un livello alla volta, come nel pannello del server.
class DriveFolderBrowser extends ConsumerStatefulWidget {
  const DriveFolderBrowser({super.key});

  @override
  ConsumerState<DriveFolderBrowser> createState() => _DriveFolderBrowserState();
}

class _DriveFolderBrowserState extends ConsumerState<DriveFolderBrowser> {
  late final DriveClient _client = DriveClient(ref.read(driveAuthProvider).token, network: NetworkMonitor.instance);

  /// Da dove si è partiti: il proprio Drive o ciò che altri hanno condiviso.
  bool _shared = false;
  final List<DriveItem> _path = [];
  Future<List<DriveItem>>? _children;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  void _load() {
    final here = _path.lastOrNull;
    _children = here == null
        ? (_shared ? _client.sharedFolders() : _client.children('root'))
        : _client.children(here.id);
  }

  void _open(DriveItem folder) => setState(() {
        _path.add(folder);
        _load();
      });

  void _back() => setState(() {
        _path.removeLast();
        _load();
      });

  @override
  Widget build(BuildContext context) {
    final muted = context.tokens.muted;
    final l10n = context.l10n;
    final here = _path.lastOrNull;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: here == null
                ? KSegmented(
                    options: [l10n.driveMyDrive, l10n.driveSharedWithMe],
                    icons: const [LucideIcons.hardDrive, LucideIcons.users],
                    index: _shared ? 1 : 0,
                    onChanged: (index) => setState(() {
                      _shared = index == 1;
                      _load();
                    }),
                  )
                : Row(
                    children: [
                      IconButton(
                        tooltip: l10n.driveBack,
                        onPressed: _back,
                        icon: const Icon(LucideIcons.arrowLeft, size: 20),
                      ),
                      Expanded(
                        child: Text(
                          here.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KagamiType.title(15, weight: 700),
                        ),
                      ),
                    ],
                  ),
          ),
          Flexible(
            child: FutureBuilder<List<DriveItem>>(
              future: _children,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return KEmpty(
                    icon: LucideIcons.cloudOff,
                    compact: true,
                    title: l10n.driveNoResponse,
                    message: '${snapshot.error}',
                    action: KGhostButton(
                      label: l10n.driveRetry,
                      icon: LucideIcons.refreshCw,
                      onPressed: () => setState(_load),
                    ),
                  );
                }
                final items = snapshot.data;
                if (items == null) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final folders = items.where((item) => item.folder).toList();
                final isLibrary = items.any(
                  (item) => !item.folder && item.name == libraryIndexFile,
                );
                return ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  children: [
                    if (here != null) ...[
                      KCard(
                        child: Row(
                          children: [
                            Icon(
                              isLibrary
                                  ? LucideIcons.folderCheck
                                  : LucideIcons.folderX,
                              size: 20,
                              color: isLibrary ? context.colors.primary : muted,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                isLibrary
                                    ? l10n.driveIsLibrary
                                    : l10n.driveNotLibrary,
                                style: KagamiType.body(13, color: muted),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      KButton(
                        label: l10n.driveUseFolder,
                        icon: LucideIcons.check,
                        expand: true,
                        onPressed: isLibrary
                            ? () => Navigator.of(context).pop(
                                  DriveFolder(id: here.id, name: here.name),
                                )
                            : null,
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (folders.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          l10n.driveNoFolders,
                          textAlign: TextAlign.center,
                          style: KagamiType.body(13, color: muted),
                        ),
                      )
                    else
                      KGroup(
                        children: [
                          for (final folder in folders)
                            KTile(
                              icon: LucideIcons.folder,
                              title: folder.name,
                              trailing: const Icon(
                                LucideIcons.chevronRight,
                                size: 18,
                              ),
                              onTap: () => _open(folder),
                            ),
                        ],
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Una sorgente che non ha risposto mentre le altre sì: una riga sopra la
/// libreria, con il gesto che la rimette a posto.
class LibraryNotices extends ConsumerWidget {
  const LibraryNotices({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = [
      for (final notice in ref.watch(libraryCatalogProvider).value?.notices ?? const [])
        // La lista delle sorgenti che si sta ancora leggendo passa da sola.
        if (!(notice is SourceUnavailable && notice.sourceId == loadingSourcesId)) notice,
    ];
    if (notices.isEmpty) return const SizedBox.shrink();
    final notice = notices.first;
    final (message, action, onPressed) = noticeOf(context, ref, notice);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: KCard(
        child: Row(
          children: [
            Icon(LucideIcons.cloudOff, size: 20, color: context.tokens.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: KagamiType.body(13, height: 1.4)),
            ),
            KRetryButton(label: action, onPressed: onPressed),
          ],
        ),
      ),
    );
  }
}

/// Cosa dire di un problema di una sorgente, e come rimediarvi.
/// L'azione di un avviso: finché non finisce il suo pulsante gira
/// ([KRetryButton]).
typedef NoticeAction = Future<void> Function();

(String, String, NoticeAction) noticeOf(
  BuildContext context,
  WidgetRef ref,
  Object notice,
) =>
    switch (notice) {
      DriveAuthRequired() => (
          currentL10n().driveNoticeAuthRequired,
          currentL10n().driveAuthorize,
          _now(() => authorizeDrive(context, ref)),
        ),
      DriveSignedOut() => (
          notice.toString(),
          currentL10n().driveSignIn,
          _now(() => ref.read(cloudAccountProvider.notifier).signIn()),
        ),
      DriveOffline() => (
          currentL10n().driveNoticeOffline,
          currentL10n().driveRetry,
          () => retryOffline(context, () => _reload(ref)),
        ),
      DriveException(:final message) => (
          currentL10n().driveNoticeError(message),
          currentL10n().driveRetry,
          () => _reload(ref),
        ),
      SourceUnavailable(:final sourceId, :final state) => _sourceNotice(context, ref, sourceId, state),
      LibraryException(:final problem) => (
          problem.message,
          currentL10n().driveRetry,
          () => _reload(ref),
        ),
      _ => ('$notice', currentL10n().driveRetry, () => _reload(ref)),
    };

/// Rilegge e aspetta la lettura nuova: il pulsante gira fin lì.
Future<void> _reload(WidgetRef ref) async {
  reloadLibrary(ref);
  await ref.read(libraryCatalogProvider.future).then((_) {}, onError: (Object _) {});
}

/// Un gesto che non si fa aspettare (apre un foglio, chiede l'accesso).
NoticeAction _now(void Function() action) => () async => action();

/// «Riprova» di un avviso «nessuna connessione»: una sonda da capo — non
/// quella eventualmente rimasta appesa — e poi, con la rete, [onOnline];
/// senza, lo si dice, perché un pulsante che non cambia niente sembra rotto.
Future<void> retryOffline(BuildContext context, Future<void> Function() onOnline) async {
  if (await NetworkMonitor.instance.recheck()) return onOnline();
  if (!context.mounted) return;
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(currentL10n().networkStillOffline)));
}

(String, String, NoticeAction) _sourceNotice(
  BuildContext context,
  WidgetRef ref,
  String sourceId,
  SourceState state,
) {
  final l10n = currentL10n();
  if (sourceId == unreadableSourcesId) {
    return (l10n.driveNoticeSourcesUnreadable, l10n.driveRetry, () async {
      ref.invalidate(librarySourcesProvider);
      await ref.read(librarySourcesProvider.future).then((_) {}, onError: (Object _) {});
    });
  }
  final source = ref.read(librarySourcesProvider).value?.byId(sourceId);
  if (source == null || source.kind != SourceKind.driveShared) {
    return ('${SourceUnavailable(sourceId, state)}', l10n.driveRetry, () => _reload(ref));
  }
  final name = sharedNameOf(source);
  if (state == SourceState.otherAccount) {
    return ('$name: ${l10n.sourcesStateOtherAccount}', l10n.driveReceivedManage, _now(() => DriveReceivedSheet.open(context)));
  }
  if (state == SourceState.expired) {
    return (l10n.driveNoticeSharedExpired(name), l10n.driveReceivedManage, _now(() => DriveReceivedSheet.open(context)));
  }
  return (l10n.driveNoticeSharedUnavailable(name), l10n.driveRetry, () => _reload(ref));
}
