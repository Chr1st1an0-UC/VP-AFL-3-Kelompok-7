class ShopItem {
  const ShopItem({
    required this.id,
    required this.name,
    required this.price,
    required this.type,
    this.hungerEffect,
    this.happinessEffect,
    this.energyEffect,
  });

  final String id;
  final String name;
  final int price;
  final String type;
  final int? hungerEffect;
  final int? happinessEffect;
  final int? energyEffect;

  bool get isToy => id == 'bola' || type == 'toy';
  bool get isFood => type == 'food';
  bool get isMedicine => id == 'obat' || type == 'medicine';
  bool get isVitamin => id == 'vitamin' || type == 'supplement';

  ShopItem copyWith({
    String? id,
    String? name,
    int? price,
    String? type,
    int? hungerEffect,
    int? happinessEffect,
    int? energyEffect,
  }) {
    return ShopItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      type: type ?? this.type,
      hungerEffect: hungerEffect ?? this.hungerEffect,
      happinessEffect: happinessEffect ?? this.happinessEffect,
      energyEffect: energyEffect ?? this.energyEffect,
    );
  }
}