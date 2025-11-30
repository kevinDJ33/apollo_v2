import '../models/game_state.dart';
import '../models/tile_status.dart';

int getDailyNumber(DateTime date) {
  // CHANGE THIS if you want Day 1 to start on a different date
  final start = DateTime(2025, 1, 1);
  return date.difference(start).inDays + 1;
}

String generateShareText(GameState state) {
  final buffer = StringBuffer();

  // Daily or Infinite
  if (state.isDaily) {
    final dailyNum = getDailyNumber(DateTime.now());
    buffer.write("Kotoba Daily #$dailyNum ");
  } else {
    buffer.write("Kotoba ${state.maxCols}文字 ");
  }

  // Attempts
  if (state.isWin) {
    buffer.write("${state.currentRow + 1}/${state.maxRows}");
  } else {
    buffer.write("X/${state.maxRows}");
  }

  buffer.writeln("\n");

  // Emoji grid
  for (int r = 0; r < state.maxRows; r++) {
    final row = state.boardStatuses[r];
    bool rowUsed = row.any((x) => x != TileStatus.empty);

    if (!rowUsed) continue;

    for (final status in row) {
      switch (status) {
        case TileStatus.correct:
          buffer.write("🟩");
          break;
        case TileStatus.present:
          buffer.write("🟨");
          break;
        case TileStatus.wrong:
          buffer.write("⬛");
          break;
        default:
          buffer.write("⬜");
      }
    }
    buffer.writeln();
  }

  return buffer.toString();
}
