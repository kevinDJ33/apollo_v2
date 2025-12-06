import 'package:apollo_v2/providers/theme_provider.dart';
import 'package:apollo_v2/widgets/textured_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final notifier = ref.read(themeProvider.notifier);

    final choices = [
      _ColorChoice('dark', 'ダーク', Colors.black),
      _ColorChoice('light', 'ライト', const Color(0xFF607D8B)),
      _ColorChoice('violet', 'バイオレット', Colors.deepPurple),
      _ColorChoice('emerald', 'エメラルド', const Color(0xFF2E7D32)),
    ];

    final textures = const [
      _TextureChoice('glass', 'グラス', '柔らかいガラス調'),
      _TextureChoice('hatch', 'ハッチ', '斜線パターン'),
      _TextureChoice('dots', 'ドット', '細かなドット'),
      _TextureChoice('flat', 'フラット', 'シンプル'),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('設定'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'テーマカラー',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: choices.map((c) {
              final selected = theme.key == c.key;
              final onColor = c.color.computeLuminance() > 0.5
                  ? Colors.black
                  : Colors.white;
              return TexturedButton(
                label: c.label,
                primary: selected,
                accent: c.color,
                onAccent: onColor,
                textureKey: theme.textureKey,
                outlined: !selected,
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 12,
                ),
                onPressed: () => notifier.setTheme(c.key),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text(
            'タイル質感',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: textures.map((t) {
              final selected = theme.textureKey == t.key;
              return TexturedButton(
                label: '${t.label} (${t.note})',
                primary: selected,
                accent: Colors.black87,
                onAccent: Colors.white,
                textureKey: t.key,
                outlined: !selected,
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 12,
                ),
                onPressed: () => notifier.setTexture(t.key),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text(
            '選んだカラーがアプリ内のアクセントに反映されます。',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class _ColorChoice {
  final String key;
  final String label;
  final Color color;

  _ColorChoice(this.key, this.label, this.color);
}

class _TextureChoice {
  final String key;
  final String label;
  final String note;
  const _TextureChoice(this.key, this.label, this.note);
}
