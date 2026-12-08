class ClaimedRewardData {
  const ClaimedRewardData({
    required this.rewardId,
    required this.petId,
    required this.petName,
    required this.destinationId,
    required this.destinationName,
    required this.coins,
    this.bonusCoins = 0,
    this.itemId,
    this.itemQuantity = 0,
    this.bagWasFull = false,
    required this.claimedHour,
  });

  final String rewardId;
  final String petId;
  final String petName;
  final String destinationId;
  final String destinationName;
  final int coins;
  final int bonusCoins;
  final String? itemId;
  final int itemQuantity;
  final bool bagWasFull;
  final int claimedHour;

  int get totalCoins => coins + bonusCoins;

  ClaimedRewardData copyWith({
    String? rewardId,
    String? petId,
    String? petName,
    String? destinationId,
    String? destinationName,
    int? coins,
    int? bonusCoins,
    String? itemId,
    bool clearItemId = false,
    int? itemQuantity,
    bool? bagWasFull,
    int? claimedHour,
  }) {
    return ClaimedRewardData(
      rewardId: rewardId ?? this.rewardId,
      petId: petId ?? this.petId,
      petName: petName ?? this.petName,
      destinationId: destinationId ?? this.destinationId,
      destinationName: destinationName ?? this.destinationName,
      coins: coins ?? this.coins,
      bonusCoins: bonusCoins ?? this.bonusCoins,
      itemId: clearItemId ? null : (itemId ?? this.itemId),
      itemQuantity: itemQuantity ?? this.itemQuantity,
      bagWasFull: bagWasFull ?? this.bagWasFull,
      claimedHour: claimedHour ?? this.claimedHour,
    );
  }

  Map<String, dynamic> toJson() => {
        'rewardId': rewardId,
        'petId': petId,
        'petName': petName,
        'destinationId': destinationId,
        'destinationName': destinationName,
        'coins': coins,
        'bonusCoins': bonusCoins,
        'itemId': itemId,
        'itemQuantity': itemQuantity,
        'bagWasFull': bagWasFull,
        'claimedHour': claimedHour,
      };

  factory ClaimedRewardData.fromJson(Map<String, dynamic> json) {
    final itemId = json['itemId'] as String?;
    final rawQty = json['itemQuantity'] as num?;

    return ClaimedRewardData(
      rewardId: json['rewardId'] as String,
      petId: json['petId'] as String,
      petName: json['petName'] as String,
      destinationId: json['destinationId'] as String,
      destinationName: json['destinationName'] as String,
      coins: (json['coins'] as num).toInt(),
      bonusCoins: (json['bonusCoins'] as num?)?.toInt() ?? 0,
      itemId: itemId,
      itemQuantity: rawQty?.toInt() ?? (itemId != null ? 1 : 0),
      bagWasFull: json['bagWasFull'] as bool? ?? false,
      claimedHour: (json['claimedHour'] as num).toInt(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClaimedRewardData &&
          runtimeType == other.runtimeType &&
          rewardId == other.rewardId &&
          petId == other.petId &&
          petName == other.petName &&
          destinationId == other.destinationId &&
          destinationName == other.destinationName &&
          coins == other.coins &&
          bonusCoins == other.bonusCoins &&
          itemId == other.itemId &&
          itemQuantity == other.itemQuantity &&
          bagWasFull == other.bagWasFull &&
          claimedHour == other.claimedHour;

  @override
  int get hashCode => Object.hash(
        rewardId,
        petId,
        petName,
        destinationId,
        destinationName,
        coins,
        bonusCoins,
        itemId,
        itemQuantity,
        bagWasFull,
        claimedHour,
      );
}
