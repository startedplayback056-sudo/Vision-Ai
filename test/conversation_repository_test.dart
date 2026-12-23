import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:vision_ai/data/repositories/conversation_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('menyimpan dan menghapus percakapan beserta pesannya', () async {
    final repository = ConversationRepository();
    final id = await repository.createConversation();
    await repository.addMessage(
      conversationId: id,
      role: 'user',
      content: 'Halo Vision AI',
    );
    await repository.addMessage(
      conversationId: id,
      role: 'assistant',
      content: 'Halo juga.',
    );

    final conversations = await repository.listConversations();
    final messages = await repository.getMessages(id);
    expect(conversations.any((conversation) => conversation.id == id), isTrue);
    expect(conversations.firstWhere((conversation) => conversation.id == id).title,
        'Halo Vision AI');
    expect(messages.map((message) => message.content), ['Halo Vision AI', 'Halo juga.']);

    await repository.deleteConversation(id);
    expect(await repository.getMessages(id), isEmpty);
  });
}
