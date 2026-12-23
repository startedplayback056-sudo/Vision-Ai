import 'package:flutter/material.dart';

import '../core/widgets/feature_placeholder.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Riwayat')),
        body: const FeaturePlaceholder(
          title: 'Riwayat percakapan',
          description: 'Percakapan yang disimpan akan muncul di sini.',
        ),
      );
}
