enum GameMode {
  fiveLetters,
  fourLetters,
  yojijukugo,
}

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
}
