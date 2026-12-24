import 'dart:io';

// shortcut: tanpa resume, unduhan gagal diulang dari nol; tambah header Range bila perlu.
Future<void> downloadFile(
  Uri url,
  File target,
  void Function(double? progress) onProgress,
) async {
  final client = HttpClient();
  final part = File('${target.path}.part');
  try {
    final response = await (await client.getUrl(url)).close();
    if (response.statusCode != 200) {
      throw HttpException('Server menjawab ${response.statusCode}', uri: url);
    }
    final total = response.contentLength;
    var received = 0;
    var shown = -1;
    await response.map((chunk) {
      received += chunk.length;
      final percent = total > 0 ? received * 100 ~/ total : -1;
      if (percent != shown) {
        shown = percent;
        onProgress(percent / 100);
      }
      return chunk;
    }).pipe(part.openWrite());
    if (total > 0 && received != total) {
      throw const HttpException('Unduhan terputus, coba lagi.');
    }
    await part.rename(target.path);
  } finally {
    client.close(force: true);
    if (await part.exists()) await part.delete();
  }
}
