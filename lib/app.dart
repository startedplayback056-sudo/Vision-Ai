import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'data/inference/local_ai_service.dart';
import 'screens/main_shell.dart';

class VisionAiApp extends StatefulWidget {
  const VisionAiApp({super.key});

  @override
  State<VisionAiApp> createState() => _VisionAiAppState();
}

class _VisionAiAppState extends State<VisionAiApp> {
  final _aiService = LocalAiService();

  @override
  void dispose() {
    _aiService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vision AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: MainShell(aiService: _aiService),
    );
  }
}
