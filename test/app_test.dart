import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:vision_ai/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  testWidgets('menampilkan halaman chat dan navigasi utama', (tester) async {
    await tester.pumpWidget(const VisionAiApp());

    expect(find.text('Vision AI'), findsOneWidget);
    expect(find.text('Pilih dan muat model GGUF di tab Model untuk mulai chat.'), findsOneWidget);
    expect(find.text('Workspace'), findsWidgets);
  });
}
