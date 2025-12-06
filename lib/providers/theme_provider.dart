import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ThemeState {
  final String key;
  final Color accent;
  const ThemeState({required this.key, required this.accent});

  Color get onAccent =>
      accent.computeLuminance() > 0.5 ? Colors.black : Colors.white;
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<ThemeState> {
  ThemeNotifier() : super(const ThemeState(key: 'dark', accent: Colors.black)) {
    final box = Hive.box('game');
    final saved = box.get('theme_key', defaultValue: 'dark') as String;
    state = _stateForKey(saved);
  }

  ThemeState _stateForKey(String key) {
    switch (key) {
      case 'light':
        return ThemeState(key: key, accent: const Color(0xFF607D8B));
      case 'violet':
        return ThemeState(key: key, accent: Colors.deepPurple);
      case 'emerald':
        return ThemeState(key: key, accent: const Color(0xFF2E7D32));
      case 'dark':
      default:
        return ThemeState(key: 'dark', accent: Colors.black);
    }
  }

  void setTheme(String key) {
    final next = _stateForKey(key);
    state = next;
    final box = Hive.box('game');
    box.put('theme_key', next.key);
  }
}
