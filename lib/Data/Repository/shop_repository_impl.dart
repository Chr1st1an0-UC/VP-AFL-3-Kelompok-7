import 'dart:convert';

import '../../Domain/Model/shop_item.dart';
import '../../Domain/Repository/shop_repository.dart';
import '../../Domain/shop_rules.dart';
import '../Mapper/shop_item_mapper.dart';
import '../Service/shop_service.dart';
import '../Service/storage_service.dart';

class ShopRepositoryImpl implements ShopRepository {
  ShopRepositoryImpl({
    required ShopService shopService,
    StorageService? storageService,
  }) : _shopService = shopService,
       _storageService = storageService;

  static const String _medicineLogKey = 'piaraku_medicine_daily_v1';

  final ShopService _shopService;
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

  @override
  Future<void> purchaseItem({
    required ShopItem item,
    required int quantity,
  }) async {
    if (_inFlight) {
      throw StateError(ShopRules.shopBusyMessage);
    }
    if (quantity < 1 || quantity > 5) {
      throw StateError(ShopRules.invalidQuantityMessage);
    }
    _inFlight = true;
    try {
      await _shopService.purchase(item.id, quantity);
    } catch (_) {
      throw StateError(ShopRules.shopBusyMessage);
    } finally {
      _inFlight = false;
    }
  }

  @override
  Future<int> medicineCountForDay(int day) async {
    await _ensureMedicineLogLoaded(day);
    return _boughtMedicineToday;
  }

  @override
  Future<void> recordMedicinePurchase({
    required int day,
    required int quantity,
  }) async {
    await _ensureMedicineLogLoaded(day);
    await _saveMedicineLog(day, _boughtMedicineToday + quantity);
  }
}
