class RunningExpedition {
  const RunningExpedition({
    required this.id,
    required this.petId,
    required this.destinationId,
    required this.destinationName,
    required this.startHour,
    required this.endHour,
    required this.rewardCoins,
    this.rewardItemId,
    this.rewardItemQuantity = 0,
  });

  final String id;
  final String petId;
  final String destinationId;
  final String destinationName;
  final int startHour;
  final int endHour;
  final int rewardCoins;
  final String? rewardItemId;
  final int rewardItemQuantity;

  int get durationHours => (endHour - startHour).clamp(0, endHour);

  bool isCompletedAt(int currentHour) => currentHour >= endHour;

  int remainingHours(int currentHour) {
    final diff = endHour - currentHour;
    return diff < 0 ? 0 : diff;
  }

  RunningExpedition copyWith({
    String? id,
    String? petId,
    String? destinationId,
    String? destinationName,
    int? startHour,
    int? endHour,
    int? rewardCoins,
    String? rewardItemId,
    bool clearRewardItemId = false,
    int? rewardItemQuantity,
  }) {
    return RunningExpedition(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      destinationId: destinationId ?? this.destinationId,
      destinationName: destinationName ?? this.destinationName,
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
      rewardCoins: rewardCoins ?? this.rewardCoins,
      rewardItemId:
          clearRewardItemId ? null : (rewardItemId ?? this.rewardItemId),
      rewardItemQuantity: rewardItemQuantity ?? this.rewardItemQuantity,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'destinationId': destinationId,
        'destinationName': destinationName,
        'startHour': startHour,
        'endHour': endHour,
        'rewardCoins': rewardCoins,
        'rewardItemId': rewardItemId,
        'rewardItemQuantity': rewardItemQuantity,
      };

  factory RunningExpedition.fromJson(Map<String, dynamic> json) {
    final rewardItemId = json['rewardItemId'] as String?;
    final rawQty = json['rewardItemQuantity'] as num?;

    return RunningExpedition(
      id: json['id'] as String,
      petId: json['petId'] as String,
      destinationId: json['destinationId'] as String,
      destinationName: json['destinationName'] as String,
      startHour: (json['startHour'] as num).toInt(),
      endHour: (json['endHour'] as num).toInt(),
      rewardCoins: (json['rewardCoins'] as num).toInt(),
      rewardItemId: rewardItemId,
      rewardItemQuantity: rawQty?.toInt() ?? (rewardItemId != null ? 1 : 0),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RunningExpedition &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          petId == other.petId &&
          destinationId == other.destinationId &&
          destinationName == other.destinationName &&
          startHour == other.startHour &&
          endHour == other.endHour &&
          rewardCoins == other.rewardCoins &&
          rewardItemId == other.rewardItemId &&
          rewardItemQuantity == other.rewardItemQuantity;

  @override
  int get hashCode => Object.hash(
        id,
        petId,
        destinationId,
        destinationName,
        startHour,
        endHour,
        rewardCoins,
        rewardItemId,
        rewardItemQuantity,
      );
}
