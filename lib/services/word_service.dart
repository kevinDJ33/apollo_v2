import 'dart:math';
import '../models/game_mode.dart';

class WordService {
  WordService._internal();
  static final WordService _instance = WordService._internal();
  factory WordService() => _instance;

  final _rng = Random();

  // TODO: Replace with real Japanese/Kana lists
  final List<String> _fiveLetterWords = [
    'たからばこ', // 4? adjust to correct length later
    //  うつくしい、おかねもち、あからさま、たんすいれ、　たからもの
    'ぼーるぺん',
    'たからもの',
  ];

  final List<String> _fourLetterWords = [
    'かまきり',
    'しおみず',
    'くちこみ',
  ];

  final List<String> _yojijukugo = [
    '一期一会',
    '起死回生',
    '臥薪嘗胆',
  ];

  List<String> _listForMode(GameMode mode) {
    switch (mode) {
      case GameMode.fiveLetters:
        return _fiveLetterWords;
      case GameMode.fourLetters:
        return _fourLetterWords;
      case GameMode.yojijukugo:
        return _yojijukugo;
    }
  }

  String getDailyWord(GameMode mode, DateTime date) {
    final list = _listForMode(mode);
    final base = DateTime(2020, 1, 1);
    final diff = date.difference(base).inDays;
    final index = diff % list.length;
    return list[index];
  }

  String getRandomWord(GameMode mode) {
    final list = _listForMode(mode);
    return list[_rng.nextInt(list.length)];
  }
}
