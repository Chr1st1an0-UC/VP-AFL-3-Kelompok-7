import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../Domain/Model/achievement.dart';
import '../../Domain/Repository/achievement_repository.dart';
import '../Service/storage_service.dart';

class AchievementRepositoryImpl extends ChangeNotifier
    implements AchievementRepository {
  AchievementRepositoryImpl({required this._storageService});

  static const String _storageKey = 'piaraku_achievements_v1';

  static const String sahabatPertamaId = 'sahabat_pertama';
  static const String dokterHewanId = 'dokter_hewan';
  static const String penjelajahId = 'penjelajah';
  static const String keluargaBesarId = 'keluarga_besar';
  static const String tumbuhDewasaId = 'tumbuh_dewasa';
  static const String juraganId = 'juragan';

  static const List<Achievement> _catalog = [
    Achievement(
      id: sahabatPertamaId,
      title: 'Sahabat Pertama',
      description: 'Memberi makan peliharaan untuk pertama kali',
      rewardCoins: 10,
    ),
    Achievement(
      id: dokterHewanId,
      title: 'Dokter Hewan',
      description: 'Menyembuhkan peliharaan yang sakit dengan Obat',
      rewardCoins: 15,
    ),
    Achievement(
      id: penjelajahId,
      title: 'Penjelajah',
      description: 'Menyelesaikan 3 ekspedisi',
      rewardCoins: 30,
    ),
    Achievement(
      id: keluargaBesarId,
      title: 'Keluarga Besar',
      description: 'Memiliki 3 peliharaan sekaligus',
      rewardCoins: 50,
    ),
    Achievement(
      id: tumbuhDewasaId,
      title: 'Tumbuh Dewasa',
      description: 'Membesarkan peliharaan hingga tahap Dewasa',
      rewardCoins: 40,
    ),
    Achievement(
      id: juraganId,
      title: 'Juragan',
      description: 'Memiliki saldo minimal 300 koin',
      rewardCoins: 20,
    ),
  ];

  final StorageService _storageService;

  List<Achievement> _achievements = List<Achievement>.from(_catalog);
  Achievement? _latestUnlockedBanner;
  bool _loaded = false;

  @override
  List<Achievement> get achievements => List.unmodifiable(_achievements);

  @override
  List<Achievement> get unlockedAchievements => List.unmodifiable(
        _achievements.where((achievement) => achievement.isUnlocked),
      );

  @override
  int get unlockedCount =>
      _achievements.where((achievement) => achievement.isUnlocked).length;

  @override
  int get totalCount => _achievements.length;

  @override
  Achievement? get latestUnlockedBanner => _latestUnlockedBanner;

  @override
  Achievement? findById(String id) {
    for (final achievement in _achievements) {
      if (achievement.id == id) return achievement;
    }
    return null;
  }

  @override
  bool isUnlocked(String id) => findById(id)?.isUnlocked ?? false;

  @override
  Future<void> load() async {
    if (_loaded) return;
    final raw = await _storageService.read(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      final unlockedHours = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      _achievements = _catalog.map((template) {
        final rawHour = unlockedHours[template.id];
        if (rawHour is num) {
          return template.copyWith(
            isUnlocked: true,
            unlockedHour: rawHour.toInt(),
          );
        }
        return template;
      }).toList();
    } else {
      _achievements = List<Achievement>.from(_catalog);
    }
    _loaded = true;
    notifyListeners();
  }

  @override
  Future<Achievement?> unlock(String id, int hour) async {
    await load();
    final idx = _achievements.indexWhere((a) => a.id == id);
    if (idx < 0) return null;

    final current = _achievements[idx];
    if (current.isUnlocked) return null;

    final unlocked = current.copyWith(
      isUnlocked: true,
      unlockedHour: hour,
    );
    final updated = List<Achievement>.from(_achievements);
    updated[idx] = unlocked;
    _achievements = updated;
    _latestUnlockedBanner = unlocked;

    await _persist();
    notifyListeners();
    return unlocked;
  }

  @override
  void dismissBanner() {
    if (_latestUnlockedBanner == null) return;
    _latestUnlockedBanner = null;
    notifyListeners();
  }

  Future<void> _persist() async {
    final unlockedHours = <String, int>{};
    for (final achievement in _achievements) {
      if (achievement.isUnlocked && achievement.unlockedHour != null) {
        unlockedHours[achievement.id] = achievement.unlockedHour!;
      }
    }
    await _storageService.write(_storageKey, jsonEncode(unlockedHours));
  }
}
