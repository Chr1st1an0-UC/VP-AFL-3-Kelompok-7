class ClaimedRewardData {
  const ClaimedRewardData({
    required this.coins,
    this.itemId,
  });

  final int coins;
  final String? itemId;

  bool get hasItem => itemId != null;

  ClaimedRewardData copyWith({
    int? coins,
    String? itemId,
    bool clearItemId = false,
  }) {
    return ClaimedRewardData(
      coins: coins ?? this.coins,
      itemId: clearItemId ? null : (itemId ?? this.itemId),
    );
  }

  Map<String, dynamic> toJson() => {
        'coins': coins,
        'itemId': itemId,
      };

  factory ClaimedRewardData.fromJson(Map<String, dynamic> json) {
    return ClaimedRewardData(
      coins: (json['coins'] as num).toInt(),
      itemId: (json['item'] ?? json['itemId']) as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClaimedRewardData &&
          runtimeType == other.runtimeType &&
          coins == other.coins &&
          itemId == other.itemId;

  @override
  int get hashCode => Object.hash(coins, itemId);
}
