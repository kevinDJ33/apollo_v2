import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ThemeState {
  final String key;
  final Color accent;
  final String textureKey;
  const ThemeState({
    required this.key,
    required this.accent,
    required this.textureKey,
  });

  Color get onAccent =>
      accent.computeLuminance() > 0.5 ? Colors.black : Colors.white;
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<ThemeState> {
  ThemeNotifier()
    : super(
        const ThemeState(
          key: 'dark',
          accent: Colors.black,
          textureKey: 'glass',
        ),
      ) {
    final box = Hive.box('game');
    final saved = box.get('theme_key', defaultValue: 'dark') as String;
    final savedTexture =
        box.get('tile_texture', defaultValue: 'glass') as String;
    state = _stateForKey(saved, savedTexture);
  }

  ThemeState _stateForKey(String key, String texture) {
    switch (key) {
      case 'light':
        return ThemeState(
          key: key,
          accent: const Color(0xFF607D8B),
          textureKey: texture,
        );
      case 'violet':
        return ThemeState(
          key: key,
          accent: Colors.deepPurple,
          textureKey: texture,
        );
      case 'emerald':
        return ThemeState(
          key: key,
          accent: const Color(0xFF2E7D32),
          textureKey: texture,
        );
      case 'dark':
      default:
        return ThemeState(
          key: 'dark',
          accent: Colors.black,
          textureKey: texture,
        );
    }
  }

  void setTheme(String key) {
    final next = _stateForKey(key, state.textureKey);
    state = next;
    final box = Hive.box('game');
    box.put('theme_key', next.key);
  }

  void setTexture(String textureKey) {
    final next = ThemeState(
      key: state.key,
      accent: state.accent,
      textureKey: textureKey,
    );
    state = next;
    final box = Hive.box('game');
    box.put('tile_texture', textureKey);
  }
}
