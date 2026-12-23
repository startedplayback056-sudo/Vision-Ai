import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../data/inference/local_ai_service.dart';

class ModelsScreen extends StatefulWidget {
  const ModelsScreen({required this.aiService, super.key});

  final LocalAiService aiService;

  @override
  State<ModelsScreen> createState() => _ModelsScreenState();
}

class _ModelsScreenState extends State<ModelsScreen> {
  bool _isPicking = false;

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
                onPressed: _isPicking || service.isLoading ? null : _selectModel,
                icon: const Icon(Icons.file_open),
                label: Text(service.isLoading || _isPicking ? 'Memuat model…' : 'Pilih file GGUF'),
              ),
              if (service.errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(service.errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 16),
              const Text('Model besar memerlukan RAM dan ruang penyimpanan yang memadai.'),
            ],
          );
        },
      ),
    );
  }
}
