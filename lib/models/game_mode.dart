enum GameMode { fiveLetters, fourLetters, yojijukugo }

extension GameModeExt on GameMode {
  String get label {
    switch (this) {
      case GameMode.fiveLetters:
        return '5文字';
      case GameMode.fourLetters:
        return '4文字';
      case GameMode.yojijukugo:
        return '四字熟語';
    }
  }

  String get key {
    switch (this) {
      case GameMode.fiveLetters:
        return 'five_letters';
      case GameMode.fourLetters:
        return 'four_letters';
      case GameMode.yojijukugo:
        return 'yojijukugo';
    }
  }

  /// ★ NEW — tells GameScreen whether to use system Japanese keyboard
  bool get isKanjiMode {
    return this == GameMode.yojijukugo;
  }

  /// ★ NEW — number of characters for the board
  int get wordLength {
    switch (this) {
      case GameMode.fiveLetters:
        return 5;
      case GameMode.fourLetters:
        return 4;
      case GameMode.yojijukugo:
        return 4; // 四字熟語 = always 4 characters
    }
  }
}
