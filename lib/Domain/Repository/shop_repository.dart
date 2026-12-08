import '../Model/shop_item.dart';

abstract class ShopRepository {
  Future<List<ShopItem>> fetchCatalog();
  Future<void> purchaseItem({
    required ShopItem item,
    required int quantity,
  });
}