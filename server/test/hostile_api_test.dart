// Richieste malformate, parlate byte per byte: HttpClient non le saprebbe fare.
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import 'fakes.dart';

void main() {
  const owner = 'owner@example.com';
  late TestServer server;

  setUp(() async {
    server = await TestServer.start(owner: owner, bodyIdle: const Duration(milliseconds: 300));
    await server.ready(owner);
  });
  tearDown(() => server.close());

  /// La riga di stato della risposta a [request].
  Future<String> status(String request) async {
    final socket = await Socket.connect(InternetAddress.loopbackIPv4, server.server.port);
    addTearDown(socket.destroy);
    socket.done.ignore();
    socket.write(request);
    final first = await socket.cast<List<int>>().transform(latin1.decoder).first.timeout(const Duration(seconds: 10));
    return first.split('\r\n').first;
  }

  String head(String line, [String extra = '']) =>
      '$line HTTP/1.1\r\nHost: x\r\nConnection: close\r\nAuthorization: Bearer tok:$owner\r\n$extra\r\n';

  test('percorso o query che non si decodificano: 400', () async {
    expect(await status(head('GET /v2/%FF')), contains('400'));
    expect(await status(head('GET /v2/elsewhere?keys=%FF')), contains('400'));
  });

  test('Authorization ripetuta: 401, non 500', () async {
    expect(await status(head('GET /v2/server', 'Authorization: Bearer altro\r\n')), contains('401'));
  });

  Future<int> post(Map<String, Object?> body) async {
    final http = HttpClient();
    addTearDown(http.close);
    final request = await http.postUrl(server.address.replace(path: '/v2/jobs'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer tok:$owner');
    request.write(jsonEncode(body));
    final response = await request.close();
    await response.drain<void>();
    return response.statusCode;
  }

  test('titolo, link e capitoli di un lavoro hanno un tetto', () async {
    const url = 'https://mangak.io/x';
    expect(await post({'url': url, 'title': 'a' * 2000}), 400);
    expect(await post({'url': '$url/${'a' * 3000}'}), 400);
    expect(await post({'url': url, 'start': '1' * 600}), 400);
    expect(await post({'url': url, 'ids': List.filled(10001, '1')}), 400);
    expect(await post({'url': url, 'ids': ['1' * 600]}), 400);
    expect(await (await server.ready(owner)).files.jobs(), isEmpty);
  });

  test('la stessa serie richiesta due volte lascia una sola pagina sul disco', () async {
    const url = 'https://manhwaread.com/manhwa/x/';
    expect(await post({'url': url, 'snapshot': '<html>1</html>'}), 201);
    expect(await post({'url': url, 'snapshot': '<html>2</html>'}), 201);
    final files = (await server.ready(owner)).files;
    final job = (await files.jobs()).single;
    expect([for (final file in files.snapshots.listSync()) file.path], [job.snapshot]);
  });

  test('un corpo promesso e mai mandato non tiene aperta la richiesta', () async {
    expect(await status('${head('POST /v2/jobs', 'Content-Length: 50\r\n')}{'), contains('408'));
  });
}
