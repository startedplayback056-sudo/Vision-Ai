import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:llamadart/llamadart.dart';

class LocalAiService extends ChangeNotifier {
  LlamaEngine? _engine;
  ChatSession? _session;
  String? modelPath;
  int modelVersion = 0;
  bool isLoading = false;
  String? errorMessage;

  bool get isReady => _session != null;

  Future<void> loadModel(String path) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    LlamaEngine? candidate;
    try {
      final loaded = await LlamaEngine.load(
        LlamaModel(ModelSource.path(path)),
        params: const ModelParams(contextSize: 2048, gpuLayers: 0),
      );
      final previous = _engine;
      candidate = loaded;
      _engine = loaded;
      _session = ChatSession(loaded);
      modelPath = path;
      modelVersion++;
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

  Stream<String> send(String text) async* {
    final session = _session;
    if (session == null) {
      throw StateError('Muat model GGUF terlebih dahulu.');
    }
    await for (final chunk in session.create([LlamaTextContent(text)])) {
      if (chunk.text.isNotEmpty) yield chunk.text;
    }
  }

  Future<void> unloadModel() async {
    final engine = _engine;
    _engine = null;
    _session = null;
    modelPath = null;
    modelVersion++;
    await engine?.dispose();
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_engine?.dispose() ?? Future<void>.value());
    super.dispose();
  }
}
