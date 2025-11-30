import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../ads/interstitial_ad_service.dart';

final interstitialAdProvider = Provider((ref) {
  final service = InterstitialAdService();
  service.load(); // 初回ロード
  return service;
});
