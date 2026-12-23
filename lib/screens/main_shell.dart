import 'package:flutter/material.dart';

import '../data/inference/local_ai_service.dart';
import 'chat_screen.dart';
import 'history_screen.dart';
import 'models_screen.dart';
import 'settings_screen.dart';
import 'workspace_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({required this.aiService, super.key});

  final LocalAiService aiService;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      ChatScreen(aiService: widget.aiService),
      ModelsScreen(aiService: widget.aiService),
      const WorkspaceScreen(),
      HistoryScreen(
        aiService: widget.aiService,
        onOpenConversation: () => setState(() => _selectedIndex = 0),
      ),
      const SettingsScreen(),
    ];
  }

  static const _destinations = <NavigationDestination>[
    NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
    NavigationDestination(icon: Icon(Icons.memory), label: 'Model'),
    NavigationDestination(icon: Icon(Icons.code), label: 'Workspace'),
    NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
    NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Setelan'),
  ];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: _pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        destinations: _destinations,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
