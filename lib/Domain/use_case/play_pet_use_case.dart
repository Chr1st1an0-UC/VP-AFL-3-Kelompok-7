import '../Repository/assumed_contracts.dart';
import '../Repository/game_clock_repository.dart';
import '../Repository/pet_repository.dart';
import '../action_result.dart';
import '../game_rules.dart';
import '../pet.dart';
import '../pet_massage.dart';


class PlayPetUseCase {
  PlayPetUseCase({
    required PetRepository petRepository,
    required InventoryRepository inventoryRepository,
    required WalletRepository walletRepository,
    required GameClockRepository clockRepository,
    required ExpeditionRepository expeditionRepository,
    required AchievementTracker achievementTracker,
  })  : _petRepository = petRepository,
        _inventoryRepository = inventoryRepository,
        _walletRepository = walletRepository,
        _clockRepository = clockRepository,
        _expeditionRepository = expeditionRepository,
        _achievementTracker = achievementTracker;

  final PetRepository _petRepository;
  final InventoryRepository _inventoryRepository;
  final WalletRepository _walletRepository;
  final GameClockRepository _clockRepository;
  final ExpeditionRepository _expeditionRepository;
  final AchievementTracker _achievementTracker;

  Future<ActionResult> call(String petId) async {
    final pet = _petRepository.findById(petId);
    if (pet == null) return ActionResult.rejected(PetMessages.petNotFound);

    if (_expeditionRepository.isOnExpedition(pet.id)) {
      return ActionResult.rejected(PetMessages.onExpedition);
    }
    if (pet.status == PetStatus.sakit) {
      return ActionResult.rejected(PetMessages.sick);
    }
    if (pet.energy < GameRules.playMinEnergy) {
      return ActionResult.rejected(PetMessages.tooTired);
    }

    // Bola berlaku untuk semua pet selama dimiliki.
    final hasBall = _inventoryRepository.countOf(GameRules.ballId) > 0;
    final coins = _coinsFor(pet.stage); // stage SEBELUM CP bertambah

    final played = pet.copyWith(
      happiness: pet.happiness +
          (hasBall
              ? GameRules.playHappinessGainWithBall
              : GameRules.playHappinessGain),
      energy: pet.energy - GameRules.playEnergyCost,
      hunger: pet.hunger + GameRules.playHungerGain,
      carePoints: pet.carePoints + 1,
    );
    await _petRepository.updatePet(played);

    await _walletRepository.recordTransaction(
      hour: _clockRepository.hour,
      amount: coins,
      description: GameRules.playDescription,
    );

    // CP bertambah, jadi Tumbuh Dewasa perlu dievaluasi (FR-PCP-02).
    await _achievementTracker.evaluate();
    return ActionResult.success();
  }

  int _coinsFor(PetStage stage) => switch (stage) {
        PetStage.bayi => GameRules.playCoinsBaby,
        PetStage.remaja => GameRules.playCoinsTeen,
        PetStage.dewasa => GameRules.playCoinsAdult,
      };
}