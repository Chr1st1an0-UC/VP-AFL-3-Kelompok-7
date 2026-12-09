import 'package:flutter/foundation.dart';

import '../../Domain/Model/destination.dart';
import '../../Domain/Model/pending_reward.dart';
import '../../Domain/Model/running_expedition.dart';
import '../../Domain/Repository/expedition_repository.dart';
import '../../Domain/Repository/game_clock_repository.dart';
import '../../Domain/Repository/pet_repository.dart';
import '../../Domain/pet.dart';
import '../../Domain/use_case/claim_reward_use_case.dart';
import '../../Domain/use_case/start_expedition_use_case.dart';

class ExpeditionViewModel extends ChangeNotifier {
  ExpeditionViewModel({
    required this._expeditionRepository,
    required this._petRepository,
    required this._clockRepository,
    required this._startExpeditionUseCase,
    required this._claimRewardUseCase,
  }) {
    _expeditionRepository.addListener(_onDependencyChanged);
    _petRepository.addListener(_onDependencyChanged);
    _clockRepository.addListener(_onDependencyChanged);
  }

  static const String destinationsUnavailableMessage =
      'Gagal memuat destinasi ekspedisi, coba lagi';
  static const String noPetSelectedMessage = 'Pilih peliharaan terlebih dahulu';

  final ExpeditionRepository _expeditionRepository;
  final PetRepository _petRepository;
  final GameClockRepository _clockRepository;
  final StartExpeditionUseCase _startExpeditionUseCase;
  final ClaimRewardUseCase _claimRewardUseCase;

  bool _isLoadingDestinations = false;
  String? _destinationsError;
  String? _selectedPetId;
  final Set<String> _claimingRewardIds = <String>{};
  String? _message;
  bool _isMessageError = false;
  bool _initialized = false;

  bool get isLoadingDestinations => _isLoadingDestinations;
  String? get destinationsError => _destinationsError;
  List<Destination> get destinations => _expeditionRepository.destinations;
  List<RunningExpedition> get runningExpeditions =>
      _expeditionRepository.runningExpeditions;
  List<PendingReward> get pendingRewards => _expeditionRepository.pendingRewards;
  List<Pet> get pets => _petRepository.pets;
  int get currentHour => _clockRepository.hour;

  String? get selectedPetId {
    final allPets = _petRepository.pets;
    if (allPets.isEmpty) return null;
    if (_selectedPetId != null &&
        allPets.any((pet) => pet.id == _selectedPetId)) {
      return _selectedPetId;
    }
    final repoSelected = _petRepository.selectedPetId;
    if (repoSelected != null && allPets.any((pet) => pet.id == repoSelected)) {
      return repoSelected;
    }
    return allPets.first.id;
  }

  Pet? get selectedPet {
    final id = selectedPetId;
    if (id == null) return null;
    return _petRepository.findById(id);
  }

  String? get message => _message;
  bool get isMessageError => _isMessageError;

  bool isClaiming(String rewardId) => _claimingRewardIds.contains(rewardId);

  bool isPetOnExpedition(String petId) =>
      _expeditionRepository.isOnExpedition(petId);

  int remainingHoursFor(RunningExpedition expedition) {
    final diff = expedition.endHour - _clockRepository.hour;
    return diff < 0 ? 0 : diff;
  }

  String petNameFor(String petId) =>
      _petRepository.findById(petId)?.name ?? petId;

  String stageLabel(PetStage stage) => switch (stage) {
        PetStage.bayi => 'Bayi',
        PetStage.remaja => 'Remaja',
        PetStage.dewasa => 'Dewasa',
      };

  String statusLabel(PetStatus status) => switch (status) {
        PetStatus.sakit => 'Sakit',
        PetStatus.lapar => 'Lapar',
        PetStatus.lelah => 'Lelah',
        PetStatus.sehat => 'Sehat',
      };

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    await _expeditionRepository.load();
    await loadDestinations();
  }

  Future<void> loadDestinations() async {
    if (_isLoadingDestinations) return;
    _isLoadingDestinations = true;
    _destinationsError = null;
    notifyListeners();

    try {
      await _expeditionRepository.fetchDestinations();
      _destinationsError = null;
    } catch (_) {
      _destinationsError = destinationsUnavailableMessage;
    } finally {
      _isLoadingDestinations = false;
      notifyListeners();
    }
  }

  Future<void> retryLoadDestinations() => loadDestinations();

  void selectPet(String petId) {
    if (_selectedPetId == petId) return;
    _selectedPetId = petId;
    notifyListeners();
  }

  Future<bool> depart(Destination destination) async {
    final pet = selectedPet;
    if (pet == null) {
      _setMessage(noPetSelectedMessage, isError: true);
      return false;
    }

    final result = await _startExpeditionUseCase(
      petId: pet.id,
      destination: destination,
    );
    if (!result.isSuccess) {
      _setMessage(
        result.error ?? 'Gagal memulai ekspedisi',
        isError: true,
      );
      return false;
    }

    _setMessage(
      '${pet.name} berangkat ke ${destination.name}',
      isError: false,
    );
    return true;
  }

  Future<bool> claimReward(String rewardId) async {
    if (_claimingRewardIds.contains(rewardId)) return false;

    _claimingRewardIds.add(rewardId);
    notifyListeners();

    try {
      final result = await _claimRewardUseCase(rewardId);
      if (!result.isSuccess) {
        _setMessage(
          result.error ?? ClaimRewardUseCase.claimFailedMessage,
          isError: true,
        );
        return false;
      }

      final notice = result.notices.isNotEmpty
          ? result.notices.first
          : 'Hadiah berhasil diklaim';
      _setMessage(notice, isError: false);
      return true;
    } finally {
      _claimingRewardIds.remove(rewardId);
      notifyListeners();
    }
  }

  void clearMessage() {
    if (_message == null) return;
    _message = null;
    _isMessageError = false;
  }

  void _setMessage(String text, {required bool isError}) {
    _message = text;
    _isMessageError = isError;
    notifyListeners();
  }

  void _onDependencyChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _expeditionRepository.removeListener(_onDependencyChanged);
    _petRepository.removeListener(_onDependencyChanged);
    _clockRepository.removeListener(_onDependencyChanged);
    super.dispose();
  }
}
