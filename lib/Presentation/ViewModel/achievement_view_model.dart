import 'package:flutter/foundation.dart';

import '../../Domain/Model/achievement.dart';
import '../../Domain/Repository/achievement_repository.dart';

class AchievementViewModel extends ChangeNotifier {
  AchievementViewModel({required this._achievementRepository}) {
    _achievementRepository.addListener(_onRepositoryChanged);
  }

  final AchievementRepository _achievementRepository;
  bool _initialized = false;

  List<Achievement> get achievements => _achievementRepository.achievements;
  int get unlockedCount => _achievementRepository.unlockedCount;
  int get totalCount => _achievementRepository.totalCount;
  Achievement? get latestUnlockedBanner =>
      _achievementRepository.latestUnlockedBanner;
  bool get hasBanner => latestUnlockedBanner != null;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    await _achievementRepository.load();
  }

  void dismissBanner() {
    _achievementRepository.dismissBanner();
  }

  void _onRepositoryChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _achievementRepository.removeListener(_onRepositoryChanged);
    super.dispose();
  }
}
