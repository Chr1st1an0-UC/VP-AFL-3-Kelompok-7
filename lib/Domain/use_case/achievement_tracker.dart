import '../Repository/achievement_repository.dart';
import '../Repository/assumed_contracts.dart' as contracts
    show AchievementTracker;
import '../Repository/expedition_repository.dart';
import '../Repository/game_clock_repository.dart';
import '../Repository/pet_repository.dart';
import '../Repository/wallet_repository.dart';
import '../pet.dart';

class AchievementTracker implements contracts.AchievementTracker {
  AchievementTracker({
    required this._achievementRepository,
    required this._walletRepository,
    required this._petRepository,
    required this._expeditionRepository,
    required this._clockRepository,
  });

  static const String sahabatPertamaId = 'sahabat_pertama';
  static const String dokterHewanId = 'dokter_hewan';
  static const String penjelajahId = 'penjelajah';
  static const String keluargaBesarId = 'keluarga_besar';
  static const String tumbuhDewasaId = 'tumbuh_dewasa';
  static const String juraganId = 'juragan';

  static const int penjelajahTarget = 3;
  static const int keluargaBesarTarget = 3;
  static const int juraganMinBalance = 300;

  final AchievementRepository _achievementRepository;
  final WalletRepository _walletRepository;
  final PetRepository _petRepository;
  final ExpeditionRepository _expeditionRepository;
  final GameClockRepository _clockRepository;

  @override
  Future<void> evaluate() async {
    if (_expeditionRepository.totalClaimedCount >= penjelajahTarget) {
      await _tryUnlock(penjelajahId);
    }
    if (_petRepository.pets.length >= keluargaBesarTarget) {
      await _tryUnlock(keluargaBesarId);
    }
    if (_petRepository.pets.any((pet) => pet.stage == PetStage.dewasa)) {
      await _tryUnlock(tumbuhDewasaId);
    }
    if (_walletRepository.balance >= juraganMinBalance) {
      await _tryUnlock(juraganId);
    }
  }

  @override
  Future<void> onPetFed({
    required Pet before,
    required Pet after,
    required String itemId,
  }) async {
    await _tryUnlock(sahabatPertamaId);

    if (itemId == 'obat' &&
        before.status == PetStatus.sakit &&
        after.status != PetStatus.sakit) {
      await _tryUnlock(dokterHewanId);
    }
  }

  Future<bool> _tryUnlock(String achievementId) async {
    final hour = _clockRepository.hour;
    final unlocked = await _achievementRepository.unlock(achievementId, hour);
    if (unlocked == null) return false;

    if (unlocked.rewardCoins > 0) {
      await _walletRepository.recordTransaction(
        hour: hour,
        amount: unlocked.rewardCoins,
        description: 'Pencapaian: ${unlocked.title}',
      );
    }

    if (achievementId != juraganId &&
        _walletRepository.balance >= juraganMinBalance) {
      await _tryUnlock(juraganId);
    }

    return true;
  }
}
