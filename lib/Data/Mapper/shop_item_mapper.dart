import '../../Domain/Model/shop_item.dart';

abstract final class ShopItemMapper {
  static ShopItem fromMap(Map<String, dynamic> map) {
    final hunger = map['hunger'] ?? map['hungerEffect'];
    final happiness = map['happiness'] ?? map['happinessEffect'];
    final energy = map['energy'] ?? map['energyEffect'];

    return ShopItem(
      id: map['id'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toInt(),
      type: map['type'] as String,
      hungerEffect: hunger is num ? hunger.toInt() : null,
      happinessEffect: happiness is num ? happiness.toInt() : null,
      energyEffect: energy is num ? energy.toInt() : null,
    );
  }

  static Map<String, dynamic> toMap(ShopItem item) {
    return {
      'id': item.id,
      'name': item.name,
      'price': item.price,
      'type': item.type,
      if (item.hungerEffect != null) 'hunger': item.hungerEffect,
      if (item.happinessEffect != null) 'happiness': item.happinessEffect,
      if (item.energyEffect != null) 'energy': item.energyEffect,
    };
  }
}