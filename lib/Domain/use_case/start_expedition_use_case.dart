import '../Model/destination.dart';
import '../Model/running_expedition.dart';
import '../Repository/expedition_repository.dart';
import '../Repository/game_clock_repository.dart';
import '../Repository/pet_repository.dart';
import '../action_result.dart';
import '../pet.dart';

class StartExpeditionUseCase {
  StartExpeditionUseCase({
    required this._expeditionRepository,
    required this._petRepository,
    required this._clockRepository,
  });

  static const String petNotFoundMessage = 'Peliharaan tidak ditemukan';
  static const String onExpeditionMessage = 'Sedang berekspedisi';
  static const String needTeenStageMessage = 'Butuh tahap Remaja';
  static const String needAdultStageMessage = 'Butuh tahap Dewasa';
  static const String mustBeHealthyMessage = 'Peliharaan harus sehat dulu';
  static const String lowEnergyMessage = 'Energi kurang';

  final ExpeditionRepository _expeditionRepository;
  final PetRepository _petRepository;
  final GameClockRepository _clockRepository;

  String? validate({
    required Pet pet,
    required Destination destination,
  }) {
    if (_expeditionRepository.isOnExpedition(pet.id)) {
      return onExpeditionMessage;
    }
    if (pet.stage.index < destination.minStage.index) {
      return switch (destination.minStage) {
        PetStage.remaja => needTeenStageMessage,
        PetStage.dewasa => needAdultStageMessage,
        PetStage.bayi => null,
      };
    }
    if (pet.status == PetStatus.sakit || pet.status == PetStatus.lapar) {
      return mustBeHealthyMessage;
    }
    if (pet.energy < destination.minEnergy) {
      return lowEnergyMessage;
    }
    return null;
  }

  Future<ActionResult> call({
    required String petId,
    required Destination destination,
  }) async {
    final pet = _petRepository.findById(petId);
    if (pet == null) {
      return ActionResult.rejected(petNotFoundMessage);
    }

    final error = validate(pet: pet, destination: destination);
    if (error != null) {
      return ActionResult.rejected(error);
    }

    final updatedPet = pet.copyWith(
      energy: pet.energy - destination.energyCost,
    );
    await _petRepository.updatePet(updatedPet);

    final startHour = _clockRepository.hour;
    final expedition = RunningExpedition(
      id: 'exp_${pet.id}_$startHour',
      petId: pet.id,
      destinationId: destination.id,
      destinationName: destination.name,
      startHour: startHour,
      endHour: startHour + destination.durationHours,
    );
    await _expeditionRepository.startExpedition(expedition);

    return ActionResult.success();
  }
}
