import '../Repository/assumed_contracts.dart';
import '../Repository/game_clock_repository.dart';
import '../Repository/pet_repository.dart';
import '../action_result.dart';
import '../game_rules.dart';
import '../pet.dart';
import '../pet_massage.dart';

class AdoptPetUseCase {
  AdoptPetUseCase({
    required PetRepository petRepository,
    required WalletRepository walletRepository,
    required GameClockRepository clockRepository,
    required AchievementTracker achievementTracker,
  })  : _petRepository = petRepository,
        _walletRepository = walletRepository,
        _clockRepository = clockRepository,
        _achievementTracker = achievementTracker;

  final PetRepository _petRepository;
  final WalletRepository _walletRepository;
  final GameClockRepository _clockRepository;
  final AchievementTracker _achievementTracker;

  int _idCounter = 0;

  ActionResult? checkEligibility() {
    final pets = _petRepository.pets;
    if (pets.isEmpty) return null;

    if (pets.length >= GameRules.maxPets) {
      return ActionResult.rejected(PetMessages.maxPets);
    }

    final hasTeenOrAdult = pets.any(
      (p) => p.stage == PetStage.remaja || p.stage == PetStage.dewasa,
    );
    if (!hasTeenOrAdult) {
      return ActionResult.rejected(PetMessages.needTeen);
    }

    if (_walletRepository.balance < GameRules.adoptCost) {
      return ActionResult.rejected(PetMessages.notEnoughCoins);
    }

    return null;
  }

  Future<ActionResult> call(String rawName) async {
    final blocked = checkEligibility();
    if (blocked != null) return blocked;

    final name = rawName.trim();
    if (name.length < GameRules.minNameLength ||
        name.length > GameRules.maxNameLength) {
      return ActionResult.rejected(PetMessages.invalidName);
    }
    if (_petRepository.isNameTaken(name)) {
      return ActionResult.rejected(PetMessages.nameTaken);
    }

    final isFreeAdoption = _petRepository.pets.isEmpty;
    if (!isFreeAdoption) {
      final paid = await _walletRepository.recordTransaction(
        hour: _clockRepository.hour,
        amount: -GameRules.adoptCost,
        description: '${GameRules.adoptDescriptionPrefix} $name',
      );
      if (!paid) {
        return ActionResult.rejected(PetMessages.notEnoughCoins);
      }
    }

    final newPet = Pet.newPet(id: _nextUniqueId(), name: name);
    await _petRepository.addPet(newPet);
    await _petRepository.selectPet(newPet.id);
    await _achievementTracker.evaluate();

    return ActionResult.success();
  }

  String _nextUniqueId() {
    String candidate;
    do {
      _idCounter += 1;
      candidate = 'pet_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
    } while (_petRepository.findById(candidate) != null);
    return candidate;
  }
}
