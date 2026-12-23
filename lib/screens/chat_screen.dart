import 'package:flutter/material.dart';

import '../core/widgets/feature_placeholder.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Vision AI')),
        body: const FeaturePlaceholder(
          title: 'Chat',
          description: 'Pilih model lokal untuk mulai percakapan.',
        ),
      );
}
