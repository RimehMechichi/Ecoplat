import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';

final themeModeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(
  ThemeNotifier.new,
);

final isDarkModeProvider = Provider<bool>((ref) {
  return ref.watch(themeModeProvider) == ThemeMode.dark;
});

final currentThemeProvider = Provider<ThemeData>((ref) {
  return switch (ref.watch(themeModeProvider)) {
    ThemeMode.dark => AppTheme.darkTheme,
    _ => AppTheme.lightTheme,
  };
});

class ThemeNotifier extends Notifier<ThemeMode> {
  static const String _themeKey = 'theme_mode';

  @override
  ThemeMode build() {
    _loadTheme();
    return ThemeMode.light; // Default to light theme
  }

  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final index = prefs.getInt(_themeKey);
      if (index != null && index < ThemeMode.values.length) {
        state = ThemeMode.values[index];
      } else {
        // Default to light theme
        state = ThemeMode.light;
      }
    } catch (e) {
      state = ThemeMode.light;
    }
  }

  Future<void> toggleTheme() async {
    await setTheme(state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_themeKey, mode.index);
    } catch (e) {
      debugPrint('Error saving theme: $e');
    }
  }

  Future<void> setLightTheme() async => setTheme(ThemeMode.light);
  Future<void> setDarkTheme() async => setTheme(ThemeMode.dark);
  Future<void> setSystemTheme() async => setTheme(ThemeMode.system);

  String get currentThemeName => switch (state) {
    ThemeMode.light => 'Clair',
    ThemeMode.dark => 'Sombre',
    ThemeMode.system => 'Système',
  };

  IconData get currentThemeIcon => switch (state) {
    ThemeMode.light => Icons.light_mode,
    ThemeMode.dark => Icons.dark_mode,
    ThemeMode.system => Icons.settings,
  };

  bool isDarkModeActive(BuildContext context) => switch (state) {
    ThemeMode.light => false,
    ThemeMode.dark => true,
    ThemeMode.system =>
      MediaQuery.platformBrightnessOf(context) == Brightness.dark,
  };
}