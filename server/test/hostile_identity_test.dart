// Token e risposte dell'emittente alterati: niente 500, niente attese senza fine.
import 'dart:convert';
import 'dart:io';

import 'package:kagami_server/src/identity.dart';
import 'package:test/test.dart';

String part(Object json) => base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');

/// Un emittente finto che scrive sul socket esattamente [answer].
Future<Uri> raw(String answer) async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(server.close);
  server.listen((socket) {
    addTearDown(socket.destroy);
    socket.done.ignore();
    socket.listen((_) => socket.write(answer), onError: (Object _) {});
  });
  return Uri.parse('http://127.0.0.1:${server.port}/keys');
}

String response(String body, [String headers = '']) =>
    'HTTP/1.1 200 OK\r\nContent-Length: ${utf8.encode(body).length}\r\nConnection: close\r\n$headers\r\n$body';

void main() {
  test('un exp fuori dalle date rappresentabili è un token non valido, non un errore del server', () async {
    final verifier = BackendVerifier(Uri.parse('http://127.0.0.1:1'), 'anon');
    for (final exp in ['1e300', '1e999', '-1e300']) {
      final claims = base64Url.encode(utf8.encode(
          '{"iss":"http://127.0.0.1:1/auth/v1","aud":"authenticated","exp":$exp}')).replaceAll('=', '');
      final token = '${part({'alg': 'RS256', 'kid': 'k'})}.$claims.AAAA';
      await expectLater(verifier.verify(token), throwsA(isA<IdentityError>()), reason: exp);
    }
  });

  test('un emittente che manda le intestazioni e poi tace non tiene fermi per sempre', () async {
    final url = await raw('HTTP/1.1 200 OK\r\nContent-Length: 100\r\n\r\n{"keys":');
    final keys = KeySet(url, DateTime.now, timeout: const Duration(milliseconds: 300));
    await expectLater(keys.key('k').timeout(const Duration(seconds: 10)), throwsA(isA<IdentityUnavailable>()));
  });

  test('un corpo oltre il tetto è «non disponibile»', () async {
    final url = await raw(response('{"keys":[],"x":"${'a' * maxProviderBody}"}'));
    await expectLater(KeySet(url, DateTime.now).key('k'), throwsA(isA<IdentityUnavailable>()));
  });

  test('una chiave guasta non toglie le altre, e Cache-Control può essere ripetuto', () async {
    final body = jsonEncode({
      'keys': [
        {'kid': 'guasta', 'n': '%%%', 'e': 'AQAB'},
        {'kid': 'buona', 'n': 'AQAB', 'e': 'AQAB'},
      ]
    });
    final url = await raw(response(body, 'Cache-Control: public\r\nCache-Control: max-age=60\r\n'));
    final keys = KeySet(url, DateTime.now);
    expect(await keys.key('buona'), isNotNull);
    expect(await keys.key('guasta'), isNull);
  });
}
