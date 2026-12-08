import 'package:flutter/foundation.dart';
import '../../Domain/Model/inventory_item.dart';
import '../../Domain/Model/shop_item.dart';
import '../../Domain/Repository/inventory_repository.dart';
import '../../Domain/Repository/shop_repository.dart';
import '../../Domain/Repository/wallet_repository.dart';
import '../../Domain/shop_rules.dart';
import '../../Domain/use_case/buy_item_use_case.dart';
import '../../Domain/use_case/sell_item_use_case.dart';

class ShopViewModel extends ChangeNotifier {
  ShopViewModel({
    required ShopRepository shopRepository,
    required InventoryRepository inventoryRepository,
    required WalletRepository walletRepository,
    BuyItemUseCase? buyItemUseCase,
    SellItemUseCase? sellItemUseCase,
  })  : _shopRepository = shopRepository,
        _inventoryRepository = inventoryRepository,
        _walletRepository = walletRepository,
        _buyItemUseCase =
            buyItemUseCase ?? BuyItemUseCase(shopRepository: shopRepository),
        _sellItemUseCase =
            sellItemUseCase ?? SellItemUseCase(shopRepository: shopRepository) {
    _inventoryRepository.addListener(_onExternalChanged);
    _walletRepository.addListener(_onExternalChanged);
  }

  final ShopRepository _shopRepository;
  final InventoryRepository _inventoryRepository;
  final WalletRepository _walletRepository;
  final BuyItemUseCase _buyItemUseCase;
  final SellItemUseCase _sellItemUseCase;

  List<ShopItem> _catalog = const [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _feedbackMessage;
  bool _isError = false;
  int? _trackedDay;
  int _boughtMedicineToday = 0;

  List<ShopItem> get catalog => List.unmodifiable(_catalog);
  List<InventoryItem> get inventoryItems => _inventoryRepository.items;
  int get balance => _walletRepository.balance;
  int get totalItemCount => _inventoryRepository.totalItemCount;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting || _shopRepository.isPurchasing;
  String? get feedbackMessage => _feedbackMessage;
  bool get isError => _isError;

  void _onExternalChanged() {
    notifyListeners();
  }

  bool _isMedicine(ShopItem item) =>
      item.id == 'obat' || item.type == 'medicine' || item.isMedicine;

  void _syncMedicineDay(int effectiveDay) {
    if (_trackedDay != effectiveDay) {
      _trackedDay = effectiveDay;
      _boughtMedicineToday = 0;
    }
  }

  Future<void> init() async {
    _isLoading = true;
    _feedbackMessage = null;
    _isError = false;
    notifyListeners();

    try {
      await _inventoryRepository.load();
      await _walletRepository.load();
      final items = await _shopRepository.fetchCatalog();
      _catalog = items;
    } catch (_) {
      _feedbackMessage = ShopRules.shopBusyMessage;
      _isError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> buyItem({
    required ShopItem item,
    required int quantity,
    required int hour,
    int? day,
  }) async {
    if (_isSubmitting || _shopRepository.isPurchasing) return false;
    if (quantity <= 0) return false;

    await _inventoryRepository.load();
    await _walletRepository.load();

    final effectiveDay = day ?? ShopRules.dayFromHour(hour);
    if (_isMedicine(item)) {
      _syncMedicineDay(effectiveDay);
      if (_boughtMedicineToday + quantity > ShopRules.maxDailyMedicinePurchases) {
        _feedbackMessage = ShopRules.medicineOutOfStockMessage;
        _isError = true;
        notifyListeners();
        return false;
      }
    }

    final validationError = _inventoryRepository.validateAddItem(
      item,
      quantity: quantity,
    );
    if (validationError != null) {
      _feedbackMessage = validationError;
      _isError = true;
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _feedbackMessage = null;
    _isError = false;
    notifyListeners();

    try {
      await _buyItemUseCase(
        item: item,
        quantity: quantity,
        hour: hour,
        day: effectiveDay,
      );
      if (_isMedicine(item)) {
        _syncMedicineDay(effectiveDay);
        _boughtMedicineToday += quantity;
      }
      _feedbackMessage = ShopRules.purchaseDescription(item.name, quantity);
      _isError = false;
      return true;
    } on StateError catch (e) {
      _feedbackMessage = e.message.toString();
      _isError = true;
      return false;
    } catch (_) {
      _feedbackMessage = ShopRules.shopBusyMessage;
      _isError = true;
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> sellItem({
    required ShopItem item,
    required int hour,
    int quantity = 1,
  }) async {
    if (_isSubmitting || _shopRepository.isPurchasing) return false;
    if (quantity <= 0) return false;

    _isSubmitting = true;
    _feedbackMessage = null;
    _isError = false;
    notifyListeners();

    try {
      final earned = await _sellItemUseCase(
        item: item,
        hour: hour,
        quantity: quantity,
      );
      _feedbackMessage = '${ShopRules.sellDescription(item.name)} (+$earned)';
      _isError = false;
      return true;
    } on StateError catch (e) {
      _feedbackMessage = e.message.toString();
      _isError = true;
      return false;
    } catch (_) {
      _feedbackMessage = ShopRules.shopBusyMessage;
      _isError = true;
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _inventoryRepository.removeListener(_onExternalChanged);
    _walletRepository.removeListener(_onExternalChanged);
    super.dispose();
  }
}