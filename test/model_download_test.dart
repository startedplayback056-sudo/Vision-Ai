import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vision_ai/data/files/model_download.dart';

void main() {
  test('menyimpan unduhan sukses, menolak status error', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) {
      if (request.uri.path == '/ok') {
        request.response.write('gguf');
      } else {
        request.response.statusCode = 404;
      }
      request.response.close();
    });
    final dir = await Directory.systemTemp.createTemp();
    final base = 'http://127.0.0.1:${server.port}';

    try {
      final ok = File('${dir.path}/ok.gguf');
      await downloadFile(Uri.parse('$base/ok'), ok, (_) {});
      expect(await ok.readAsString(), 'gguf');

      final bad = File('${dir.path}/bad.gguf');
      await expectLater(
        downloadFile(Uri.parse('$base/x'), bad, (_) {}),
        throwsA(isA<HttpException>()),
      );
      expect(await bad.exists(), isFalse);
    } finally {
      await server.close(force: true);
      await dir.delete(recursive: true);
    }
  });
}
