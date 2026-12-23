import 'package:flutter/material.dart';

import '../core/widgets/feature_placeholder.dart';

class ModelsScreen extends StatelessWidget {
  const ModelsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Model')),
        body: const FeaturePlaceholder(
          title: 'Model lokal',
          description: 'Impor atau unduh model GGUF akan tersedia di sini.',
        ),
      );
}
