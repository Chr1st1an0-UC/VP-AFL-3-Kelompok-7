import '../pet.dart';

class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.durationHours,
    required this.minEnergy,
    required this.minStage,
    required this.rewardCoins,
    this.rewardItemId,
    this.rewardItemQuantity = 0,
    this.description = '',
  });

  final String id;
  final String name;
  final int durationHours;
  final int minEnergy;
  final PetStage minStage;
  final int rewardCoins;
  final String? rewardItemId;
  final int rewardItemQuantity;
  final String description;

  bool get hasItemReward => rewardItemId != null && rewardItemQuantity > 0;

  Destination copyWith({
    String? id,
    String? name,
    int? durationHours,
    int? minEnergy,
    PetStage? minStage,
    int? rewardCoins,
    String? rewardItemId,
    bool clearRewardItemId = false,
    int? rewardItemQuantity,
    String? description,
  }) {
    return Destination(
      id: id ?? this.id,
      name: name ?? this.name,
      durationHours: durationHours ?? this.durationHours,
      minEnergy: minEnergy ?? this.minEnergy,
      minStage: minStage ?? this.minStage,
      rewardCoins: rewardCoins ?? this.rewardCoins,
      rewardItemId:
          clearRewardItemId ? null : (rewardItemId ?? this.rewardItemId),
      rewardItemQuantity: rewardItemQuantity ?? this.rewardItemQuantity,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'durationHours': durationHours,
        'minEnergy': minEnergy,
        'minStage': minStage.name,
        'rewardCoins': rewardCoins,
        'rewardItemId': rewardItemId,
        'rewardItemQuantity': rewardItemQuantity,
        'description': description,
      };

  factory Destination.fromJson(Map<String, dynamic> json) {
    final stageName = json['minStage'] as String?;
    final minStage = PetStage.values.firstWhere(
      (stage) => stage.name == stageName,
      orElse: () => PetStage.bayi,
    );
    final rewardItemId = json['rewardItemId'] as String?;
    final rawQty = json['rewardItemQuantity'] as num?;

    return Destination(
      id: json['id'] as String,
      name: json['name'] as String,
      durationHours: (json['durationHours'] as num).toInt(),
      minEnergy: (json['minEnergy'] as num).toInt(),
      minStage: minStage,
      rewardCoins: (json['rewardCoins'] as num).toInt(),
      rewardItemId: rewardItemId,
      rewardItemQuantity: rawQty?.toInt() ?? (rewardItemId != null ? 1 : 0),
      description: json['description'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Destination &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          durationHours == other.durationHours &&
          minEnergy == other.minEnergy &&
          minStage == other.minStage &&
          rewardCoins == other.rewardCoins &&
          rewardItemId == other.rewardItemId &&
          rewardItemQuantity == other.rewardItemQuantity &&
          description == other.description;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        durationHours,
        minEnergy,
        minStage,
        rewardCoins,
        rewardItemId,
        rewardItemQuantity,
        description,
      );
}
