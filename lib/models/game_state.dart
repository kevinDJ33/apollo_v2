import 'package:characters/characters.dart';
import 'tile_status.dart';
import 'game_mode.dart';

class GameState {
  final GameMode mode;
  final bool isDaily;
  final String answer;
  final int maxRows;
  final int maxCols;
  final List<List<String>> boardLetters;
  final List<List<TileStatus>> boardStatuses;
  final int currentRow;
  final int currentCol;
  final bool isFinished;
  final bool isWin;

  // flipRow = -1 : flip all rows
  // flipRow = null : no flip
  // flipRow = specific row
  final int? flipRow;
  final int? bounceRow;

  GameState({
    required this.mode,
    required this.isDaily,
    required this.answer,
    required this.maxRows,
    required this.maxCols,
    required this.boardLetters,
    required this.boardStatuses,
    required this.currentRow,
    required this.currentCol,
    required this.isFinished,
    required this.isWin,
    required this.flipRow,
    required this.bounceRow,
  });

  factory GameState.initial(
    GameMode mode,
    String answer, {
    required bool isDaily,
    int maxRows = 6,
  }) {
    final length = answer.characters.length;

    return GameState(
      mode: mode,
      isDaily: isDaily,
      answer: answer,
      maxRows: maxRows,
      maxCols: length,
      boardLetters: List.generate(
        maxRows,
        (_) => List.generate(length, (_) => ''),
      ),
      boardStatuses: List.generate(
        maxRows,
        (_) => List.generate(length, (_) => TileStatus.empty),
      ),
      currentRow: 0,
      currentCol: 0,
      isFinished: false,
      isWin: false,
      flipRow: null,
      bounceRow: null,
    );
  }

  GameState copyWith({
    List<List<String>>? boardLetters,
    List<List<TileStatus>>? boardStatuses,
    int? currentRow,
    int? currentCol,
    bool? isFinished,
    bool? isWin,
    int? flipRow,
    int? bounceRow,
    bool? isDaily,
  }) {
    return GameState(
      mode: mode,
      isDaily: isDaily ?? this.isDaily,
      answer: answer,
      maxRows: maxRows,
      maxCols: maxCols,
      boardLetters: boardLetters ?? this.boardLetters,
      boardStatuses: boardStatuses ?? this.boardStatuses,
      currentRow: currentRow ?? this.currentRow,
      currentCol: currentCol ?? this.currentCol,
      isFinished: isFinished ?? this.isFinished,
      isWin: isWin ?? this.isWin,
      flipRow: flipRow,
      bounceRow: bounceRow,
    );
  }

  // JSON
  Map<String, dynamic> toJson() {
    return {
      'mode': mode.toString(),
      'isDaily': isDaily,
      'answer': answer,
      'maxRows': maxRows,
      'maxCols': maxCols,
      'boardLetters': boardLetters,
      'boardStatuses':
          boardStatuses.map((row) => row.map((t) => t.index).toList()).toList(),
      'currentRow': currentRow,
      'currentCol': currentCol,
      'isFinished': isFinished,
      'isWin': isWin,
      'flipRow': flipRow,
      'bounceRow': bounceRow,
    };
  }

  factory GameState.fromJson(Map<String, dynamic> json) {
    return GameState(
      mode: GameMode.values.firstWhere((m) => m.toString() == json['mode']),
      isDaily: json['isDaily'],
      answer: json['answer'],
      maxRows: json['maxRows'],
      maxCols: json['maxCols'],
      boardLetters: (json['boardLetters'] as List)
          .map((e) => List<String>.from(e))
          .toList(),
      boardStatuses: (json['boardStatuses'] as List)
          .map((e) => (e as List).map((i) => TileStatus.values[i]).toList())
          .toList(),
      currentRow: json['currentRow'],
      currentCol: json['currentCol'],
      isFinished: json['isFinished'],
      isWin: json['isWin'],
      flipRow: json['flipRow'],
      bounceRow: json['bounceRow'],
    );
  }
}
