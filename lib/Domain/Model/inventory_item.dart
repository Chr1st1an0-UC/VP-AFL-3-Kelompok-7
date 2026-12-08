import '../shop_rules.dart';
import 'shop_item.dart';

class InventoryItem {
  const InventoryItem({
    required this.item,
    required this.quantity,
  });

  final ShopItem item;
  final int quantity;

  String get itemId => item.id;
  String get name => item.name;
  int get price => item.price;
  int get sellPrice => (item.price * ShopRules.sellPriceRatio).floor();

  InventoryItem copyWith({
    ShopItem? item,
    int? quantity,
  }) {
    return InventoryItem(
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
    );
  }
}