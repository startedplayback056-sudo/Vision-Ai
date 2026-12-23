import '../database/local_database.dart';

class ConversationSummary {
  const ConversationSummary({
    required this.id,
    required this.title,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final DateTime updatedAt;

  factory ConversationSummary.fromRow(Map<String, Object?> row) =>
      ConversationSummary(
        id: row['id']! as String,
        title: row['title']! as String,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at']! as int),
      );
}

class ConversationMessage {
  const ConversationMessage({
    required this.role,
    required this.content,
  });

  final String role;
  final String content;

  factory ConversationMessage.fromRow(Map<String, Object?> row) =>
      ConversationMessage(
        role: row['role']! as String,
        content: row['content']! as String,
      );
}

class ConversationRepository {
  ConversationRepository({LocalDatabase? database})
      : _database = database ?? LocalDatabase.instance;

  final LocalDatabase _database;

  Future<String> createConversation() async {
    final now = DateTime.now();
    final id = now.microsecondsSinceEpoch.toString();
    await (await _database.database).insert('conversations', {
      'id': id,
      'title': 'Percakapan baru',
      'created_at': now.millisecondsSinceEpoch,
      'updated_at': now.millisecondsSinceEpoch,
    });
    return id;
  }

  Future<void> addMessage({
    required String conversationId,
    required String role,
    required String content,
  }) async {
    final db = await _database.database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.transaction((txn) async {
      await txn.insert('messages', {
        'conversation_id': conversationId,
        'role': role,
        'content': content,
        'created_at': now,
      });
      final title = role == 'user' ? content.trim().replaceAll('\n', ' ') : null;
      final conversation = await txn.query(
        'conversations',
        columns: ['title'],
        where: 'id = ?',
        whereArgs: [conversationId],
        limit: 1,
      );
      final currentTitle = conversation.isEmpty ? null : conversation.first['title'];
      final shortTitle = title == null
          ? null
          : (title.length > 72 ? title.substring(0, 72) : title);
      await txn.update(
        'conversations',
        {
          'updated_at': now,
          if (currentTitle == 'Percakapan baru' && shortTitle != null && shortTitle.isNotEmpty)
            'title': shortTitle,
        },
        where: 'id = ?',
        whereArgs: [conversationId],
      );
    });
  }

  Future<List<ConversationSummary>> listConversations() async {
    final rows = await (await _database.database).query(
      'conversations',
      orderBy: 'updated_at DESC',
    );
    return rows.map(ConversationSummary.fromRow).toList();
  }

  Future<List<ConversationMessage>> getMessages(String conversationId) async {
    final rows = await (await _database.database).query(
      'messages',
      columns: ['role', 'content'],
      where: 'conversation_id = ?',
      whereArgs: [conversationId],
      orderBy: 'id ASC',
    );
    return rows.map(ConversationMessage.fromRow).toList();
  }

  Future<void> deleteConversation(String id) async {
    await (await _database.database).delete(
      'conversations',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
