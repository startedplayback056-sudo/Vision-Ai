import 'package:flutter/material.dart';

import '../core/widgets/feature_placeholder.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Setelan')),
        body: const FeaturePlaceholder(
          title: 'Pengaturan',
          description: 'Pengaturan inferensi dan penyimpanan akan tersedia di sini.',
        ),
      );
}
