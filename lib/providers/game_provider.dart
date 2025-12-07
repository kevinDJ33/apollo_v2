import 'dart:convert';
import 'package:apollo_v2/providers/ad_counter_provider.dart';
import 'package:apollo_v2/providers/infinite_game_counter_provider.dart';
import 'package:apollo_v2/services/daily_limit_service.dart';
import 'package:characters/characters.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:audioplayers/audioplayers.dart';

import '../models/game_state.dart';
import '../models/game_mode.dart';
import '../models/tile_status.dart';
import '../services/word_service.dart';

/// ------------------------------
///  GAME PROVIDER
/// ------------------------------
final gameProvider = StateNotifierProvider<GameNotifier, GameState?>((ref) {
  return GameNotifier(ref);
});

class GameNotifier extends StateNotifier<GameState?> {
  final Ref ref;
  final box = Hive.box('game');
  final AudioPlayer _sfxPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);

  GameNotifier(this.ref) : super(null);

  // Save key (different for each mode & daily/infinite)
  String _key(GameMode mode, bool isDaily) =>
      "game_${mode.index}_${isDaily ? 'daily' : 'inf'}";

  // ------------------------------
  //  SAVE / LOAD
  // ------------------------------
  void _save() {
    final s = state;
    if (s == null) return;
    box.put(_key(s.mode, s.isDaily), jsonEncode(s.toJson()));
  }

  void loadGameOrStart(GameMode mode, bool isDaily) {
    final raw = box.get(_key(mode, isDaily));

    if (raw == null) {
      startNewGame(mode, isDaily: isDaily);
      return;
    }

    try {
      final loaded = GameState.fromJson(jsonDecode(raw));
      if (loaded.mode == mode && loaded.isDaily == isDaily) {
        state = loaded;
        return;
      }
    } catch (_) {}

    startNewGame(mode, isDaily: isDaily);
  }

  @override
  set state(GameState? newState) {
    super.state = newState;
    if (newState != null) _save();
  }

  // ------------------------------
  //  NEW GAME
  // ------------------------------
  void startNewGame(GameMode mode, {required bool isDaily}) {
    final service = WordService();

    final answer = isDaily
        ? service.getDailyWord(mode, DateTime.now())
        : service.getRandomWord(mode);

    state = GameState.initial(mode, answer, isDaily: isDaily);
  }

  // ------------------------------
  //  INPUT
  // ------------------------------
  void addChar(String char) {
    final s = state;
    if (s == null || s.isFinished) return;
    if (s.currentCol >= s.maxCols) return;

    final letters = _cloneLetters(s);
    letters[s.currentRow][s.currentCol] = _toHiragana(char);

    state = s.copyWith(boardLetters: letters, currentCol: s.currentCol + 1);
  }

  // ------------------------------
  //  SUBMIT ROW
  // ------------------------------
  void submitRow() {
    final s = state;
    if (s == null || s.isFinished) return;
    if (s.currentCol < s.maxCols) return;

    final guess = s.boardLetters[s.currentRow].join('');
    final answer = s.answer;
    final normalizedGuess = _normalizeKana(guess);
    final normalizedAnswer = _normalizeKana(answer);

    final statuses = _checkGuess(normalizedGuess, normalizedAnswer);
    final updatedStatuses = _cloneStatuses(s);
    updatedStatuses[s.currentRow] = statuses;

    final isWin = normalizedGuess == normalizedAnswer;
    final isLast = (s.currentRow == s.maxRows - 1);

    // --- START FLIP ---
    state = s.copyWith(
      boardStatuses: updatedStatuses,
      flipRow: s.currentRow,
      bounceRow: null,
    );
    state = state!.copyWith(flipRow: s.currentRow); // force flip

    // --- END FLIP after animation ---
    Future.delayed(Duration(milliseconds: (s.maxCols * 200) + 200), () {
      final now = state;
      if (now == null) return;

      // ------------------------------
      //  WIN
      // ------------------------------
      if (isWin) {
        state = now.copyWith(
          isFinished: true,
          isWin: true,
          bounceRow: s.currentRow,
          flipRow: null,
        );

        _playEndSound('sfx/win-game.mp3');

        if (!s.isDaily) {
          ref.read(infiniteGameCounterProvider.notifier).increment(s.mode);
        }

        // デイリー → カウント消費
        if (s.isDaily) {
          final daily = DailyLimitService();
          daily.consumePlayIfAvailable(s.mode);
        }

        // ∞モード → ゲーム回数カウント
        if (!s.isDaily) {
          ref.read(adCounterProvider.notifier).increment();
        }

        return;
      }

      // ------------------------------
      //  LOSE
      // ------------------------------
      if (isLast) {
        state = now.copyWith(isFinished: true, isWin: false, flipRow: null);

        _playEndSound('sfx/lose-game.mp3');

        if (s.isDaily) {
          final daily = DailyLimitService();
          daily.consumePlayIfAvailable(s.mode);
        }

        if (!s.isDaily) {
          ref.read(adCounterProvider.notifier).increment();
        }

        return;
      }

      // ------------------------------
      //  NEXT ROW
      // ------------------------------
      state = now.copyWith(
        currentRow: s.currentRow + 1,
        currentCol: 0,
        flipRow: null,
      );
    });
  }

  // ------------------------------
  //  HELPERS
  // ------------------------------
  List<List<String>> _cloneLetters(GameState s) =>
      List.generate(s.maxRows, (r) => List<String>.from(s.boardLetters[r]));

  List<List<TileStatus>> _cloneStatuses(GameState s) => List.generate(
        s.maxRows,
        (r) => List<TileStatus>.from(s.boardStatuses[r]),
      );

  Future<void> _playEndSound(String assetPath) async {
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(assetPath), volume: 1);
    } catch (_) {
      // Ignore sound failures to avoid breaking gameplay
    }
  }

  List<TileStatus> _checkGuess(String guess, String answer) {
    final guessChars = guess.characters.toList();
    final answerChars = answer.characters.toList();

    final result = List<TileStatus>.filled(guessChars.length, TileStatus.wrong);
    final used = List<bool>.filled(answerChars.length, false);

    // 正位置
    for (int i = 0; i < guessChars.length; i++) {
      if (i < answerChars.length && guessChars[i] == answerChars[i]) {
        result[i] = TileStatus.correct;
        used[i] = true;
      }
    }

    // 存在するが位置違い
    for (int i = 0; i < guessChars.length; i++) {
      if (result[i] == TileStatus.correct) continue;

      for (int j = 0; j < answerChars.length; j++) {
        if (!used[j] && guessChars[i] == answerChars[j]) {
          result[i] = TileStatus.present;
          used[j] = true;
          break;
        }
      }
    }

    return result;
  }

  String _normalizeKana(String input) {
    return String.fromCharCodes(
      input.runes.map((code) {
        // Katakana to Hiragana conversion
        if (code >= 0x30A1 && code <= 0x30F6) {
          return code - 0x60;
        }
        return code;
      }),
    );
  }

  String _toHiragana(String input) {
    final buffer = StringBuffer();
    for (final code in input.runes) {
      if (code >= 0x30A1 && code <= 0x30F6) {
        buffer.writeCharCode(code - 0x60);
      } else {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString();
  }
}
