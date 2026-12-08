import 'package:flutter/foundation.dart';

import '../../Domain/Repository/assumed_contracts.dart';
import '../../Domain/Repository/game_clock_repository.dart';
import '../../Domain/Repository/pet_repository.dart';
import '../../Domain/action_result.dart';
import '../../Domain/game_rules.dart';
import '../../Domain/pet.dart';
import '../../Domain/pet_massage.dart';
import '../../Domain/use_case/adopt_pet_use_case.dart';
import '../../Domain/use_case/advance_time_use_case.dart';
import '../../Domain/use_case/feed_pet_use_case.dart';
import '../../Domain/use_case/play_pet_use_case.dart';

class PetFeedback {
  const PetFeedback({required this.message, required this.isError});

  final String message;
  final bool isError;
}

enum FeedItemCategory { food, medicine, supplement }

enum PetHealthStatus { sakit, lapar, lelah, sehat }

enum PetGrowthStage { bayi, remaja, dewasa }

class FeedInventoryItem {
  const FeedInventoryItem({
    required this.itemId,
    required this.displayName,
    required this.count,
    required this.category,
  });

  final String itemId;
  final String displayName;
  final int count;
  final FeedItemCategory category;
}

class PetUiModel {
  const PetUiModel({
    required this.id,
    required this.name,
    required this.hunger,
    required this.happiness,
    required this.energy,
    required this.age,
    required this.carePoints,
    required this.status,
    required this.stage,
    required this.onExpedition,
    this.expeditionEndHour,
  });

  final String id;
  final String name;
  final int hunger;
  final int happiness;
  final int energy;
  final int age;
  final int carePoints;
  final PetHealthStatus status;
  final PetGrowthStage stage;
  final bool onExpedition;
  final int? expeditionEndHour;
}


class PetViewModel extends ChangeNotifier {
  PetViewModel({
    required PetRepository petRepository,
    required GameClockRepository clockRepository,
    required InventoryRepository inventoryRepository,
    required WalletRepository walletRepository,
    required ExpeditionRepository expeditionRepository,
    required FeedPetUseCase feedPetUseCase,
    required PlayPetUseCase playPetUseCase,
    required AdvanceTimeUseCase advanceTimeUseCase,
    required AdoptPetUseCase adoptPetUseCase,
  })  : _petRepository = petRepository,
        _clockRepository = clockRepository,
        _inventoryRepository = inventoryRepository,
        _walletRepository = walletRepository,
        _expeditionRepository = expeditionRepository,
        _feedPetUseCase = feedPetUseCase,
        _playPetUseCase = playPetUseCase,
        _advanceTimeUseCase = advanceTimeUseCase,
        _adoptPetUseCase = adoptPetUseCase {
    _petRepository.addListener(_onDependencyChanged);
    _clockRepository.addListener(_onDependencyChanged);
    _inventoryRepository.addListener(_onDependencyChanged);
    _walletRepository.addListener(_onDependencyChanged);
    _expeditionRepository.addListener(_onDependencyChanged);
  }

  final PetRepository _petRepository;
  final GameClockRepository _clockRepository;
  final InventoryRepository _inventoryRepository;
  final WalletRepository _walletRepository;
  final ExpeditionRepository _expeditionRepository;

  final FeedPetUseCase _feedPetUseCase;
  final PlayPetUseCase _playPetUseCase;
  final AdvanceTimeUseCase _advanceTimeUseCase;
  final AdoptPetUseCase _adoptPetUseCase;

  bool _isInitialized = false;
  bool _isBusy = false;
  final List<PetFeedback> _feedbackQueue = [];

  bool get isInitialized => _isInitialized;
  bool get isBusy => _isBusy;

  List<PetUiModel> get pets => _petRepository.pets.map(_toUiModel).toList();

  PetUiModel? get selectedPet {
    final pet = _petRepository.selectedPet;
    return pet == null ? null : _toUiModel(pet);
  }

  String? get selectedPetId => _petRepository.selectedPetId;
  bool get hasPets => _petRepository.pets.isNotEmpty;

  int get hour => _clockRepository.hour;
  int get day => _clockRepository.day;
  int get coins => _walletRepository.balance;

  bool get hasBall => _inventoryRepository.countOf(GameRules.ballId) > 0;

  List<FeedInventoryItem> get availableFeedItems {
    final result = <FeedInventoryItem>[];
    for (final entry in _inventoryRepository.items.entries) {
      if (entry.value <= 0) continue;
      final effect = GameRules.itemEffects[entry.key];
      if (effect == null || effect.type == ItemType.toy) continue;
      result.add(
        FeedInventoryItem(
          itemId: entry.key,
          displayName: GameRules.itemDisplayNames[entry.key] ?? entry.key,
          count: entry.value,
          category: switch (effect.type) {
            ItemType.food => FeedItemCategory.food,
            ItemType.medicine => FeedItemCategory.medicine,
            ItemType.supplement => FeedItemCategory.supplement,
            ItemType.toy => FeedItemCategory.food,
          },
        ),
      );
    }
    return result;
  }

  List<PetFeedback> get pendingFeedback => List.unmodifiable(_feedbackQueue);

  List<PetFeedback> consumeFeedback() {
    if (_feedbackQueue.isEmpty) return const [];
    final items = List<PetFeedback>.from(_feedbackQueue);
    _feedbackQueue.clear();
    return items;
  }

  Future<void> init() async {
    if (_isInitialized) return;
    await _runBusy(() async {
      await _clockRepository.load();
      await _petRepository.load();
      _isInitialized = true;
    });
  }

  Future<void> selectPet(String petId) async {
    await _runBusy(() async {
      await _petRepository.selectPet(petId);
    });
  }

  bool canStartAdoption() {
    final blocked = _adoptPetUseCase.checkEligibility();
    if (blocked != null) {
      _recordResult(blocked);
      notifyListeners();
      return false;
    }
    return true;
  }

  Future<bool> adoptPet(String name) async {
    var success = false;
    await _runBusy(() async {
      final result = await _adoptPetUseCase(name);
      _recordResult(result);
      success = result.isSuccess;
    });
    return success;
  }

  Future<void> feed(String itemId) async {
    final pet = _petRepository.selectedPet;
    if (pet == null) {
      _pushError(PetMessages.petNotFound);
      return;
    }
    await _runBusy(() async {
      final result = await _feedPetUseCase(petId: pet.id, itemId: itemId);
      _recordResult(result);
    });
  }

  void notifyNoFeedItems() {
    _pushError(PetMessages.outOfStock);
  }

  Future<void> play() async {
    final pet = _petRepository.selectedPet;
    if (pet == null) {
      _pushError(PetMessages.petNotFound);
      return;
    }
    await _runBusy(() async {
      final result = await _playPetUseCase(pet.id);
      _recordResult(result);
    });
  }

  Future<void> sleep() async {
    final pet = _petRepository.selectedPet;
    if (pet == null) {
      _pushError(PetMessages.petNotFound);
      return;
    }
    await _runBusy(() async {
      final result = await _advanceTimeUseCase.sleep(pet.id);
      _recordResult(result);
    });
  }

  Future<void> skipOneHour() async {
    await _runBusy(() async {
      final result = await _advanceTimeUseCase.skipOneHour();
      _recordResult(result);
    });
  }

  PetUiModel _toUiModel(Pet pet) => PetUiModel(
        id: pet.id,
        name: pet.name,
        hunger: pet.hunger,
        happiness: pet.happiness,
        energy: pet.energy,
        age: pet.age,
        carePoints: pet.carePoints,
        status: switch (pet.status) {
          PetStatus.sakit => PetHealthStatus.sakit,
          PetStatus.lapar => PetHealthStatus.lapar,
          PetStatus.lelah => PetHealthStatus.lelah,
          PetStatus.sehat => PetHealthStatus.sehat,
        },
        stage: switch (pet.stage) {
          PetStage.bayi => PetGrowthStage.bayi,
          PetStage.remaja => PetGrowthStage.remaja,
          PetStage.dewasa => PetGrowthStage.dewasa,
        },
        onExpedition: _expeditionRepository.isOnExpedition(pet.id),
        expeditionEndHour: _expeditionRepository.endHourOf(pet.id),
      );

  Future<void> _runBusy(Future<void> Function() action) async {
    if (_isBusy) return;
    _isBusy = true;
    notifyListeners();
    try {
      await action();
    } catch (_) {
      _feedbackQueue.add(
        const PetFeedback(
          message: 'Terjadi kesalahan, coba lagi',
          isError: true,
        ),
      );
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void _recordResult(ActionResult result) {
    if (!result.isSuccess && result.error != null) {
      _feedbackQueue.add(PetFeedback(message: result.error!, isError: true));
    }
    for (final notice in result.notices) {
      _feedbackQueue.add(PetFeedback(message: notice, isError: false));
    }
  }

  void _pushError(String message) {
    _feedbackQueue.add(PetFeedback(message: message, isError: true));
    notifyListeners();
  }

  void _onDependencyChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _petRepository.removeListener(_onDependencyChanged);
    _clockRepository.removeListener(_onDependencyChanged);
    _inventoryRepository.removeListener(_onDependencyChanged);
    _walletRepository.removeListener(_onDependencyChanged);
    _expeditionRepository.removeListener(_onDependencyChanged);
    super.dispose();
  }
}
