import 'package:flutter/material.dart';

import '../core/widgets/feature_placeholder.dart';

class WorkspaceScreen extends StatelessWidget {
  const WorkspaceScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Workspace')),
        body: const FeaturePlaceholder(
          title: 'Code Workspace',
          description: 'Impor dan analisis berkas proyek akan tersedia di sini.',
        ),
      );
}
