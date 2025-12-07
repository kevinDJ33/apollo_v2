import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_mode.dart';
import '../providers/ad_counter_provider.dart';
import '../providers/ads_provider.dart';
import '../providers/game_provider.dart';
import '../providers/theme_provider.dart';
import '../services/daily_limit_service.dart';
import '../widgets/textured_button.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _dailyLimitService = DailyLimitService();
  final AudioPlayer _selectPlayer =
      AudioPlayer(playerId: 'select_player')..setReleaseMode(ReleaseMode.stop);

  @override
  void dispose() {
    _selectPlayer.dispose();
    super.dispose();
  }

  Future<void> _playSelectSound() async {
    try {
      await _selectPlayer.stop();
      await _selectPlayer.play(
        AssetSource('sfx/select-game.mp3'),
        volume: 1.0,
      );
    } catch (_) {
      // ignore audio failures to keep UX smooth
    }
  }

  Future<int> _remaining(GameMode mode) {
    return _dailyLimitService.getRemainingPlays(mode, unlimited: false);
  }

  Future<void> _openGame(GameMode mode, bool isDaily) async {
    await _playSelectSound();

    if (isDaily) {
      final remaining = await _remaining(mode);
      if (remaining <= 0) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('今日はもうプレイ回数がありません。')));
        return;
      }
    }

    if (!isDaily) {
      final current = ref.read(gameProvider);
      final isSameOngoing =
          current != null &&
          !current.isDaily &&
          current.mode == mode &&
          !current.isFinished;

      if (!isSameOngoing) {
        ref.read(interstitialAdProvider).show();
        ref.read(adCounterProvider.notifier).reset();
      }
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(mode: mode, isDaily: isDaily),
      ),
    );
  }

  Widget _modeCard(GameMode mode, ThemeState theme) {
    final accent = theme.accent;
    final onAccent = theme.onAccent;

    return FutureBuilder<int>(
      future: _remaining(mode),
      builder: (context, snap) {
        final remaining = snap.data;

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                mode.label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '今日の残り: ${remaining ?? '-'} / ${DailyLimitService.maxPlaysPerDay}',
                style: const TextStyle(color: Colors.black87),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TexturedButton(
                      label: 'デイリー',
                      onPressed: () => _openGame(mode, true),
                      primary: true,
                      accent: accent,
                      onAccent: onAccent,
                      textureKey: theme.textureKey,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TexturedButton(
                      label: '∞ 無限 ',
                      onPressed: () => _openGame(mode, false),
                      primary: false,
                      accent: accent,
                      onAccent: onAccent,
                      textureKey: theme.textureKey,
                      outlined: true,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Japanese Wordle'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ShopScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _modeCard(GameMode.fiveLetters, theme),
          _modeCard(GameMode.fourLetters, theme),
          _modeCard(GameMode.yojijukugo, theme),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Text(
              'デイリーモードは1日5回まで。∞モードは何回でも遊べます（広告表示）。',
              style: TextStyle(fontSize: 12, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
