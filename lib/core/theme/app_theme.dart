import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const _background = Color(0xFF101318);
  static const _surface = Color(0xFF1C222B);
  static const _silver = Color(0xFFC7CED8);
  static const _iceBlue = Color(0xFF91C7F5);

  static final dark = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: _background,
    colorScheme: const ColorScheme.dark(
      primary: _iceBlue,
      secondary: _silver,
      surface: _surface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: _background,
      foregroundColor: _silver,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: _surface,
      indicatorColor: _iceBlue.withValues(alpha: 0.18),
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 12),
      ),
    ),
    useMaterial3: true,
  );
}
