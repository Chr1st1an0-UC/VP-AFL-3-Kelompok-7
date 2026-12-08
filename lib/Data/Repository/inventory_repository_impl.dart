import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../Domain/Model/inventory_item.dart';
import '../../Domain/Model/shop_item.dart';
import '../../Domain/Repository/inventory_repository.dart';
import '../../Domain/shop_rules.dart';
import '../Mapper/inventory_item_mapper.dart';
import '../Service/storage_service.dart';

class InventoryRepositoryImpl extends ChangeNotifier
    implements InventoryRepository {
  InventoryRepositoryImpl({required StorageService storageService})
      : _storageService = storageService;

  static const String _storageKey = 'piaraku_inventory_v1';
  static const String _vitaminDayKey = 'piaraku_last_vitamin_day_v1';
  static const ShopItem _initialBiskuit = ShopItem(
    id: 'biskuit',
    name: 'Biskuit',
    price: 10,
    type: 'food',
    hungerEffect: 15,
  );

  final StorageService _storageService;
  List<InventoryItem> _items = const [];
  bool _loaded = false;
  int? _lastVitaminDay;

  @override
  List<InventoryItem> get items => List.unmodifiable(_items);

  @override
  int get totalItemCount =>
      _items.fold<int>(0, (sum, entry) => sum + entry.quantity);

  @override
  bool get hasBall => quantityOf('bola') >= ShopRules.maxToyQuantity;

  @override
  int quantityOf(String itemId) {
    for (final entry in _items) {
      if (entry.itemId == itemId) return entry.quantity;
    }
    return 0;
  }

  @override
  bool hasItem(String itemId, {int minQuantity = 1}) =>
      quantityOf(itemId) >= minQuantity;

  @override
  bool canAddItem(ShopItem item, {int quantity = 1}) =>
      validateAddItem(item, quantity: quantity) == null;

  @override
  String? validateAddItem(ShopItem item, {int quantity = 1}) {
    if (quantity <= 0) return null;
    if (totalItemCount + quantity > ShopRules.maxInventoryCapacity) {
      return ShopRules.bagFullMessage;
    }
    if (item.isToy && (quantity > ShopRules.maxToyQuantity || hasBall)) {
      return ShopRules.maxBallMessage;
    }
    return null;
  }

  @override
  Future<void> load() async {
    if (_loaded) return;
    final raw = await _storageService.read(_storageKey);
    if (raw == null || raw.isEmpty) {
      _items = const [
        InventoryItem(
          item: _initialBiskuit,
          quantity: ShopRules.initialBiscuitCount,
        ),
      ];
      await _persist();
    } else {
      final list = jsonDecode(raw) as List<dynamic>;
      _items = list
          .map(
            (e) => InventoryItemMapper.fromMap(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
    }

    final rawDay = await _storageService.read(_vitaminDayKey);
    if (rawDay != null && rawDay.isNotEmpty) {
      _lastVitaminDay = int.tryParse(rawDay);
    }

    _loaded = true;
    notifyListeners();
  }

  @override
  Future<void> addItem(ShopItem item, {int quantity = 1}) async {
    if (quantity <= 0) return;
    await load();
    final errorMessage = validateAddItem(item, quantity: quantity);
    if (errorMessage != null) {
      throw StateError(errorMessage);
    }
    _items = _mergeItem(_items, item, quantity);
    await _persist();
    notifyListeners();
  }

  @override
  Future<void> consumeItem(
    String itemId, {
    int quantity = 1,
    int? day,
  }) async {
    if (quantity <= 0) return;
    await load();
    final idx = _items.indexWhere((e) => e.itemId == itemId);
    if (idx < 0 || _items[idx].quantity < quantity) {
      throw StateError(ShopRules.outOfStockMessage);
    }

    final targetItem = _items[idx].item;
    if (targetItem.isVitamin && day != null && _lastVitaminDay == day) {
      throw StateError(ShopRules.vitaminAlreadyGivenMessage);
    }

    if (targetItem.isToy) {
      notifyListeners();
      return;
    }

    _items = _reduceItem(_items, idx, quantity);
    if (targetItem.isVitamin && day != null) {
      _lastVitaminDay = day;
      await _storageService.write(_vitaminDayKey, day.toString());
    }
    await _persist();
    notifyListeners();
  }

  @override
  Future<void> replaceAll(List<InventoryItem> newItems) async {
    _items = List<InventoryItem>.from(newItems);
    _loaded = true;
    await _persist();
    notifyListeners();
  }

  List<InventoryItem> _mergeItem(
    List<InventoryItem> current,
    ShopItem item,
    int quantity,
  ) {
    final next = List<InventoryItem>.from(current);
    final idx = next.indexWhere((e) => e.itemId == item.id);
    if (idx >= 0) {
      next[idx] = next[idx].copyWith(
        item: item,
        quantity: next[idx].quantity + quantity,
      );
    } else {
      next.add(InventoryItem(item: item, quantity: quantity));
    }
    return next;
  }

  List<InventoryItem> _reduceItem(
    List<InventoryItem> current,
    int index,
    int quantity,
  ) {
    final next = List<InventoryItem>.from(current);
    final nextQty = next[index].quantity - quantity;
    if (nextQty <= 0) {
      next.removeAt(index);
    } else {
      next[index] = next[index].copyWith(quantity: nextQty);
    }
    return next;
  }

  Future<void> _persist() async {
    final payload = _items.map(InventoryItemMapper.toMap).toList(growable: false);
    await _storageService.write(_storageKey, jsonEncode(payload));
  }
}