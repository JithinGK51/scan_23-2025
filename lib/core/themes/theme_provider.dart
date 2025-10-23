import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_theme.dart';

final themeProvider = StateNotifierProvider<ThemeNotifier, AppThemeMode>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<AppThemeMode> {
  ThemeNotifier() : super(AppThemeMode.system);

  void setTheme(AppThemeMode theme) {
    state = theme;
  }

  void toggleTheme() {
    switch (state) {
      case AppThemeMode.light:
        state = AppThemeMode.dark;
        break;
      case AppThemeMode.dark:
        state = AppThemeMode.hacker;
        break;
      case AppThemeMode.hacker:
        state = AppThemeMode.light;
        break;
      case AppThemeMode.system:
        state = AppThemeMode.light;
        break;
    }
  }

  ThemeData getCurrentTheme() {
    switch (state) {
      case AppThemeMode.light:
        return AppTheme.getLightTheme();
      case AppThemeMode.dark:
        return AppTheme.getDarkTheme();
      case AppThemeMode.hacker:
        return AppTheme.getHackerTheme();
      case AppThemeMode.system:
        return AppTheme.getDarkTheme(); // Default to dark
    }
  }

  // NeumorphicThemeData getCurrentNeumorphicTheme() {
  //   return AppTheme.getNeumorphicTheme(state);
  // }

  String getThemeDisplayName() {
    switch (state) {
      case AppThemeMode.light:
        return 'Light';
      case AppThemeMode.dark:
        return 'Dark';
      case AppThemeMode.hacker:
        return 'Hacker';
      case AppThemeMode.system:
        return 'System';
    }
  }
}
