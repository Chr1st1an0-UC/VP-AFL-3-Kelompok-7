import 'dart:convert';
import '../../Domain/Model/shop_item.dart';
import '../../Domain/Repository/inventory_repository.dart';
import '../../Domain/Repository/shop_repository.dart';
import '../../Domain/Repository/wallet_repository.dart';
import '../../Domain/shop_rules.dart';
import '../Mapper/shop_item_mapper.dart';
import '../Service/shop_service.dart';
import '../Service/storage_service.dart';

class ShopRepositoryImpl implements ShopRepository {
  ShopRepositoryImpl({
    required ShopService shopService,
    required InventoryRepository inventoryRepository,
    required WalletRepository walletRepository,
    StorageService? storageService,
  })  : _shopService = shopService,
        _inventoryRepository = inventoryRepository,
        _walletRepository = walletRepository,
        _storageService = storageService;

  static const String _medicineLogKey = 'piaraku_medicine_daily_v1';

  final ShopService _shopService;
  final InventoryRepository _inventoryRepository;
  final WalletRepository _walletRepository;
  final StorageService? _storageService;

  bool _inFlight = false;
  bool _medicineLogLoaded = false;
  int? _trackedDay;
  int _boughtMedicineToday = 0;

  @override
  bool get isPurchasing => _inFlight;

  @override
  Future<List<ShopItem>> fetchCatalog() async {
    final rawItems = await _shopService.fetchCatalog();
    return rawItems.map(ShopItemMapper.fromMap).toList(growable: false);
  }

  Future<void> _ensureMedicineLogLoaded(int targetDay) async {
    if (!_medicineLogLoaded && _storageService != null) {
      final raw = await _storageService.read(_medicineLogKey);
      if (raw != null && raw.isNotEmpty) {
        final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
        _trackedDay = (map['day'] as num?)?.toInt();
        _boughtMedicineToday = (map['count'] as num?)?.toInt() ?? 0;
      }
      _medicineLogLoaded = true;
    }

    if (_trackedDay != targetDay) {
      _trackedDay = targetDay;
      _boughtMedicineToday = 0;
    }
  }

  Future<void> _saveMedicineLog(int day, int count) async {
    _trackedDay = day;
    _boughtMedicineToday = count;
    _medicineLogLoaded = true;
    if (_storageService != null) {
      await _storageService.write(
        _medicineLogKey,
        jsonEncode({'day': day, 'count': count}),
      );
    }
  }

  bool _isMedicine(ShopItem item) =>
      item.id == 'obat' || item.type == 'medicine' || item.isMedicine;

  @override
  Future<void> purchaseItem({
    required ShopItem item,
    required int quantity,
    required int hour,
    int? day,
  }) async {
    if (_inFlight) return;
    if (quantity <= 0) return;

    await _inventoryRepository.load();
    await _walletRepository.load();

    final effectiveDay = day ?? ShopRules.dayFromHour(hour);
    if (_isMedicine(item)) {
      await _ensureMedicineLogLoaded(effectiveDay);
      if (_boughtMedicineToday + quantity > ShopRules.maxDailyMedicinePurchases) {
        throw StateError(ShopRules.medicineOutOfStockMessage);
      }
    }

    final validationError = _inventoryRepository.validateAddItem(
      item,
      quantity: quantity,
    );
    if (validationError != null) {
      throw StateError(validationError);
    }

    final totalCost = item.price * quantity;
    if (_walletRepository.balance < totalCost) {
      throw StateError(ShopRules.insufficientCoinsMessage);
    }

    _inFlight = true;
    try {
      await _shopService.purchase(item.id, quantity);
      await _walletRepository.recordTransaction(
        hour: hour,
        amount: -totalCost,
        description: ShopRules.purchaseDescription(item.name, quantity),
      );
      await _inventoryRepository.addItem(item, quantity: quantity);

      if (_isMedicine(item)) {
        await _saveMedicineLog(effectiveDay, _boughtMedicineToday + quantity);
      }
    } on StateError {
      rethrow;
    } catch (_) {
      throw StateError(ShopRules.shopBusyMessage);
    } finally {
      _inFlight = false;
    }
  }

  @override
  Future<int> sellItem({
    required InventoryItemSellTarget target,
    required int hour,
  }) async {
    if (_inFlight) return 0;
    if (target.quantity <= 0) return 0;

    await _inventoryRepository.load();
    await _walletRepository.load();

    if (!_inventoryRepository.hasItem(
      target.item.id,
      minQuantity: target.quantity,
    )) {
      throw StateError(ShopRules.outOfStockMessage);
    }

    final unitSellPrice = ShopRules.sellPriceFor(
      itemId: target.item.id,
      purchasePrice: target.item.price,
    );
    final earnedCoins = unitSellPrice * target.quantity;

    _inFlight = true;
    try {
      await _inventoryRepository.consumeItem(
        target.item.id,
        quantity: target.quantity,
      );
      await _walletRepository.recordTransaction(
        hour: hour,
        amount: earnedCoins,
        description: ShopRules.sellDescription(target.item.name),
      );
      return earnedCoins;
    } finally {
      _inFlight = false;
    }
  }
}