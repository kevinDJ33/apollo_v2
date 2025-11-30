import 'dart:convert';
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

  // ---------- animation replay ----------
  void forceFlipAll() {
    Future.delayed(Duration(milliseconds: state!.maxCols * 200 + 300), () {
      final s = state;
      if (s != null) {
        state = s.copyWith(flipRow: null);
      }
    });
  }

  void addKanji(String kanji) {
    final s = state;
    if (s == null || s.isFinished) return;
    if (kanji.length != 1) return; // only 1 char allowed
    if (s.currentCol >= s.maxCols) return;

    final board = _cloneLetters(s);
    board[s.currentRow][s.currentCol] = kanji;

    state = s.copyWith(boardLetters: board, currentCol: s.currentCol + 1);
  }

  // ---------- input -----------
  void addChar(String char) {
    final s = state;
    if (s == null || s.isFinished) return;
    if (s.currentCol >= s.maxCols) return;

    final letters = _cloneLetters(s);
    letters[s.currentRow][s.currentCol] = char;

    state = s.copyWith(boardLetters: letters, currentCol: s.currentCol + 1);

    autoFixInput();
  }

  void removeChar() {
    final s = state;
    if (s == null || s.isFinished) return;
    if (s.currentCol == 0) return;

    final letters = _cloneLetters(s);
    letters[s.currentRow][s.currentCol - 1] = '';

    state = s.copyWith(boardLetters: letters, currentCol: s.currentCol - 1);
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
          flipRow: null, // <-- REQUIRED
        );
        return;
      }

      if (isLast) {
        state = now.copyWith(
          isFinished: true,
          isWin: false,
          flipRow: null, // <-- REQUIRED
        );
        return;
      }

      state = now.copyWith(
        currentRow: s.currentRow + 1,
        currentCol: 0,
        flipRow: null, // <-- REQUIRED
      );
    });
  }

  // ---------- MODIFIERS ----------
  void applyDakuten() {
    final s = state;
    if (s == null || s.isFinished) return;
    if (s.currentCol == 0) return;

    final c = s.boardLetters[s.currentRow][s.currentCol - 1];

    const dakutenMap = {
      'か': 'が',
      'き': 'ぎ',
      'く': 'ぐ',
      'け': 'げ',
      'こ': 'ご',
      'さ': 'ざ',
      'し': 'じ',
      'す': 'ず',
      'せ': 'ぜ',
      'そ': 'ぞ',
      'た': 'だ',
      'ち': 'ぢ',
      'つ': 'づ',
      'て': 'で',
      'と': 'ど',
      'は': 'ば',
      'ひ': 'び',
      'ふ': 'ぶ',
      'へ': 'べ',
      'ほ': 'ぼ',
    };

    if (!dakutenMap.containsKey(c)) return;

    final board = _cloneLetters(s);
    board[s.currentRow][s.currentCol - 1] = dakutenMap[c]!;

    state = s.copyWith(boardLetters: board);
  }

  void applyHandakuten() {
    final s = state;
    if (s == null || s.isFinished) return;
    if (s.currentCol == 0) return;

    final c = s.boardLetters[s.currentRow][s.currentCol - 1];

    const handakutenMap = {'は': 'ぱ', 'ひ': 'ぴ', 'ふ': 'ぷ', 'へ': 'ぺ', 'ほ': 'ぽ'};

    if (!handakutenMap.containsKey(c)) return;

    final board = _cloneLetters(s);
    board[s.currentRow][s.currentCol - 1] = handakutenMap[c]!;

    state = s.copyWith(boardLetters: board);
  }

  void applySmall() {
    final s = state;
    if (s == null || s.isFinished) return;
    if (s.currentCol == 0) return;

    final c = s.boardLetters[s.currentRow][s.currentCol - 1];

    const smallMap = {
      'あ': 'ぁ',
      'い': 'ぃ',
      'う': 'ぅ',
      'え': 'ぇ',
      'お': 'ぉ',
      'や': 'ゃ',
      'ゆ': 'ゅ',
      'よ': 'ょ',
      'つ': 'っ',
      'わ': 'ゎ',
    };

    if (!smallMap.containsKey(c)) return;

    final board = _cloneLetters(s);
    board[s.currentRow][s.currentCol - 1] = smallMap[c]!;

    state = s.copyWith(boardLetters: board);
  }

  void autoFixInput() {
    final s = state;
    if (s == null || s.currentCol == 0) return;

    final row = s.currentRow;
    final col = s.currentCol - 1;

    final board = _cloneLetters(s);
    final current = board[row][col];

    const smallVowels = {'ぁ': 'あ', 'ぃ': 'い', 'ぅ': 'う', 'ぇ': 'え', 'ぉ': 'お'};
    const smallY = {'ゃ': 'や', 'ゅ': 'ゆ', 'ょ': 'よ'};
    const allowedSmall = {'ぁ', 'ぃ', 'ぅ', 'ぇ', 'ぉ', 'ゃ', 'ゅ', 'ょ', 'っ'};

    // RULE 1: Prevent double "っっ"
    if (current == 'っ' && col > 0 && board[row][col - 1] == 'っ') {
      board[row][col] = '';
      state = s.copyWith(boardLetters: board, currentCol: col);
      return;
    }

    // RULE 2: Disallow starting words with small chars
    if (col == 0 && allowedSmall.contains(current)) {
      if (smallVowels.containsKey(current)) {
        board[row][col] = smallVowels[current]!;
      }
      if (smallY.containsKey(current)) {
        board[row][col] = smallY[current]!;
      }
      if (current == 'っ') {
        board[row][col] = 'つ';
      }
      state = s.copyWith(boardLetters: board);
      return;
    }

    // RULE 3: "っ" before vowels → convert to small vowel
    const vowels = {'あ': 'ぁ', 'い': 'ぃ', 'う': 'ぅ', 'え': 'ぇ', 'お': 'ぉ'};

    if (col > 0 && board[row][col - 1] == 'っ' && vowels.containsKey(current)) {
      board[row][col - 1] = vowels[current]!;
      board[row][col] = '';
      state = s.copyWith(boardLetters: board, currentCol: col);
      return;
    }

    // RULE 4: "っ" + やゆよ → small form
    const yToSmall = {'や': 'ゃ', 'ゆ': 'ゅ', 'よ': 'ょ'};

    if (col > 0 &&
        board[row][col - 1] == 'っ' &&
        yToSmall.containsKey(current)) {
      board[row][col - 1] = yToSmall[current]!;
      board[row][col] = '';
      state = s.copyWith(boardLetters: board, currentCol: col);
      return;
    }

    // RULE 5: small vowels in the middle → expand to big
    if (col > 0 && smallVowels.containsKey(current)) {
      board[row][col] = smallVowels[current]!;
      state = s.copyWith(boardLetters: board);
      return;
    }

    // RULE 6: small ゃゅょ after invalid chars → expand
    if (col > 0 && smallY.containsKey(current)) {
      final before = board[row][col - 1];

      const validBefore = {
        'き',
        'し',
        'ち',
        'に',
        'ひ',
        'み',
        'り',
        'ぎ',
        'じ',
        'ぢ',
        'び',
        'ぴ',
      };

      if (!validBefore.contains(before)) {
        board[row][col] = smallY[current]!;
        state = s.copyWith(boardLetters: board);
        return;
      }
    }

    // FINAL RULE: Block impossible combinations
    if (col > 0) {
      final before = board[row][col - 1];
      final now = board[row][col];

      if (!_isValidCombination(before, now)) {
        board[row][col] = '';
        state = s.copyWith(boardLetters: board, currentCol: col);
        return;
      }
    }
  }

  // ---------- HELPERS ----------
  List<List<String>> _cloneLetters(GameState s) =>
      List.generate(s.maxRows, (r) => List<String>.from(s.boardLetters[r]));

  List<List<TileStatus>> _cloneStatuses(GameState s) => List.generate(
    s.maxRows,
    (r) => List<TileStatus>.from(s.boardStatuses[r]),
  );

  bool _isValidCombination(String a, String b) {
    const allowedYoon = {
      'きゅ',
      'きゃ',
      'きょ',
      'ぎゅ',
      'ぎゃ',
      'ぎょ',
      'しゅ',
      'しゃ',
      'しょ',
      'じゅ',
      'じゃ',
      'じょ',
      'ちゅ',
      'ちゃ',
      'ちょ',
      'にゅ',
      'にゃ',
      'にょ',
      'ひゅ',
      'ひゃ',
      'ひょ',
      'びゅ',
      'びゃ',
      'びょ',
      'ぴゅ',
      'ぴゃ',
      'ぴょ',
      'みゅ',
      'みゃ',
      'みょ',
      'りゅ',
      'りゃ',
      'りょ',
    };

    const allowedSmallVowels = {'ふぁ', 'ふぃ', 'ふぇ', 'ふぉ'};

    const allowedSmallTsu = {
      'っか',
      'っき',
      'っく',
      'っけ',
      'っこ',
      'っさ',
      'っし',
      'っす',
      'っせ',
      'っそ',
      'った',
      'っち',
      'っつ',
      'って',
      'っと',
      'っは',
      'っひ',
      'っふ',
      'っへ',
      'っほ',
      'っぱ',
      'っぴ',
      'っぷ',
      'っぺ',
      'っぽ',
      'っま',
      'っみ',
      'っむ',
      'っめ',
      'っも',
      'っや',
      'っゆ',
      'っよ',
      'っら',
      'っり',
      'っる',
      'っれ',
      'っろ',
      'っわ',
    };

    if (allowedYoon.contains(a + b)) return true;
    if (allowedSmallVowels.contains(a + b)) return true;
    if (allowedSmallTsu.contains(a + b)) return true;

    const smallKana = {'ぁ', 'ぃ', 'ぅ', 'ぇ', 'ぉ', 'ゃ', 'ゅ', 'ょ', 'ゎ', 'っ'};
    if (smallKana.contains(b)) return false;

    return true;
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
}
