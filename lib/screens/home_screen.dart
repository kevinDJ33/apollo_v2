import 'package:apollo_v2/providers/ad_counter_provider.dart';
import 'package:apollo_v2/providers/ads_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../models/game_mode.dart';
import '../services/daily_limit_service.dart';
import 'game_screen.dart';
import 'shop_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _dailyLimitService = DailyLimitService();

  Future<int> _remaining(GameMode mode) {
    // ★ サブスク廃止のため always unlimited = false
    return _dailyLimitService.getRemainingPlays(mode, unlimited: false);
  }

  Future<void> _openGame(GameMode mode, bool isDaily) async {
    // ★ デイリー制限チェック（サブスク無し）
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

    // ★ 無限モード → ゲーム開始前に広告を1回表示
    if (!isDaily) {
      final current = ref.read(gameProvider);
      final isSameOngoing = current != null &&
          !current.isDaily &&
          current.mode == mode &&
          !current.isFinished;

      if (!isSameOngoing) {
        final ad = ref.read(interstitialAdProvider);
        ad.show();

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

  Widget _modeCard(GameMode mode) {
    return FutureBuilder<int>(
      future: _remaining(mode),
      builder: (context, snap) {
        final remaining = snap.data;

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(mode.label, style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 8),

                // サブスク無し → デイリー残数の表示のみ
                Text(
                  '今日の残り: ${remaining ?? '-'} / ${DailyLimitService.maxPlaysPerDay}',
                ),

                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () => _openGame(mode, true),
                      child: const Text('デイリー'),
                    ),
                    OutlinedButton(
                      onPressed: () => _openGame(mode, false),
                      child: const Text('∞ 無限'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Japanese Wordle'),
        actions: [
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
          _modeCard(GameMode.fiveLetters),
          _modeCard(GameMode.fourLetters),
          _modeCard(GameMode.yojijukugo),
          const SizedBox(height: 16),
          const Text(
            'デイリーモードは1日5回まで。∞モードは何回でも遊べます（広告表示）。',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
