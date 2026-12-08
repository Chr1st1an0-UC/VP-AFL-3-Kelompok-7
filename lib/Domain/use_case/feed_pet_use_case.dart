import '../Repository/assumed_contracts.dart';
import '../Repository/game_clock_repository.dart';
import '../Repository/pet_repository.dart';
import '../action_result.dart';
import '../game_rules.dart';
import '../pet.dart';
import '../pet_massage.dart';


class FeedPetUseCase {
  FeedPetUseCase({
    required PetRepository petRepository,
    required InventoryRepository inventoryRepository,
    required GameClockRepository clockRepository,
    required ExpeditionRepository expeditionRepository,
    required AchievementTracker achievementTracker,
  })  : _petRepository = petRepository,
        _inventoryRepository = inventoryRepository,
        _clockRepository = clockRepository,
        _expeditionRepository = expeditionRepository,
        _achievementTracker = achievementTracker;

  final PetRepository _petRepository;
  final InventoryRepository _inventoryRepository;
  final GameClockRepository _clockRepository;
  final ExpeditionRepository _expeditionRepository;
  final AchievementTracker _achievementTracker;

  Future<ActionResult> call({
    required String petId,
    required String itemId,
  }) async {
    final pet = _petRepository.findById(petId);
    if (pet == null) return ActionResult.rejected(PetMessages.petNotFound);

    if (_expeditionRepository.isOnExpedition(pet.id)) {
      return ActionResult.rejected(PetMessages.onExpedition);
    }

    final effect = GameRules.itemEffects[itemId];
    if (effect == null || effect.type == ItemType.toy) {
      return ActionResult.rejected(PetMessages.invalidItem);
    }

    if (_inventoryRepository.countOf(itemId) <= 0) {
      return ActionResult.rejected(PetMessages.outOfStock);
    }

    final isSick = pet.status == PetStatus.sakit;
    final isMedicine = effect.type == ItemType.medicine;

    if (isSick && !isMedicine) {
      return ActionResult.rejected(PetMessages.sickNeedMedicine);
    }
    if (!isSick && isMedicine) {
      return ActionResult.rejected(PetMessages.notSick);
    }
    if (effect.type == ItemType.food &&
        pet.hunger < GameRules.fullHungerThreshold) {
      return ActionResult.rejected(PetMessages.stillFull);
    }
    final today = _clockRepository.day;
    if (effect.type == ItemType.supplement && pet.lastVitaminDay == today) {
      return ActionResult.rejected(PetMessages.vitaminDone);
    }
    final consumed = await _inventoryRepository.removeItem(itemId);
    if (!consumed) return ActionResult.rejected(PetMessages.outOfStock);

    final fed = pet.copyWith(
      hunger: pet.hunger + effect.hunger,
      happiness: pet.happiness + effect.happiness,
      energy: pet.energy + effect.energy,
      carePoints: pet.carePoints + 1,
      lastVitaminDay: effect.type == ItemType.supplement ? today : null,
    );
    await _petRepository.updatePet(fed);

    await _achievementTracker.onPetFed(
      before: pet,
      after: fed,
      itemId: itemId,
    );
    await _achievementTracker.evaluate();
    return ActionResult.success();
  }
}
