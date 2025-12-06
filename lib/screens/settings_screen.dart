import 'package:apollo_v2/providers/theme_provider.dart';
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
            spacing: 12,
            runSpacing: 12,
            children: choices.map((c) {
              final selected = theme.key == c.key;
              final onColor =
                  c.color.computeLuminance() > 0.5 ? Colors.black : Colors.white;
              return ChoiceChip(
                label: Text(c.label),
                selected: selected,
                onSelected: (_) => notifier.setTheme(c.key),
                selectedColor: c.color,
                labelStyle: TextStyle(
                  color: selected ? onColor : Colors.black87,
                ),
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                    color: selected ? c.color : Colors.grey.shade300,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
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
