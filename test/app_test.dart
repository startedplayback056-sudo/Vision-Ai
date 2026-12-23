import 'package:flutter_test/flutter_test.dart';
import 'package:vision_ai/app.dart';

void main() {
  testWidgets('menampilkan halaman chat dan navigasi utama', (tester) async {
    await tester.pumpWidget(const VisionAiApp());

    expect(find.text('Vision AI'), findsOneWidget);
    expect(find.text('Pilih dan muat model GGUF di tab Model untuk mulai chat.'), findsOneWidget);
    expect(find.text('Workspace'), findsWidgets);
  });
}
