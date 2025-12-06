import 'package:apollo_v2/models/game_state.dart';
import 'package:apollo_v2/providers/ad_counter_provider.dart';
import 'package:apollo_v2/providers/ads_provider.dart';
import 'package:apollo_v2/providers/infinite_game_counter_provider.dart';
import 'package:apollo_v2/utils/show_toast.dart';
import 'package:apollo_v2/widgets/kanji_input_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../models/game_mode.dart';
import '../providers/game_provider.dart';
import '../utils/share_result.dart';
import '../widgets/game_board.dart';

class GameScreen extends ConsumerWidget {
  final GameMode mode;
  final bool isDaily;

  const GameScreen({super.key, required this.mode, required this.isDaily});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);
    final infiniteCount = isDaily
        ? 0
        : ref.watch(
            infiniteGameCounterProvider.select((state) => state[mode] ?? 0),
          );

    // Load saved game (or start new)
    if (gameState == null ||
        gameState.mode != mode ||
        gameState.isDaily != isDaily) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifier.loadGameOrStart(mode, isDaily);
      });

      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: Text('${mode.label} ${isDaily ? "デイリー" : "∞"}')),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isDaily)
            Padding(
              padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
              child: Text(
                '∞モード ${infiniteCount}ゲーム目',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),

          // ─────────── GAME BOARD ───────────
          Expanded(
            child: Center(
              child: SizedBox(height: 300, child: GameBoard(state: gameState)),
            ),
          ),

          // ─────────── FINISHED UI ───────────
          if (gameState.isFinished)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Text(
                    gameState.isWin ? '正解！' : '残念！答え：${gameState.answer}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),

                  ElevatedButton.icon(
                    icon: const Icon(Icons.share),
                    label: const Text('結果をシェア'),
                    onPressed: () {
                      final text = generateShareText(gameState);
                      Share.share(text);
                    },
                  ),

                  const SizedBox(height: 8),

                  ElevatedButton(
                    onPressed: () {
                      // ★ ゲーム回数カウント取得
                      final counter = ref.read(adCounterProvider.notifier);
                      final count = ref.read(adCounterProvider);
                      final infiniteCounter =
                          ref.read(infiniteGameCounterProvider.notifier);

                      bool shouldShowAd = false;

                      // 負けた場合は必ず広告を表示し、∞カウントをリセット
                      final isLose = gameState.isFinished && !gameState.isWin;
                      if (isLose && !isDaily) {
                        shouldShowAd = true;
                        infiniteCounter.reset(mode);
                      } else {
                        // ① 最初のゲーム終了 → 必ず広告
                        if (count == 0) {
                          shouldShowAd = true;
                        }
                        // ② その後 4 ゲームごと → 1, 5, 9, 13...
                        else if ((count + 1) % 4 == 1) {
                          shouldShowAd = true;
                        }
                      }

                      // 広告を表示
                      if (shouldShowAd) {
                        final ad = ref.read(interstitialAdProvider);
                        ad.show();
                      }

                      // カウンター増やす
                      counter.increment();

                      notifier.startNewGame(mode, isDaily: isDaily);
                    },
                    child: const Text('もう一度'),
                  ),
                ],
              ),
            ),

          // ─────────── ACTIVE KEYBOARD ───────────
          if (!gameState.isFinished) buildKeyboard(context, gameState, ref),
        ],
      ),
    );
  }

  Widget buildKeyboard(
    BuildContext context,
    GameState gameState,
    WidgetRef ref,
  ) {
    final notifier = ref.read(gameProvider.notifier);
    final mode = gameState.mode;
    final requiredLength = mode.wordLength;
    final isKanji = mode.isKanjiMode;

    return KanjiInputField(
      requiredLength: requiredLength,
      kanjiOnly: isKanji,
      onSubmit: (value) {
        // 入力テキストを 1 文字ずつマスに入れる
        for (final c in value.characters) {
          notifier.addChar(c);
        }
        // 行を送信（flip アニメーション）
        notifier.submitRow();
      },
      onInvalid: () {
        showTopToast(
          context,
          isKanji
              ? "四字熟語は漢字${requiredLength}文字で入力してください"
              : "ひらがな${requiredLength}文字で入力してください",
        );
      },
    );
  }
}
