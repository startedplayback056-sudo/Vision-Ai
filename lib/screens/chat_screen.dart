import 'package:flutter/material.dart';

import '../data/inference/local_ai_service.dart';
import '../data/repositories/conversation_repository.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({required this.aiService, super.key});

  final LocalAiService aiService;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatMessage {
  _ChatMessage(this.text, {required this.isUser});

  factory _ChatMessage.fromRecord(ConversationMessage message) =>
      _ChatMessage(message.content, isUser: message.role == 'user');

  String text;
  final bool isUser;
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  final _scrollController = ScrollController();
  final _messages = <_ChatMessage>[];
  bool _isGenerating = false;
  String? _observedConversationId;

  @override
  void initState() {
    super.initState();
    _observedConversationId = widget.aiService.currentConversationId;
    widget.aiService.addListener(_onServiceChanged);
  }

  Future<void> _onServiceChanged() async {
    final id = widget.aiService.currentConversationId;
    if (id == _observedConversationId) return;
    _observedConversationId = id;
    if (id == null) {
      if (mounted) setState(_messages.clear);
      return;
    }
    late final List<ConversationMessage> saved;
    try {
      saved = await widget.aiService.getMessages(id);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Percakapan gagal dibuka: $error')),
        );
      }
      return;
    }
    if (!mounted || _observedConversationId != id) return;
    setState(() {
      _messages
        ..clear()
        ..addAll(saved.map(_ChatMessage.fromRecord));
    });
    _scrollToBottom();
  }

  @override
  void dispose() {
    widget.aiService.removeListener(_onServiceChanged);
    _input.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _isGenerating || !widget.aiService.isReady) return;

    setState(() {
      _input.clear();
      _isGenerating = true;
      _messages.add(_ChatMessage(text, isUser: true));
      _messages.add(_ChatMessage('', isUser: false));
    });
    _scrollToBottom();

    try {
      await for (final token in widget.aiService.send(text)) {
        if (!mounted) return;
        setState(() => _messages.last.text += token);
        _scrollToBottom();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _messages.last.text = 'Generation gagal: $error');
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/branding/vision_ai_logo.png',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Vision AI'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Percakapan baru',
            onPressed: _isGenerating ? null : widget.aiService.newConversation,
            icon: const Icon(Icons.add_comment_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        widget.aiService.isReady
                            ? 'Model siap. Mulai percakapan lokal.'
                            : 'Pilih dan muat model GGUF di tab Model untuk mulai chat.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      final color = message.isUser
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Theme.of(context).colorScheme.surface;
                      return Align(
                        alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 600),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: SelectableText(message.text.isEmpty && _isGenerating ? '…' : message.text),
                        ),
                      );
                    },
                  ),
          ),
          AnimatedBuilder(
            animation: widget.aiService,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      minLines: 1,
                      maxLines: 5,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: widget.aiService.isReady ? 'Tulis pesan…' : 'Muat model untuk chat',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Kirim pesan',
                    onPressed: widget.aiService.isReady && !_isGenerating ? _send : null,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
