import 'package:flutter/foundation.dart';

import '../Model/achievement.dart';

abstract class AchievementRepository implements Listenable {
  Future<void> load();

  List<Achievement> get achievements;
  List<Achievement> get unlockedAchievements;
  int get unlockedCount;
  int get totalCount;
  Achievement? get latestUnlockedBanner;

  Achievement? findById(String id);
  bool isUnlocked(String id);

  /// Membuka achievement [id] pada [hour].
  /// Mengembalikan [Achievement] yang baru terbuka, atau `null` jika sudah unlocked / tidak ditemukan.
  Future<Achievement?> unlock(String id, int hour);

  void dismissBanner();
}
