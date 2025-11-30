import 'package:apollo_v2/models/game_state.dart';
import 'package:apollo_v2/utils/show_toast.dart';
import 'package:apollo_v2/widgets/kanji_input_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../models/game_mode.dart';
import '../providers/game_provider.dart';
import '../utils/share_result.dart';
import '../widgets/game_board.dart';
import '../widgets/twelve_key_keyboard.dart';

class GameScreen extends ConsumerWidget {
  final GameMode mode;
  final bool isDaily;

  const GameScreen({super.key, required this.mode, required this.isDaily});

  /// KEYBOARD SELECTOR — Kanji mode OR kana flick keyboard
  Widget buildKeyboard(
    BuildContext context,
    GameState gameState,
    WidgetRef ref,
  ) {
    final notifier = ref.read(gameProvider.notifier);

    // -------------------------------
    //  KANJI MODE KEYBOARD
    // -------------------------------
    if (gameState.mode.isKanjiMode) {
      return KanjiInputField(
        onSubmit: (value) {
          for (final c in value.characters) {
            notifier.addKanji(c);
          }
          notifier.submitRow();
        },
        onInvalid: () {
          showTopToast(context, "四字熟語は4文字の漢字で入力してください");
        },
      );
    }

    // -------------------------------
    //  NORMAL 12-KEY KANA KEYBOARD
    // -------------------------------
    return TwelveKeyFlickKeyboard(
      onKey: notifier.addChar,
      onBackspace: notifier.removeChar,
      onEnter: notifier.submitRow,
      onDakuten: notifier.applyDakuten,
      onHandakuten: notifier.applyHandakuten,
      onSmall: notifier.applySmall,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);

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
        children: [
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

                  // SHARE BUTTON
                  ElevatedButton.icon(
                    icon: const Icon(Icons.share),
                    label: const Text('結果をシェア'),
                    onPressed: () {
                      final text = generateShareText(gameState);
                      Share.share(text);

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("共有メニューを開きました")),
                      );
                    },
                  ),

                  const SizedBox(height: 8),

                  ElevatedButton(
                    onPressed: () {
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
}
