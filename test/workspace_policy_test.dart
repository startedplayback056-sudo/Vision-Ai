import 'package:flutter_test/flutter_test.dart';
import 'package:vision_ai/screens/workspace_screen.dart';

void main() {
  test('hanya menerima format teks yang didukung dalam batas ukuran', () {
    expect(isSupportedWorkspaceFile('main.DART', 100), isTrue);
    expect(isSupportedWorkspaceFile('notes.txt', 1024 * 1024), isTrue);
    expect(isSupportedWorkspaceFile('archive.zip', 100), isFalse);
    expect(isSupportedWorkspaceFile('model.gguf', 100), isFalse);
    expect(isSupportedWorkspaceFile('large.py', 1024 * 1024 + 1), isFalse);
  });
}
