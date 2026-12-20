import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:kagami_archive/catalog.dart' show catalogEngine;
import 'package:kagami_archive/http.dart' show SiteHttp;
import 'package:kagami_archive/jobs.dart';
import 'package:kagami_archive/declarative.dart' show DeclarativeProvider, SiteDefinitionError;
import 'package:kagami_archive/providers.dart' show Provider, providers;
import 'package:kagami_archive/stores.dart';
import 'package:kagami_server/kagami_server.dart';
import 'package:path/path.dart' as p;

const String usage = '''Kagami Server: scarica le serie al posto del telefono e le carica sul Drive di chi le chiede.

Uso: kagami-server [--data <cartella>] <comando>

  serve [--host H] [--port P] [--setup S]
                                  accende il server (default 0.0.0.0:8080); la configurazione
                                  è --setup o KAGAMI_SETUP, generata dall'app
  users                           gli account ammessi e chi ha già collegato il suo Drive
  status                          per ogni account: lavoro in corso, coda, ultimi esiti
  repair --user <email> [--site <id> | --keys k1,k2]
                                  mette in attesa la riparazione della libreria di un account (tutta,
                                  un sito o alcune serie); il server acceso la raccoglie entro un minuto
  audit --user <email> [--site <id> | --keys k1,k2] [--repair] | --last
                                  conta i capitoli interi con meno tavole del sito (una richiesta per
                                  capitolo), come repair dal server acceso; esito nel log e in
                                  audit.json, --last lo stampa; --repair li rimette anche in coda
  ping [--port P]                 esce con 0 se il server risponde (controllo di salute di Docker)
  probe [--json] [--canaries F] [--site ID] [--definition FILE] [--capture DIR] [--layers all]
                                  la sentinella: per ogni sito ricerca, serie, tavole e prima immagine
                                  di un canarino (default catalog/canaries.json); esce 0 se tutti ok,
                                  1 se qualcuno no, 2 per un uso sbagliato; --definition prova quel
                                  file al posto del registro (solo quel sito); --capture salva in
                                  DIR/<sito>/<data>-guasto la cassetta di ogni sito non ok
                                  --layers all prova a parte ogni strato del sito (catalogo e incluso)
  idle                            esce con 0 se nessun account sta scaricando
  health                          la salute in JSON, senza email (come GET /v2/health); esce con 1
                                  se un controllo giornaliero acceso è fermo da più di 26 ore
  sentry-test                     manda un evento di prova al DSN di KAGAMI_SENTRY_DSN e stampa la
                                  risposta; esce con 1 senza DSN o se il servizio lo rifiuta
  browser                         Chromium nel contenitore kagami-browser, guidato dal server
                                  (KAGAMI_BROWSER); esce solo il proxy KAGAMI_BROWSER_PROXY
                                  (default kagami-server:9223)
  update [--every M] [--container C]
                                  l'aggiornatore: ogni M minuti (default 60) scarica l'immagine del
                                  contenitore C (default kagami-server) e, se è cambiata, lo ricrea;
                                  vuole il socket di Docker in /var/run/docker.sock

La cartella dei dati è --data, poi KAGAMI_DATA, poi ~/.local/share/kagami-server.
Gli account si aggiungono e si tolgono dall'app, nella sezione Server.''';

Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('data')
    ..addFlag('help', abbr: 'h', negatable: false);
  parser.addCommand('serve', ArgParser()..addOption('host')..addOption('port')..addOption('setup'));
  parser.addCommand('users');
  parser.addCommand('status');
  parser.addCommand('ping', ArgParser()..addOption('port'));
  parser.addCommand('idle');
  parser.addCommand('health');
  parser.addCommand(
    'probe',
    ArgParser()
      ..addFlag('json', negatable: false)
      ..addOption('canaries', defaultsTo: 'catalog/canaries.json')
      ..addOption('site')
      ..addOption('definition')
      ..addOption('capture')
      ..addOption('layers', allowed: ['all']),
  );
  parser.addCommand('browser');
  parser.addCommand('sentry-test');
  parser.addCommand('repair', ArgParser()..addOption('user')..addOption('site')..addOption('keys'));
  parser.addCommand(
    'audit',
    ArgParser()
      ..addOption('user')
      ..addOption('site')
      ..addOption('keys')
      ..addFlag('repair', negatable: false)
      ..addFlag('last', negatable: false),
  );
  parser.addCommand(
    'update',
    ArgParser()
      ..addOption('every', defaultsTo: '60')
      ..addOption('container', defaultsTo: 'kagami-server')
      ..addOption('apply'),
  );

  final ArgResults args;
  try {
    args = parser.parse(arguments);
  } on FormatException catch (error) {
    if (arguments.contains('probe')) {
      stderr.writeln('${error.message}\n\n$usage');
      exit(2);
    }
    fail('${error.message}\n\n$usage');
  }
  final command = args.command;
  if (args.flag('help') || command == null) {
    stdout.writeln(usage);
    return;
  }
  final paths = ServerPaths.resolve(args.option('data'));
  try {
    switch (command.name) {
      case 'serve':
        final port = command.option('port');
        await serve(
          paths,
          host: command.option('host'),
          port: port == null ? null : int.parse(port),
          setup: command.option('setup'),
        );
      case 'users':
        await usersCommand(paths);
      case 'status':
        await statusCommand(paths);
      case 'ping':
        await ping(paths, command.option('port'));
      case 'repair':
        await repairCommand(paths, command);
      case 'audit':
        await auditCommand(paths, command);
      case 'probe':
        exit(await probeCommand(paths, command));
      case 'idle':
        await idleCommand(paths);
      case 'health':
        exit(await healthCommand(paths));
      case 'browser':
        exit(await browserCommand(paths));
      case 'sentry-test':
        exit(await sentryTest(Platform.environment, say: stdout.writeln));
      case 'update':
        await updateCommand(command);
    }
  } on FormatException catch (error) {
    fail(error.message);
  }
}

Never fail(String message) {
  stderr.writeln(message);
  exit(1);
}

/// L'elenco letto dai file, senza accendere niente: vale anche col server
/// acceso in un altro processo.
Future<(AppliedSetup, List<Member>)> _members(ServerPaths paths) async {
  final setup = await AppliedSetup.load(paths);
  if (setup == null) fail('Il server non ha ancora una configurazione: avvialo col comando generato dall\'app.');
  final accounts = Accounts(paths.users, owner: setup.owner, open: (_) => throw UnsupportedError('solo lettura'));
  return (setup, await accounts.list());
}

Future<void> usersCommand(ServerPaths paths) async {
  final (_, members) = await _members(paths);
  for (final member in members) {
    final drive = await readJsonFile(File(p.join(paths.user(member.email).path, 'drive.json')));
    stdout.writeln('${member.email}${member.owner ? ' (proprietario)' : ''}'
        ' · ${drive?['refreshToken'] == null ? 'Drive non collegato' : 'Drive: ${drive?['folderName'] ?? drive?['folderId']}'}');
  }
}

Future<void> statusCommand(ServerPaths paths) async {
  final (_, members) = await _members(paths);
  for (final member in members) {
    stdout.writeln('== ${member.email}');
    await _status(ArchiveFiles(paths.user(member.email).path));
  }
}

Future<void> _status(ArchiveFiles files) async {
  final status = await files.status();
  stdout.writeln('Stato: ${status.state.name}${status.title.isEmpty ? '' : ' · ${status.title}'}'
      '${status.total == 0 ? '' : ' · ${status.done}/${status.total} capitoli'}'
      '${status.message.isEmpty ? '' : '\n  ${status.message}'}');
  final queue = await files.jobs();
  stdout.writeln('In coda: ${queue.length}');
  for (final job in queue) {
    stdout.writeln('  ${job.id}  ${job.title.isEmpty ? job.url : job.title}');
  }
  for (final outcome in (await files.history()).take(5)) {
    stdout.writeln('${outcome.ok ? 'ok ' : 'err'} ${outcome.title}: ${outcome.message}');
  }
}

/// Scrive `repair.json` dell'account: il `serve` acceso lo raccoglie da sé.
Future<void> repairCommand(ServerPaths paths, ArgResults command, {RepairMode mode = RepairMode.repair}) async {
  final email = command.option('user')?.trim().toLowerCase();
  final site = command.option('site');
  final keys = command.option('keys');
  if (email == null || email.isEmpty) fail('Manca --user <email>.');
  if (site != null && keys != null) fail('--site e --keys non vanno insieme.');
  final list = keys == null ? null : {for (final key in keys.split(',')) if (key.trim().isNotEmpty) key.trim()};
  if (list != null && list.isEmpty) fail('--keys vuole le chiavi delle serie separate da virgole.');
  final (_, members) = await _members(paths);
  final member = members.where((member) => member.email.toLowerCase() == email).firstOrNull;
  if (member == null) fail('$email non è fra gli account del server (kagami-server users).');
  final userSites = await readSiteIds(ArchiveFiles(paths.user(member.email).path).directory.path);
  final known = {...providers.map((provider) => provider.id), ...?userSites};
  if (site != null && !known.contains(site)) {
    fail('--site è l\'id di uno dei siti: ${known.join(', ')}.'
        '${userSites == null ? ' I siti dell\'utente si conoscono dopo il primo giro del server: aspetta e riprova.' : ''}');
  }
  final merged = await queueRepair(ArchiveFiles(paths.user(member.email).path), RepairRequest(site, list, mode));
  stdout.writeln('In attesa per ${member.email} (${merged.mode.name}): ${merged.all ? 'tutta la libreria' : merged.site != null ? 'il sito ${merged.site}' : '${merged.keys!.length} serie'}.');
}

/// `audit`: una richiesta come `repair`, o con `--last` l'esito dell'ultima.
Future<void> auditCommand(ServerPaths paths, ArgResults command) async {
  if (!command.flag('last')) {
    return repairCommand(paths, command, mode: command.flag('repair') ? RepairMode.pages : RepairMode.audit);
  }
  final email = command.option('user')?.trim().toLowerCase();
  if (email == null || email.isEmpty) fail('Manca --user <email>.');
  final (_, members) = await _members(paths);
  final member = members.where((member) => member.email.toLowerCase() == email).firstOrNull;
  if (member == null) fail('$email non è fra gli account del server (kagami-server users).');
  final last = await readJsonFile(File(p.join(ArchiveFiles(paths.user(member.email).path).directory.path, auditFileName)));
  if (last == null) fail('Nessun audit ancora finito per ${member.email}.');
  for (final series in (last['series'] as List? ?? const []).whereType<Map>()) {
    final short = (series['short'] as List? ?? const []).whereType<Map>();
    stdout.writeln('${series['title']} (${series['key']})${series['error'] == null ? '' : ': ${series['error']}'}');
    for (final chapter in short) {
      stdout.writeln('  ${chapter['title']}: ${chapter['stored']} tavole su Drive, ${chapter['site']} sul sito');
    }
  }
  stdout.writeln('${last['finishedAt']}${last['repair'] == true ? ' (con riparazione)' : ''} · '
      '${last['seriesChecked']} serie, ${last['errors']} con errori');
  stdout.writeln('Capitoli monchi: ${last['short']}');
}

/// La sentinella. Il catalogo è quello della cache del volume, aggiornato se
/// configurato: si prova ciò che il server userebbe adesso.
Future<int> probeCommand(ServerPaths paths, ArgResults command) async {
  final asJson = command.flag('json');
  final File file = File(command.option('canaries')!);
  final Map<String, List<Canary>> canaries;
  try {
    canaries = Canary.parse(await file.readAsString());
  } on Object catch (error) {
    stderr.writeln('Canarini illeggibili (${file.path}): $error');
    return 2;
  }
  final definition = command.option('definition');
  final capture = command.option('capture');
  final site = command.option('site');
  final layers = command.option('layers') == 'all';
  final List<Provider> sites;
  ServerCatalog? catalog;
  if (definition != null) {
    if (site != null) {
      stderr.writeln('--definition prova già solo quel sito: niente --site.');
      return 2;
    }
    if (layers) {
      stderr.writeln('--definition prova già una definizione sola: niente --layers.');
      return 2;
    }
    try {
      sites = [DeclarativeProvider.parse(await File(definition).readAsString())];
    } on Object catch (error) {
      stderr.writeln('Definizione illeggibile ($definition): ${error is SiteDefinitionError ? error.message : error}');
      return 2;
    }
  } else {
    catalog = ServerCatalog.fromEnvironment(Platform.environment, paths.catalog, log: stderr.writeln);
    if (catalog != null) {
      await catalog.load();
      await catalog.refresh(force: true);
    }
    final chosen = [for (final provider in providers) if (site == null || provider.id == site) provider];
    sites = layers ? probeLayers(chosen) : chosen;
  }
  if (sites.isEmpty) {
    stderr.writeln('--site: nessun sito con quell\'id (${providers.map((provider) => provider.id).join(', ')}).');
    return 2;
  }
  final clients = <SiteHttp>[];
  final results = <SiteProbe>[];
  try {
    results.addAll(await probeSites(sites, canaries, (provider) {
      final client = SiteHttp(provider.allowedHost, attempts: 2, publicOnly: true);
      clients.add(client);
      return client;
    }, capture: capture == null ? null : Directory(capture), onResult: (result) {
      if (!asJson) stdout.writeln(probeLine(result));
    }));
  } finally {
    for (final client in clients) {
      client.close();
    }
    catalog?.close();
  }
  // Una definizione provata da file è una prova di chi la corregge, non un guasto da riferire.
  final reporter = definition == null ? ErrorReporter.fromEnvironment(Platform.environment) : null;
  if (reporter != null) await reportProbe(reporter, results);
  if (asJson) {
    stdout.writeln(jsonEncode(probeReport(results,
        checkedAt: DateTime.now(), engine: catalogEngine, serial: catalog?.serial ?? 0)));
  }
  return results.any((result) => result.failed) ? 1 : 0;
}

Future<int> healthCommand(ServerPaths paths) async {
  final setup = await AppliedSetup.load(paths);
  final members = setup == null
      ? const <Member>[]
      : await Accounts(paths.users, owner: setup.owner, open: (_) => throw UnsupportedError('solo lettura')).list();
  final health = await serverHealth([for (final member in members) paths.user(member.email)]);
  stdout.writeln(jsonEncode(health));
  return health['ok'] == true ? 0 : 1;
}

/// Per l'aggiornatore, che non ricrea il server a metà di un download.
Future<void> idleCommand(ServerPaths paths) async {
  final setup = await AppliedSetup.load(paths);
  if (setup == null) return;
  final accounts = Accounts(paths.users, owner: setup.owner, open: (_) => throw UnsupportedError('solo lettura'));
  for (final member in await accounts.list()) {
    final status = await ArchiveFiles(paths.user(member.email).path).status();
    if (status.state == ArchiveState.running) fail('${member.email} sta scaricando: ${status.title}');
  }
}

Future<void> updateCommand(ArgResults command) async {
  final docker = DockerApi();
  try {
    final apply = command.option('apply');
    if (apply != null) {
      await recreate(docker, apply, say: stdout.writeln);
      return;
    }
    final every = int.tryParse(command.option('every')!);
    if (every == null || every < 5) fail('--every vuole i minuti, almeno 5.');
    await Updater(docker, server: command.option('container')!, self: Platform.localHostname)
        .run(Duration(minutes: every));
  } finally {
    docker.close();
  }
}

/// `GET /` sul server di questa macchina: l'unica risposta senza token.
Future<void> ping(ServerPaths paths, String? port) async {
  final config = (await ServerConfig.load(paths)).withEnvironment(Platform.environment);
  final http = HttpClient()..connectionTimeout = const Duration(seconds: 3);
  try {
    final request = await http.getUrl(Uri.http('127.0.0.1:${port ?? config.port}', '/'));
    final response = await request.close().timeout(const Duration(seconds: 5));
    final body = await utf8.decodeStream(response);
    if (response.statusCode != 200 || !body.contains('kagami-server')) fail('Risposta inattesa.');
  } on Exception catch (error) {
    fail('Il server non risponde: $error');
  } finally {
    http.close(force: true);
  }
}
