import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:llamadart/llamadart.dart';

import '../repositories/conversation_repository.dart';

class LocalAiService extends ChangeNotifier {
  LocalAiService({ConversationRepository? conversations})
      : _conversations = conversations ?? ConversationRepository();

  final ConversationRepository _conversations;
  LlamaEngine? _engine;
  String? modelPath;
  String? currentConversationId;
  bool isLoading = false;
  bool isGenerating = false;
  String? errorMessage;

  bool get isReady => _engine != null;

  Future<void> loadModel(String path) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    LlamaEngine? candidate;
    try {
      final loaded = await LlamaEngine.load(
        LlamaModel(ModelSource.path(path)),
        // shortcut: CPU/context 2048, tune after benchmarking target devices.
        params: const ModelParams(contextSize: 2048, gpuLayers: 0),
      );
      final previous = _engine;
      candidate = loaded;
      _engine = loaded;
      modelPath = path;
      candidate = null;
      await previous?.dispose();
    } catch (error) {
      errorMessage = 'Model tidak dapat dimuat: $error';
      rethrow;
    } finally {
      await candidate?.dispose();
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> newConversation() async {
    if (isGenerating) return;
    currentConversationId = null;
    notifyListeners();
  }

  Future<void> openConversation(String id) async {
    if (isGenerating) throw StateError('Tunggu generation selesai terlebih dahulu.');
    currentConversationId = id;
    notifyListeners();
  }

  Future<List<ConversationSummary>> listConversations() =>
      _conversations.listConversations();

  Future<List<ConversationMessage>> getMessages(String id) =>
      _conversations.getMessages(id);

  Future<void> deleteConversation(String id) async {
    if (isGenerating) throw StateError('Tunggu generation selesai terlebih dahulu.');
    await _conversations.deleteConversation(id);
    if (currentConversationId == id) currentConversationId = null;
    notifyListeners();
  }

  Stream<String> send(String text) async* {
    final engine = _engine;
    if (engine == null) {
      throw StateError('Muat model GGUF terlebih dahulu.');
    }
    if (isGenerating) throw StateError('Generation sedang berlangsung.');

    isGenerating = true;
    notifyListeners();
    try {
      final conversationId = currentConversationId ??
          await _conversations.createConversation();
      currentConversationId = conversationId;
      await _conversations.addMessage(
        conversationId: conversationId,
        role: 'user',
        content: text,
      );
      final savedMessages = await _conversations.getMessages(conversationId);
      final prompt = _buildContext(savedMessages);
      final response = StringBuffer();
      await for (final chunk in engine.create(
        prompt,
        params: const GenerationParams(maxTokens: 256),
      )) {
        if (chunk.text.isNotEmpty) {
          response.write(chunk.text);
          yield chunk.text;
        }
      }
      if (response.length > 0) {
        await _conversations.addMessage(
          conversationId: conversationId,
          role: 'assistant',
          content: response.toString(),
        );
      }
    } finally {
      isGenerating = false;
      notifyListeners();
    }
  }

  List<LlamaChatMessage> _buildContext(List<ConversationMessage> history) {
    // shortcut: 1200 characters, replace with token-aware trimming for longer context.
    const maxContextCharacters = 1200;
    final selected = <ConversationMessage>[];
    var characters = 0;
    for (final message in history.reversed) {
      if (characters >= maxContextCharacters) break;
      final remaining = maxContextCharacters - characters;
      final content = message.content.length > remaining
          ? message.content.substring(message.content.length - remaining)
          : message.content;
      selected.insert(
        0,
        ConversationMessage(role: message.role, content: content),
      );
      characters += content.length;
    }
    return selected
        .map(
          (message) => LlamaChatMessage.fromText(
            role: message.role == 'user'
                ? LlamaChatRole.user
                : LlamaChatRole.assistant,
            text: message.content,
          ),
        )
        .toList();
  }

  Future<void> unloadModel() async {
    final engine = _engine;
    _engine = null;
    modelPath = null;
    await engine?.dispose();
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_engine?.dispose() ?? Future<void>.value());
    super.dispose();
  }
}
