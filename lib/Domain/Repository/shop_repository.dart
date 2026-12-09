import '../Model/shop_item.dart';

abstract class ShopRepository {
  bool get isPurchasing;
  Future<List<ShopItem>> fetchCatalog();
  Future<void> purchaseItem({
    required ShopItem item,
    required int quantity,
  });
  Future<int> medicineCountForDay(int day);
  Future<void> recordMedicinePurchase({
    required int day,
    required int quantity,
  });
}