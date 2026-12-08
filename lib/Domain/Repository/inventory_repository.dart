import 'package:flutter/foundation.dart';
import '../Model/inventory_item.dart';
import '../Model/shop_item.dart';

abstract class InventoryRepository implements Listenable {
  Future<void> load();
  List<InventoryItem> get items;
  int get totalItemCount;
  bool get hasBall;

  int quantityOf(String itemId);
  bool hasItem(String itemId, {int minQuantity = 1});
  bool canAddItem(ShopItem item, {int quantity = 1});
  String? validateAddItem(ShopItem item, {int quantity = 1});

  Future<void> addItem(ShopItem item, {int quantity = 1});
  Future<void> consumeItem(
    String itemId, {
    int quantity = 1,
    int? day,
  });
  Future<void> replaceAll(List<InventoryItem> newItems);
}