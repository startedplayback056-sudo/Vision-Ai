import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

const _workspaceExtensions = {
  'txt', 'md', 'json', 'xml', 'html', 'css', 'js', 'ts', 'py', 'dart',
  'java', 'kt', 'c', 'h', 'cpp', 'hpp', 'yaml', 'yml', 'csv', 'sql',
};
const _maxWorkspaceFileBytes = 1024 * 1024;
const _maxWorkspaceTotalBytes = 5 * 1024 * 1024;

bool isSupportedWorkspaceFile(String name, int bytes) {
  final dot = name.lastIndexOf('.');
  final extension = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  return _workspaceExtensions.contains(extension) &&
      bytes >= 0 &&
      bytes <= _maxWorkspaceFileBytes;
}

class _WorkspaceFile {
  const _WorkspaceFile({
    required this.name,
    required this.path,
    required this.content,
    required this.bytes,
  });

  final String name;
  final String path;
  final String content;
  final int bytes;
}

class WorkspaceScreen extends StatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  static const _maxFiles = 10;

  final _files = <_WorkspaceFile>[];
  _WorkspaceFile? _selected;
  bool _isImporting = false;

  Future<void> _importFiles() async {
    setState(() => _isImporting = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: _workspaceExtensions.toList(),
        allowMultiple: true,
        withData: false,
      );
      if (!mounted || result == null) return;

      final remainingSlots = _maxFiles - _files.length;
      if (remainingSlots <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Workspace sudah mencapai batas 10 file.')),
        );
        return;
      }
      final selectedFiles = result.files.take(remainingSlots).toList();
      final totalExisting = _files.fold<int>(0, (sum, file) => sum + file.bytes);
      var total = totalExisting;
      final imported = <_WorkspaceFile>[];
      final skipped = <String>[];

      for (final picked in selectedFiles) {
        final path = picked.path;
        if (path == null) {
          skipped.add('${picked.name}: format/path tidak didukung');
          continue;
        }
        if (_files.any((file) => file.path == path) || imported.any((file) => file.path == path)) {
          continue;
        }

        final file = File(path);
        try {
          if (!await file.exists()) {
            skipped.add('${picked.name}: file tidak dapat diakses');
            continue;
          }
          final bytes = await file.length();
          if (!isSupportedWorkspaceFile(picked.name, bytes) ||
              total + bytes > _maxWorkspaceTotalBytes) {
            skipped.add('${picked.name}: format atau batas ukuran tidak sesuai');
            continue;
          }
          final content = await file.readAsString(encoding: utf8);
          imported.add(_WorkspaceFile(
            name: picked.name,
            path: path,
            content: content,
            bytes: bytes,
          ));
          total += bytes;
        } on FormatException {
          skipped.add('${picked.name}: bukan berkas teks UTF-8');
        } on FileSystemException {
          skipped.add('${picked.name}: file tidak dapat dibaca');
        }
      }

      if (!mounted) return;
      setState(() {
        _files.addAll(imported);
        if (_selected == null && imported.isNotEmpty) _selected = imported.first;
      });
      if (result.files.length > remainingSlots) skipped.add('Workspace dibatasi $_maxFiles file total.');
      if (skipped.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sebagian file dilewati: ${skipped.join('; ')}')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impor gagal: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  void _removeFile(_WorkspaceFile file) {
    setState(() {
      _files.remove(file);
      if (identical(_selected, file)) {
        _selected = _files.isEmpty ? null : _files.first;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workspace'),
        actions: [
          IconButton(
            tooltip: 'Impor file',
            onPressed: _isImporting ? null : _importFiles,
            icon: _isImporting
                ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.file_upload_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(child: Text('${_files.length} file • batas 1 MiB/file, 5 MiB total')),
                TextButton.icon(
                  onPressed: _isImporting ? null : _importFiles,
                  icon: const Icon(Icons.add),
                  label: const Text('Impor'),
                ),
              ],
            ),
          ),
          if (_files.isEmpty)
            const Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Impor file teks atau kode untuk dibaca di sini. File hanya ditampilkan; skrip tidak dijalankan dan HTML tidak dieksekusi.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            )
          else ...[
            SizedBox(
              height: 150,
              child: ListView.builder(
                itemCount: _files.length,
                itemBuilder: (context, index) {
                  final file = _files[index];
                  return ListTile(
                    dense: true,
                    selected: identical(file, selected),
                    leading: const Icon(Icons.description_outlined),
                    title: Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${(file.bytes / 1024).ceil()} KiB'),
                    trailing: IconButton(
                      tooltip: 'Keluarkan file',
                      onPressed: () => _removeFile(file),
                      icon: const Icon(Icons.close),
                    ),
                    onTap: () => setState(() => _selected = file),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            if (selected != null)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(selected.path, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                        child: SelectableText(
                          selected.content,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
