import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';

final adCounterProvider = StateNotifierProvider<AdCounterNotifier, int>((ref) {
  return AdCounterNotifier();
});

class AdCounterNotifier extends StateNotifier<int> {
  AdCounterNotifier() : super(0) {
    final box = Hive.box('game');
    state = box.get('ad_count', defaultValue: 0);
  }

  void increment() {
    final box = Hive.box('game');
    state++;
    box.put('ad_count', state);
  }

  void reset() {
    final box = Hive.box('game');
    state = 0;
    box.put('ad_count', 0);
  }
}
