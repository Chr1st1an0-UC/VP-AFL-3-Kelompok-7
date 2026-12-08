import '../Repository/assumed_contracts.dart';
import '../Repository/game_clock_repository.dart';
import '../Repository/pet_repository.dart';
import '../action_result.dart';
import '../game_rules.dart';
import '../pet.dart';
import '../pet_massage.dart';

class AdvanceTimeUseCase {
  AdvanceTimeUseCase({
    required PetRepository petRepository,
    required GameClockRepository clockRepository,
    required WalletRepository walletRepository,
    required ExpeditionRepository expeditionRepository,
    required AchievementTracker achievementTracker,
  })  : _petRepository = petRepository,
        _clockRepository = clockRepository,
        _walletRepository = walletRepository,
        _expeditionRepository = expeditionRepository,
        _achievementTracker = achievementTracker;

  final PetRepository _petRepository;
  final GameClockRepository _clockRepository;
  final WalletRepository _walletRepository;
  final ExpeditionRepository _expeditionRepository;
  final AchievementTracker _achievementTracker;

  Future<ActionResult> skipOneHour() async {
    final notices = await _advance(hours: GameRules.skipHours);
    return ActionResult.success(notices: notices);
  }
  Future<ActionResult> sleep(String petId) async {
    final pet = _petRepository.findById(petId);
    if (pet == null) return ActionResult.rejected(PetMessages.petNotFound);
    if (_expeditionRepository.isOnExpedition(pet.id)) {
      return ActionResult.rejected(PetMessages.onExpedition);
    }
    if (pet.energy >= GameRules.sleepRejectEnergy) {
      return ActionResult.rejected(PetMessages.notSleepy);
    }
    final notices = await _advance(
      hours: GameRules.sleepHours,
      sleepingPetId: pet.id,
    );
    return ActionResult.success(notices: notices);
  }
  Future<List<String>> _advance({
    required int hours,
    String? sleepingPetId,
  }) async {
    final notices = <String>[];

    for (var i = 0; i < hours; i++) {
      final hour = await _clockRepository.advanceOneHour();

      final updated = <Pet>[];
      for (final pet in _petRepository.pets) {
        final onExpedition = _expeditionRepository.isOnExpedition(pet.id);
        final sleeping = pet.id == sleepingPetId && !onExpedition;
        var next = _applyHourlyStats(
          pet,
          onExpedition: onExpedition,
          sleeping: sleeping,
        );
        next = _updateSickHours(next, onExpedition: onExpedition);
        updated.add(next);
      }
      await _petRepository.updatePets(updated);
      for (final pet in updated) {
        if (pet.sickHours >= GameRules.runAwaySickHours) {
          await _petRepository.removePet(pet.id);
          notices.add(PetMessages.ranAway(pet.name));
        }
      }
      if (hour % GameRules.hoursPerDay == 0) {
        await _walletRepository.recordTransaction(
          hour: hour,
          amount: GameRules.allowanceAmount,
          description: GameRules.allowanceDescription,
        );
      }
      await _expeditionRepository.markFinished(hour);
      await _achievementTracker.evaluate();
    }
    return notices;
  }

  Pet _applyHourlyStats(
    Pet pet, {
    required bool onExpedition,
    required bool sleeping,
  }) {
    if (onExpedition) {
      return pet.copyWith(
        hunger: pet.hunger + GameRules.expeditionHungerPerHour,
        age: pet.age + 1,
      );
    }
    if (sleeping) {
      return pet.copyWith(
        energy: pet.energy + GameRules.sleepEnergyGainPerHour,
        hunger: pet.hunger + GameRules.sleepHungerPerHour,
        age: pet.age + 1,
      );
    }
    return pet.copyWith(
      hunger: pet.hunger + GameRules.homeHungerPerHour,
      happiness: pet.happiness - GameRules.homeHappinessLossPerHour,
      energy: pet.energy - GameRules.homeEnergyLossPerHour,
      age: pet.age + 1,
    );
  }

  Pet _updateSickHours(Pet pet, {required bool onExpedition}) {
    if (onExpedition) return pet;
    return pet.copyWith(
      sickHours: pet.status == PetStatus.sakit ? pet.sickHours + 1 : 0,
    );
  }
}