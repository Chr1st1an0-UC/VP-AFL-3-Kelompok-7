import 'dart:math';

import 'package:flutter/foundation.dart';

import 'Data/Repository/achievement_repository_impl.dart';
import 'Data/Repository/expedition_repository_impl.dart';
import 'Data/Repository/game_clock_repository_impl.dart';
import 'Data/Repository/inventory_repository_impl.dart';
import 'Data/Repository/pet_repository_impl.dart';
import 'Data/Repository/shop_repository_impl.dart';
import 'Data/Repository/wallet_repository_impl.dart';
import 'Data/Service/expedition_service.dart';
import 'Data/Service/shop_service.dart';
import 'Data/Service/storage_service.dart';
import 'Domain/Repository/achievement_repository.dart';
import 'Domain/Repository/assumed_contracts.dart' as module_a_contracts;
import 'Domain/Repository/expedition_repository.dart';
import 'Domain/Repository/game_clock_repository.dart';
import 'Domain/Repository/inventory_repository.dart';
import 'Domain/Repository/pet_repository.dart';
import 'Domain/Repository/shop_repository.dart';
import 'Domain/Repository/wallet_repository.dart';
import 'Domain/use_case/achievement_tracker.dart';
import 'Domain/use_case/adopt_pet_use_case.dart';
import 'Domain/use_case/advance_time_use_case.dart';
import 'Domain/use_case/buy_item_use_case.dart';
import 'Domain/use_case/claim_reward_use_case.dart';
import 'Domain/use_case/feed_pet_use_case.dart';
import 'Domain/use_case/play_pet_use_case.dart';
import 'Domain/use_case/sell_item_use_case.dart';
import 'Domain/use_case/start_expedition_use_case.dart';
import 'Presentation/ViewModel/achievement_view_model.dart';
import 'Presentation/ViewModel/expedition_view_model.dart';
import 'Presentation/ViewModel/shop_view_model.dart';
import 'Presentation/ViewModel/wallet_view_model.dart';
import 'ui/pets/pet_view_model.dart';

/// Composition root tunggal aplikasi PiaraKu (NFR-ARS-03 & NFR-ARS-04).
///
/// Merakit seluruh Service, single-instance Repository, UseCase, dan ViewModel
/// melalui constructor injection.
class AppDependencies {
  AppDependencies._({
    required this.storageService,
    required this.shopService,
    required this.expeditionService,
    required this.clockRepository,
    required this.petRepository,
    required this.inventoryRepository,
    required this.walletRepository,
    required this.shopRepository,
    required this.expeditionRepository,
    required this.achievementRepository,
    required this.achievementTracker,
    required this.startExpeditionUseCase,
    required this.claimRewardUseCase,
    required this.buyItemUseCase,
    required this.sellItemUseCase,
    required this.feedPetUseCase,
    required this.playPetUseCase,
    required this.advanceTimeUseCase,
    required this.adoptPetUseCase,
    required this.petViewModel,
    required this.shopViewModel,
    required this.walletViewModel,
    required this.expeditionViewModel,
    required this.achievementViewModel,
    required this._onWalletChanged,
  }) {
    walletRepository.addListener(_onWalletChanged);
  }

  factory AppDependencies({
    StorageService? storageService,
    double shopFailureRate = 0.1,
    double expeditionFailureRate = 0.1,
    Random? random,
  }) {
    final storage = storageService ?? StorageService();

    // Services (private di dalam repository masing-masing).
    final shopService = ShopService(
      failureRate: shopFailureRate,
      random: random,
    );
    final expeditionService = ExpeditionService(
      failureRate: expeditionFailureRate,
      random: random,
    );

    // Repositories — TEPAT SATU instance masing-masing (NFR-ARS-04).
    final GameClockRepository clockRepository =
        GameClockRepositoryImpl(storage);
    final PetRepository petRepository = PetRepositoryImpl(storage);
    final InventoryRepository inventoryRepository =
        InventoryRepositoryImpl(storageService: storage);
    final WalletRepository walletRepository =
        WalletRepositoryImpl(storageService: storage);
    final ShopRepository shopRepository = ShopRepositoryImpl(
      shopService: shopService,
      storageService: storage,
    );
    final ExpeditionRepository expeditionRepository = ExpeditionRepositoryImpl(
      expeditionService: expeditionService,
      storageService: storage,
    );
    final AchievementRepository achievementRepository =
        AchievementRepositoryImpl(storageService: storage);

    // Module C Use-Cases.
    final achievementTracker = AchievementTracker(
      achievementRepository: achievementRepository,
      walletRepository: walletRepository,
      petRepository: petRepository,
      expeditionRepository: expeditionRepository,
      clockRepository: clockRepository,
    );
    final startExpeditionUseCase = StartExpeditionUseCase(
      expeditionRepository: expeditionRepository,
      petRepository: petRepository,
      clockRepository: clockRepository,
    );
    final claimRewardUseCase = ClaimRewardUseCase(
      expeditionRepository: expeditionRepository,
      walletRepository: walletRepository,
      inventoryRepository: inventoryRepository,
      clockRepository: clockRepository,
      achievementTracker: achievementTracker,
    );

    // Module B Use-Cases.
    final buyItemUseCase = BuyItemUseCase(
      shopRepository: shopRepository,
      inventoryRepository: inventoryRepository,
      walletRepository: walletRepository,
    );
    final sellItemUseCase = SellItemUseCase(
      inventoryRepository: inventoryRepository,
      walletRepository: walletRepository,
    );

    // Bridge kontrak sementara Module A -> single-instance repository asli
    // (tanpa mengubah file Module A / Module B).
    final moduleAInventoryBridge = _InventoryContractBridge(
      inventoryRepository: inventoryRepository,
      clockRepository: clockRepository,
    );
    final moduleAWalletBridge = _WalletContractBridge(walletRepository);
    final moduleAExpeditionBridge = _ExpeditionContractBridge(
      expeditionRepository: expeditionRepository,
      petRepository: petRepository,
    );

    // Module A Use-Cases (AchievementTracker langsung terhubung tanpa adapter).
    final feedPetUseCase = FeedPetUseCase(
      petRepository: petRepository,
      inventoryRepository: moduleAInventoryBridge,
      clockRepository: clockRepository,
      expeditionRepository: moduleAExpeditionBridge,
      achievementTracker: achievementTracker,
    );
    final playPetUseCase = PlayPetUseCase(
      petRepository: petRepository,
      inventoryRepository: moduleAInventoryBridge,
      walletRepository: moduleAWalletBridge,
      clockRepository: clockRepository,
      expeditionRepository: moduleAExpeditionBridge,
      achievementTracker: achievementTracker,
    );
    final advanceTimeUseCase = AdvanceTimeUseCase(
      petRepository: petRepository,
      clockRepository: clockRepository,
      walletRepository: moduleAWalletBridge,
      expeditionRepository: moduleAExpeditionBridge,
      achievementTracker: achievementTracker,
    );
    final adoptPetUseCase = AdoptPetUseCase(
      petRepository: petRepository,
      walletRepository: moduleAWalletBridge,
      clockRepository: clockRepository,
      achievementTracker: achievementTracker,
    );

    // ViewModels.
    final petViewModel = PetViewModel(
      petRepository: petRepository,
      clockRepository: clockRepository,
      inventoryRepository: moduleAInventoryBridge,
      walletRepository: moduleAWalletBridge,
      expeditionRepository: moduleAExpeditionBridge,
      feedPetUseCase: feedPetUseCase,
      playPetUseCase: playPetUseCase,
      advanceTimeUseCase: advanceTimeUseCase,
      adoptPetUseCase: adoptPetUseCase,
    );
    final shopViewModel = ShopViewModel(
      shopRepository: shopRepository,
      inventoryRepository: inventoryRepository,
      walletRepository: walletRepository,
      buyItemUseCase: buyItemUseCase,
      sellItemUseCase: sellItemUseCase,
    );
    final walletViewModel = WalletViewModel(
      walletRepository: walletRepository,
    );
    final expeditionViewModel = ExpeditionViewModel(
      expeditionRepository: expeditionRepository,
      petRepository: petRepository,
      clockRepository: clockRepository,
      startExpeditionUseCase: startExpeditionUseCase,
      claimRewardUseCase: claimRewardUseCase,
    );
    final achievementViewModel = AchievementViewModel(
      achievementRepository: achievementRepository,
    );

    var evaluatingWallet = false;
    void onWalletChanged() {
      if (evaluatingWallet || walletRepository.isBusy) return;
      if (walletRepository.balance < AchievementTracker.juraganMinBalance) {
        return;
      }
      if (achievementRepository.isUnlocked(AchievementTracker.juraganId)) {
        return;
      }
      evaluatingWallet = true;
      achievementTracker.evaluate().whenComplete(() {
        evaluatingWallet = false;
      });
    }

    return AppDependencies._(
      storageService: storage,
      shopService: shopService,
      expeditionService: expeditionService,
      clockRepository: clockRepository,
      petRepository: petRepository,
      inventoryRepository: inventoryRepository,
      walletRepository: walletRepository,
      shopRepository: shopRepository,
      expeditionRepository: expeditionRepository,
      achievementRepository: achievementRepository,
      achievementTracker: achievementTracker,
      startExpeditionUseCase: startExpeditionUseCase,
      claimRewardUseCase: claimRewardUseCase,
      buyItemUseCase: buyItemUseCase,
      sellItemUseCase: sellItemUseCase,
      feedPetUseCase: feedPetUseCase,
      playPetUseCase: playPetUseCase,
      advanceTimeUseCase: advanceTimeUseCase,
      adoptPetUseCase: adoptPetUseCase,
      petViewModel: petViewModel,
      shopViewModel: shopViewModel,
      walletViewModel: walletViewModel,
      expeditionViewModel: expeditionViewModel,
      achievementViewModel: achievementViewModel,
      onWalletChanged: onWalletChanged,
    );
  }

  final StorageService storageService;
  final ShopService shopService;
  final ExpeditionService expeditionService;

  final GameClockRepository clockRepository;
  final PetRepository petRepository;
  final InventoryRepository inventoryRepository;
  final WalletRepository walletRepository;
  final ShopRepository shopRepository;
  final ExpeditionRepository expeditionRepository;
  final AchievementRepository achievementRepository;

  final AchievementTracker achievementTracker;
  final StartExpeditionUseCase startExpeditionUseCase;
  final ClaimRewardUseCase claimRewardUseCase;
  final BuyItemUseCase buyItemUseCase;
  final SellItemUseCase sellItemUseCase;
  final FeedPetUseCase feedPetUseCase;
  final PlayPetUseCase playPetUseCase;
  final AdvanceTimeUseCase advanceTimeUseCase;
  final AdoptPetUseCase adoptPetUseCase;

  final PetViewModel petViewModel;
  final ShopViewModel shopViewModel;
  final WalletViewModel walletViewModel;
  final ExpeditionViewModel expeditionViewModel;
  final AchievementViewModel achievementViewModel;
  final VoidCallback _onWalletChanged;

  /// Memuat seluruh state persisten dari StorageService saat startup (NFR-DAT-01).
  Future<void> init() async {
    await Future.wait([
      clockRepository.load(),
      petRepository.load(),
      inventoryRepository.load(),
      walletRepository.load(),
      expeditionRepository.load(),
      achievementRepository.load(),
    ]);
  }

  void dispose() {
    walletRepository.removeListener(_onWalletChanged);
    petViewModel.dispose();
    shopViewModel.dispose();
    walletViewModel.dispose();
    expeditionViewModel.dispose();
    achievementViewModel.dispose();
  }
}

class _ExpeditionContractBridge
    implements module_a_contracts.ExpeditionRepository {
  _ExpeditionContractBridge({
    required this._expeditionRepository,
    required this._petRepository,
  });

  final ExpeditionRepository _expeditionRepository;
  final PetRepository _petRepository;

  @override
  bool isOnExpedition(String petId) =>
      _expeditionRepository.isOnExpedition(petId);

  @override
  int? endHourOf(String petId) => _expeditionRepository.endHourOf(petId);

  @override
  Future<void> markFinished(int hour) async {
    await _expeditionRepository.completeExpeditionsAtHour(
      hour,
      petNameLookup: (petId) => _petRepository.findById(petId)?.name,
    );
  }

  @override
  void addListener(VoidCallback listener) =>
      _expeditionRepository.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _expeditionRepository.removeListener(listener);
}

class _InventoryContractBridge
    implements module_a_contracts.InventoryRepository {
  _InventoryContractBridge({
    required this._inventoryRepository,
    required this._clockRepository,
  });

  final InventoryRepository _inventoryRepository;
  final GameClockRepository _clockRepository;

  @override
  Map<String, int> get items => {
        for (final entry in _inventoryRepository.items)
          entry.itemId: entry.quantity,
      };

  @override
  int countOf(String itemId) => _inventoryRepository.quantityOf(itemId);

  @override
  Future<bool> removeItem(String itemId, {int quantity = 1}) async {
    try {
      await _inventoryRepository.consumeItem(
        itemId,
        quantity: quantity,
        day: _clockRepository.day,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  void addListener(VoidCallback listener) =>
      _inventoryRepository.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _inventoryRepository.removeListener(listener);
}

class _WalletContractBridge implements module_a_contracts.WalletRepository {
  _WalletContractBridge(this._walletRepository);

  final WalletRepository _walletRepository;

  @override
  int get balance => _walletRepository.balance;

  @override
  Future<bool> recordTransaction({
    required int hour,
    required int amount,
    required String description,
  }) async {
    try {
      await _walletRepository.recordTransaction(
        hour: hour,
        amount: amount,
        description: description,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  void addListener(VoidCallback listener) =>
      _walletRepository.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _walletRepository.removeListener(listener);
}
