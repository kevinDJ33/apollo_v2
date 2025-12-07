import 'package:apollo_v2/models/game_state.dart';
import 'package:apollo_v2/providers/ad_counter_provider.dart';
import 'package:apollo_v2/providers/ads_provider.dart';
import 'package:apollo_v2/providers/infinite_game_counter_provider.dart';
import 'package:apollo_v2/providers/theme_provider.dart';
import 'package:apollo_v2/utils/show_toast.dart';
import 'package:apollo_v2/widgets/kanji_input_field.dart';
import 'package:apollo_v2/widgets/textured_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import 'package:share_plus/share_plus.dart';

import '../models/game_mode.dart';
import '../providers/game_provider.dart';
import '../utils/share_result.dart';
import '../widgets/game_board.dart';

class GameScreen extends ConsumerStatefulWidget {
  final GameMode mode;
  final bool isDaily;

  const GameScreen({super.key, required this.mode, required this.isDaily});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final mode = widget.mode;
    final isDaily = widget.isDaily;
    final gameState = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);
    final theme = ref.watch(themeProvider);
    final accent = theme.accent;
    final onAccent = theme.onAccent;

    final infiniteCount = isDaily
        ? 0
        : ref.watch(
            infiniteGameCounterProvider.select((state) => state[mode] ?? 0),
          );
    final viewInsets = MediaQuery.of(context).viewInsets;

    if (gameState == null ||
        gameState.mode != mode ||
        gameState.isDaily != isDaily) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifier.loadGameOrStart(mode, isDaily);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final showConfetti = gameState.isFinished && gameState.isWin;
    if (showConfetti) {
      _confetti.play();
    } else {
      _confetti.stop();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: _SimpleCard(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            SizedBox(
                              width: 42,
                              child: IconButton(
                                icon: const Icon(Icons.arrow_back),
                                color: accent,
                                padding: EdgeInsets.zero,
                                visualDensity: VisualDensity.compact,
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  isDaily
                                      ? '${mode.label} デイリー'
                                      : '∞モード $infiniteCountゲーム目',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 42),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: SizedBox(
                                height: 300,
                                child: Center(
                                  child: GameBoard(state: gameState),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (gameState.isFinished)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: _SimpleCard(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        Text(
                          gameState.isWin ? '正解！' : '残念！答え：${gameState.answer}',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TexturedButton(
                          label: '結果をシェア',
                          icon: Icons.share,
                          onPressed: () {
                            final text = generateShareText(gameState);
                            Share.share(text);
                          },
                          primary: true,
                          accent: accent,
                          onAccent: onAccent,
                          textureKey: theme.textureKey,
                        ),
                        const SizedBox(height: 8),
                        TexturedButton(
                          label: 'もう一度',
                          onPressed: () {
                            final counter = ref.read(
                              adCounterProvider.notifier,
                            );
                            final count = ref.read(adCounterProvider);
                            final infiniteCounter = ref.read(
                              infiniteGameCounterProvider.notifier,
                            );

                            bool shouldShowAd = false;
                            final isLose =
                                gameState.isFinished && !gameState.isWin;
                            if (isLose && !isDaily) {
                              shouldShowAd = true;
                              infiniteCounter.reset(mode);
                            } else {
                              if (count == 0) {
                                shouldShowAd = true;
                              } else if ((count + 1) % 4 == 1) {
                                shouldShowAd = true;
                              }
                            }

                            if (shouldShowAd) {
                              ref.read(interstitialAdProvider).show();
                            }

                            counter.increment();
                            notifier.startNewGame(mode, isDaily: isDaily);
                          },
                          primary: false,
                          accent: accent,
                          onAccent: onAccent,
                          textureKey: theme.textureKey,
                          outlined: true,
                        ),
                      ],
                    ),
                  ),
                ),
              if (!gameState.isFinished)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    10,
                    4,
                    10,
                    viewInsets.bottom == 0 ? 14 : 4,
                  ),
                  child: _SimpleCard(
                    padding: EdgeInsets.zero,
                    child: buildKeyboard(
                      context,
                      gameState,
                      ref,
                      accent,
                      onAccent,
                      theme.textureKey,
                    ),
                  ),
                ),
            ],
          ),
          if (showConfetti)
            Positioned.fill(
              child: IgnorePointer(
                child: ConfettiWidget(
                  confettiController: _confetti,
                  blastDirectionality: BlastDirectionality.explosive,
                  emissionFrequency: 0.02,
                  numberOfParticles: 30,
                  minBlastForce: 6,
                  maxBlastForce: 12,
                  gravity: 0.6,
                  shouldLoop: true,
                  colors: const [
                    Colors.pink,
                    Colors.orange,
                    Colors.amber,
                    Colors.white,
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget buildKeyboard(
    BuildContext context,
    GameState gameState,
    WidgetRef ref,
    Color accent,
    Color onAccent,
    String textureKey,
  ) {
    final notifier = ref.read(gameProvider.notifier);
    final requiredLength = gameState.mode.wordLength;
    final isKanji = gameState.mode.isKanjiMode;

    return KanjiInputField(
      requiredLength: requiredLength,
      kanjiOnly: isKanji,
      accentColor: accent,
      onAccentColor: onAccent,
      textureKey: textureKey,
      onSubmit: (value) {
        for (final c in value.characters) {
          notifier.addChar(c);
        }
        notifier.submitRow();
      },
      onInvalid: () {
        showTopToast(
          context,
          isKanji
              ? '四字熟語は漢字$requiredLength文字で入力してください'
              : 'ひらがな$requiredLength文字で入力してください',
        );
      },
    );
  }
}

class _SimpleCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  const _SimpleCard({required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
