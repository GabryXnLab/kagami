// Il trasporto finto del client degli errori, comune ai suoi test.
import 'dart:convert';

const testDsn = 'https://abc123@errors.example.com/prefix/42';

class SentEnvelope {
  SentEnvelope(this.url, this.headers, this.body);
  final Uri url;
  final Map<String, String> headers;
  final List<int> body;

  List<Map<String, Object?>> get lines => [
        for (final line in const LineSplitter().convert(utf8.decode(body)))
          if (line.isNotEmpty) jsonDecode(line) as Map<String, Object?>,
      ];

  Map<String, Object?> get event => lines[2];
  List<Object?> get fingerprint => event['fingerprint'] as List<Object?>;
}

