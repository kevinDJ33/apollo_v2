import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/game_mode.dart';

typedef InfiniteCounterState = Map<GameMode, int>;

final infiniteGameCounterProvider =
    StateNotifierProvider<InfiniteGameCounterNotifier, InfiniteCounterState>(
      (ref) => InfiniteGameCounterNotifier(),
    );

class InfiniteGameCounterNotifier extends StateNotifier<InfiniteCounterState> {
  InfiniteGameCounterNotifier() : super({}) {
    final box = Hive.box('game');
    final saved = box.get('infinite_counts', defaultValue: <String, int>{});
    state = _decode(saved);
  }

  Map<GameMode, int> _decode(dynamic raw) {
    if (raw is Map) {
      return Map<GameMode, int>.fromEntries(
        raw.entries.map((entry) {
          final idx = int.tryParse(entry.key.toString());
          final mode = idx != null && idx >= 0 && idx < GameMode.values.length
              ? GameMode.values[idx]
              : null;

          final value = entry.value;
          final count = value is int ? value : int.tryParse(value.toString());

          if (mode != null && count != null) {
            return MapEntry(mode, count);
          }

          return null;
        }).whereType<MapEntry<GameMode, int>>(),
      );
    }

    return {};
  }

  Map<String, int> _encode(InfiniteCounterState data) {
    return data.map((mode, count) => MapEntry(mode.index.toString(), count));
  }

  void _persist() {
    final box = Hive.box('game');
    box.put('infinite_counts', _encode(state));
  }

  int countFor(GameMode mode) => state[mode] ?? 0;

  void increment(GameMode mode) {
    state = {...state, mode: countFor(mode) + 1};
    _persist();
  }

  void reset(GameMode mode) {
    state = {...state, mode: 0};
    _persist();
  }
}
