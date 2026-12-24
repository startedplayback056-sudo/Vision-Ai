import 'package:flutter/material.dart';

import '../data/inference/local_ai_service.dart';
import '../data/repositories/conversation_repository.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    required this.aiService,
    required this.onOpenConversation,
    super.key,
  });

  final LocalAiService aiService;
  final VoidCallback onOpenConversation;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _search = TextEditingController();
  late Future<List<ConversationSummary>> _conversations;

  @override
  void initState() {
    super.initState();
    _conversations = widget.aiService.listConversations();
    widget.aiService.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) {
      setState(() => _conversations = widget.aiService.listConversations());
    }
  }

  @override
  void dispose() {
    widget.aiService.removeListener(_refresh);
    _search.dispose();
    super.dispose();
  }

  Future<void> _delete(ConversationSummary conversation) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus percakapan?'),
        content: Text('“${conversation.title}” beserta pesannya akan dihapus dari perangkat.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await widget.aiService.deleteConversation(conversation.id);
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Percakapan gagal dihapus: $error')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari percakapan',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<ConversationSummary>>(
              future: _conversations,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Riwayat gagal dibuka: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final query = _search.text.trim().toLowerCase();
                final items = snapshot.data!
                    .where((item) => item.title.toLowerCase().contains(query))
                    .toList();
                if (items.isEmpty) {
                  return Center(
                    child: Text(query.isEmpty
                        ? 'Belum ada percakapan tersimpan.'
                        : 'Tidak ada hasil yang cocok.'),
                  );
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final conversation = items[index];
                    return ListTile(
                      leading: const Icon(Icons.chat_bubble_outline),
                      title: Text(conversation.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text(_formatDate(conversation.updatedAt)),
                      onTap: widget.aiService.isGenerating ? null : () async {
                        await widget.aiService.openConversation(conversation.id);
                        if (mounted) widget.onOpenConversation();
                      },
                      trailing: IconButton(
                        tooltip: 'Hapus percakapan',
                        onPressed: widget.aiService.isGenerating
                            ? null
                            : () => _delete(conversation),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final value = local.toString();
    return value.length >= 16 ? value.substring(0, 16) : value;
  }
}
