import '../../Domain/Model/inventory_item.dart';
import 'shop_item_mapper.dart';

abstract final class InventoryItemMapper {
  static InventoryItem fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      item: ShopItemMapper.fromMap(Map<String, dynamic>.from(map['item'] as Map)),
      quantity: (map['quantity'] as num).toInt(),
    );
  }

  static Map<String, dynamic> toMap(InventoryItem entry) {
    return {
      'item': ShopItemMapper.toMap(entry.item),
      'quantity': entry.quantity,
    };
  }
}