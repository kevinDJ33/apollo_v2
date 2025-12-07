import 'package:apollo_v2/widgets/animated_tiles.dart';
import 'package:flutter/material.dart';
import '../models/game_state.dart';

class GameBoard extends StatelessWidget {
  final GameState state;

  const GameBoard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: state.maxCols / state.maxRows.toDouble(),
      child: Column(
        children: List.generate(state.maxRows, (row) {
          return Expanded(
            child: Row(
              children: List.generate(state.maxCols, (col) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: AnimatedTile(
                      letter: state.boardLetters[row][col],
                      status: state.boardStatuses[row][col],
                      doFlip: state.flipRow == row, // trigger pop/sound per row
                      doBounce: state.bounceRow == row,
                      delay: Duration(milliseconds: col * 160),
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }
}
