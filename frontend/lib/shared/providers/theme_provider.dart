import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Provider para SharedPreferences
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences not initialized');
});

// Theme mode state
class ThemeState {
  final ThemeMode themeMode;
  final bool isLoading;

  const ThemeState({required this.themeMode, this.isLoading = false});

  ThemeState copyWith({ThemeMode? themeMode, bool? isLoading}) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// Theme Notifier
class ThemeNotifier extends Notifier<ThemeState> {
  static const String _themeKey = 'theme_mode';

  @override
  ThemeState build() {
    // Load theme synchronously during build
    final prefs = ref.read(sharedPreferencesProvider);
    final themeString = prefs.getString(_themeKey);

    if (themeString != null) {
      final themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.toString() == themeString,
        orElse: () => ThemeMode.system,
      );
      return ThemeState(themeMode: themeMode);
    }

    return const ThemeState(themeMode: ThemeMode.system);
  }

  Future<void> _saveTheme(ThemeMode mode) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_themeKey, mode.toString());
  }

  Future<void> toggleTheme() async {
    // Cycle: system -> light -> dark -> system
    final ThemeMode newMode;
    switch (state.themeMode) {
      case ThemeMode.system:
        newMode = ThemeMode.light;
        break;
      case ThemeMode.light:
        newMode = ThemeMode.dark;
        break;
      case ThemeMode.dark:
        newMode = ThemeMode.system;
        break;
    }

    await setTheme(newMode);
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = state.copyWith(isLoading: true);

    await _saveTheme(mode);

    state = state.copyWith(themeMode: mode, isLoading: false);
  }
}

// Theme Provider
final themeProvider = NotifierProvider<ThemeNotifier, ThemeState>(() {
  return ThemeNotifier();
});
