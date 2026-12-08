import '../Model/shop_item.dart';

abstract class ShopRepository {
  bool get isPurchasing;
  Future<List<ShopItem>> fetchCatalog();
  Future<void> purchaseItem({
    required ShopItem item,
    required int quantity,
    required int hour,
    int? day,
  });
  Future<int> sellItem({
    required InventoryItemSellTarget target,
    required int hour,
  });
}

class InventoryItemSellTarget {
  const InventoryItemSellTarget({
    required this.item,
    required this.quantity = 1,
  });

  final ShopItem item;
  final int quantity;
}