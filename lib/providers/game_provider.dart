import 'dart:convert';
import 'package:apollo_v2/services/daily_limit_service.dart';
import 'package:characters/characters.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/game_state.dart';
import '../models/game_mode.dart';
import '../models/tile_status.dart';
import '../services/word_service.dart';

final gameProvider = StateNotifierProvider<GameNotifier, GameState?>((ref) {
  return GameNotifier();
});

class GameNotifier extends StateNotifier<GameState?> {
  GameNotifier() : super(null);

  final box = Hive.box('game');

  // Unique key per mode (4letter, 5letter...) + daily/infinite
  String _key(GameMode mode, bool isDaily) =>
      "game_${mode.index}_${isDaily ? 'daily' : 'inf'}";

  // ----------------------------
  // LOADING / SAVING
  // ----------------------------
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

      // If loaded game matches mode & daily type
      if (loaded.mode == mode && loaded.isDaily == isDaily) {
        state = loaded;
        return;
      }
    } catch (_) {}

    // Otherwise start new
    startNewGame(mode, isDaily: isDaily);
  }

  @override
  set state(GameState? newState) {
    super.state = newState;
    if (newState != null) _save();
  }

  // New game
  void startNewGame(GameMode mode, {required bool isDaily}) {
    final service = WordService();

    final answer = isDaily
        ? service.getDailyWord(mode, DateTime.now())
        : service.getRandomWord(mode);

    state = GameState.initial(mode, answer, isDaily: isDaily);
  }

  // ---------- input -----------
  void addChar(String char) {
    final s = state;
    if (s == null || s.isFinished) return;
    if (s.currentCol >= s.maxCols) return;

    final letters = _cloneLetters(s);
    letters[s.currentRow][s.currentCol] = char;

    state = s.copyWith(boardLetters: letters, currentCol: s.currentCol + 1);
  }

  // ---------- submit -----------
  void submitRow() {
    final s = state;
    if (s == null || s.isFinished) return;
    if (s.currentCol < s.maxCols) return;

    final guess = s.boardLetters[s.currentRow].join('');
    final answer = s.answer;

    final statuses = _checkGuess(guess, answer);
    final updatedStatuses = _cloneStatuses(s);
    updatedStatuses[s.currentRow] = statuses;

    final isWin = guess == answer;
    final isLast = (s.currentRow == s.maxRows - 1);

    // --- START FLIP ---
    state = s.copyWith(
      boardStatuses: updatedStatuses,
      flipRow: s.currentRow,
      bounceRow: null,
    );

    // --- CRITICAL FIX ----
    // force tiles to actually begin flipping
    state = state!.copyWith(flipRow: s.currentRow);

    // --- END FLIP after animation ---
    Future.delayed(Duration(milliseconds: (s.maxCols * 200) + 200), () {
      final now = state;
      if (now == null) return;

      if (isWin) {
        state = now.copyWith(
          isFinished: true,
          isWin: true,
          bounceRow: s.currentRow,
          flipRow: null,
        );

        // ★ デイリーカウント消費（最後までやった時だけ）
        final daily = DailyLimitService();
        daily.consumePlayIfAvailable(s.mode);

        return;
      }

      if (isLast) {
        state = now.copyWith(isFinished: true, isWin: false, flipRow: null);

        // ★ デイリーカウント消費（最後までやった時だけ）
        final daily = DailyLimitService();
        daily.consumePlayIfAvailable(s.mode);

        return;
      }

      state = now.copyWith(
        currentRow: s.currentRow + 1,
        currentCol: 0,
        flipRow: null, // <-- REQUIRED
      );
    });
  }

  // ---------- HELPERS ----------
  List<List<String>> _cloneLetters(GameState s) =>
      List.generate(s.maxRows, (r) => List<String>.from(s.boardLetters[r]));

  List<List<TileStatus>> _cloneStatuses(GameState s) => List.generate(
    s.maxRows,
    (r) => List<TileStatus>.from(s.boardStatuses[r]),
  );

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
}
