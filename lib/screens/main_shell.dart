import 'package:flutter/material.dart';

import 'chat_screen.dart';
import 'history_screen.dart';
import 'models_screen.dart';
import 'settings_screen.dart';
import 'workspace_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _pages = <Widget>[
    ChatScreen(),
    ModelsScreen(),
    WorkspaceScreen(),
    HistoryScreen(),
    SettingsScreen(),
  ];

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
      body: SafeArea(child: _pages[_selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        destinations: _destinations,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
