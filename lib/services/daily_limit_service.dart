import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_mode.dart';

class DailyLimitService {
  static const int maxPlaysPerDay = 2000;
  static const String lastResetKey = 'last_reset_date';

  DailyLimitService._internal();
  static final DailyLimitService _instance = DailyLimitService._internal();
  factory DailyLimitService() => _instance;

  Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  String _playsKey(GameMode mode) => 'plays_${mode.key}';

  Future<void> _maybeReset() async {
    final prefs = await _prefs;
    final todayStr =
        DateTime.now().toIso8601String().substring(0, 10); // yyyy-MM-dd
    final lastReset = prefs.getString(lastResetKey);
    if (lastReset != todayStr) {
      // reset counts
      for (final mode in GameMode.values) {
        await prefs.setInt(_playsKey(mode), 0);
      }
      await prefs.setString(lastResetKey, todayStr);
    }
  }

  Future<int> getPlaysToday(GameMode mode) async {
    await _maybeReset();
    final prefs = await _prefs;
    return prefs.getInt(_playsKey(mode)) ?? 0;
  }

  Future<int> getRemainingPlays(GameMode mode, {bool unlimited = false}) async {
    if (unlimited) return 9999;
    final plays = await getPlaysToday(mode);
    return maxPlaysPerDay - plays;
  }

  Future<bool> consumePlayIfAvailable(GameMode mode,
      {bool unlimited = false}) async {
    if (unlimited) return true;
    final prefs = await _prefs;
    await _maybeReset();
    final key = _playsKey(mode);
    final current = prefs.getInt(key) ?? 0;
    if (current >= maxPlaysPerDay) return false;
    await prefs.setInt(key, current + 1);
    return true;
  }
}
