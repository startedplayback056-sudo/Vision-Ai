import 'package:flutter_test/flutter_test.dart';
import 'package:vision_ai/data/inference/local_ai_service.dart';

void main() {
  test('menolak generation ketika belum ada model aktif', () async {
    final service = LocalAiService();
    await expectLater(
      service.send('Halo').toList(),
      throwsA(isA<StateError>()),
    );
    service.dispose();
  });
}
