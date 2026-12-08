class PendingReward {
  const PendingReward({
    required this.id,
    required this.petId,
    required this.petName,
    required this.destinationId,
    required this.destinationName,
    required this.completedHour,
    required this.coins,
    this.itemId,
    this.itemQuantity = 0,
  });

  final String id;
  final String petId;
  final String petName;
  final String destinationId;
  final String destinationName;
  final int completedHour;
  final int coins;
  final String? itemId;
  final int itemQuantity;

  bool get hasItemReward => itemId != null && itemQuantity > 0;

  PendingReward copyWith({
    String? id,
    String? petId,
    String? petName,
    String? destinationId,
    String? destinationName,
    int? completedHour,
    int? coins,
    String? itemId,
    bool clearItemId = false,
    int? itemQuantity,
  }) {
    return PendingReward(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      petName: petName ?? this.petName,
      destinationId: destinationId ?? this.destinationId,
      destinationName: destinationName ?? this.destinationName,
      completedHour: completedHour ?? this.completedHour,
      coins: coins ?? this.coins,
      itemId: clearItemId ? null : (itemId ?? this.itemId),
      itemQuantity: itemQuantity ?? this.itemQuantity,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'petName': petName,
        'destinationId': destinationId,
        'destinationName': destinationName,
        'completedHour': completedHour,
        'coins': coins,
        'itemId': itemId,
        'itemQuantity': itemQuantity,
      };

  factory PendingReward.fromJson(Map<String, dynamic> json) {
    final itemId = json['itemId'] as String?;
    final rawQty = json['itemQuantity'] as num?;

    return PendingReward(
      id: json['id'] as String,
      petId: json['petId'] as String,
      petName: json['petName'] as String,
      destinationId: json['destinationId'] as String,
      destinationName: json['destinationName'] as String,
      completedHour: (json['completedHour'] as num).toInt(),
      coins: (json['coins'] as num).toInt(),
      itemId: itemId,
      itemQuantity: rawQty?.toInt() ?? (itemId != null ? 1 : 0),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PendingReward &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          petId == other.petId &&
          petName == other.petName &&
          destinationId == other.destinationId &&
          destinationName == other.destinationName &&
          completedHour == other.completedHour &&
          coins == other.coins &&
          itemId == other.itemId &&
          itemQuantity == other.itemQuantity;

  @override
  int get hashCode => Object.hash(
        id,
        petId,
        petName,
        destinationId,
        destinationName,
        completedHour,
        coins,
        itemId,
        itemQuantity,
      );
}
