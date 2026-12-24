import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart' show getDatabasesPath;

import '../data/files/model_download.dart';
import '../data/inference/local_ai_service.dart';

// Daftar model dari arsip referensi pengguna.
const _catalog = [
  (
    name: 'Gemma 2 2B Abliterated',
    info: 'UNCENSORED · 1,6 GB · RAM 4 GB+ · disarankan',
    url:
        'https://huggingface.co/bartowski/gemma-2-2b-it-abliterated-GGUF/resolve/main/gemma-2-2b-it-abliterated-Q4_K_M.gguf',
  ),
  (
    name: 'Gemma 4 E4B Heretic',
    info: 'UNCENSORED · 5,3 GB · RAM 8 GB+',
    url:
        'https://huggingface.co/llmfan46/gemma-4-E4B-it-ultra-uncensored-heretic-GGUF/resolve/main/gemma-4-E4B-it-ultra-uncensored-heretic-Q4_K_M.gguf',
  ),
  (
    name: 'Dolphin 2.9 Llama 3 8B',
    info: 'UNCENSORED · 4,9 GB · RAM 8 GB+',
    url:
        'https://huggingface.co/bartowski/dolphin-2.9-llama3-8b-GGUF/resolve/main/dolphin-2.9-llama3-8b-Q4_K_M.gguf',
  ),
  (
    name: 'Phi-3.5 Mini 3.8B',
    info: 'STANDARD · 2,2 GB · RAM 4 GB+',
    url:
        'https://huggingface.co/bartowski/Phi-3.5-mini-instruct-GGUF/resolve/main/Phi-3.5-mini-instruct-Q4_K_M.gguf',
  ),
  (
    name: 'Qwen2.5 1.5B Q4_K_M',
    info: 'STANDARD · 1,1 GB · RAM 4 GB+',
    url:
        'https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/main/qwen2.5-1.5b-instruct-q4_k_m.gguf',
  ),
  (
    name: 'Qwen2.5 1.5B Q2_K',
    info: 'STANDARD · 753 MB · paling hemat',
    url:
        'https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/main/qwen2.5-1.5b-instruct-q2_k.gguf',
  ),
];

class ModelsScreen extends StatefulWidget {
  const ModelsScreen({required this.aiService, super.key});

  final LocalAiService aiService;

  @override
  State<ModelsScreen> createState() => _ModelsScreenState();
}

class _ModelsScreenState extends State<ModelsScreen> {
  bool _isPicking = false;
  String? _downloading;
  double? _progress;

  Future<void> _downloadAndLoad(String url) async {
    final name = url.split('/').last;
    setState(() {
      _downloading = url;
      _progress = null;
    });
    try {
      final target = File('${await getDatabasesPath()}/$name');
      if (!await target.exists()) {
        await target.parent.create(recursive: true);
        await downloadFile(Uri.parse(url), target, (value) {
          if (mounted) setState(() => _progress = value! < 0 ? null : value);
        });
      }
      await widget.aiService.loadModel(target.path);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $error')),
      );
    } finally {
      if (mounted) setState(() => _downloading = null);
    }
  }

  Future<void> _selectModel() async {
    setState(() => _isPicking = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['gguf'],
        withData: false,
      );
      if (!mounted || result == null) return;
      final path = result.files.single.path;
      if (path == null || !path.toLowerCase().endsWith('.gguf')) {
        throw const FormatException('Pilih file GGUF yang dapat diakses.');
      }
      final file = File(path);
      if (!await file.exists() || await file.length() == 0) {
        throw const FormatException('File model tidak ada atau kosong.');
      }
      await widget.aiService.loadModel(path);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat model: $error')),
      );
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Model lokal')),
      body: AnimatedBuilder(
        animation: widget.aiService,
        builder: (context, _) {
          final service = widget.aiService;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Model berjalan di perangkat. File model tidak disertakan di aplikasi.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              if (service.modelPath case final path?) ...[
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.memory),
                    title: const Text('Model aktif'),
                    subtitle: Text(path, maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: IconButton(
                      tooltip: 'Lepas model',
                      onPressed: service.isLoading ? null : service.unloadModel,
                      icon: const Icon(Icons.eject),
                    ),
                  ),
                ),
              ] else
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.info_outline),
                    title: Text('Belum ada model aktif'),
                    subtitle: Text('Impor file GGUF dari penyimpanan perangkat.'),
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _isPicking || _downloading != null || service.isLoading
                    ? null
                    : _selectModel,
                icon: const Icon(Icons.file_open),
                label: Text(service.isLoading || _isPicking ? 'Memuat model…' : 'Pilih file GGUF'),
              ),
              if (service.errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(service.errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 20),
              Text('Unduh model', style: Theme.of(context).textTheme.titleMedium),
              for (final model in _catalog)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(model.name),
                  subtitle: _downloading == model.url
                      ? LinearProgressIndicator(value: _progress)
                      : Text(model.info),
                  trailing: IconButton(
                    tooltip: 'Unduh dan muat',
                    icon: const Icon(Icons.download),
                    onPressed:
                        _isPicking || _downloading != null || service.isLoading
                            ? null
                            : () => _downloadAndLoad(model.url),
                  ),
                ),
              const SizedBox(height: 16),
              const Text('Model besar memerlukan RAM dan ruang penyimpanan yang memadai.'),
            ],
          );
        },
      ),
    );
  }
}
