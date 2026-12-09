import '../pet.dart';

class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.durationHours,
    required this.minEnergy,
    required this.energyCost,
    required this.minStage,
    required this.minCoins,
    required this.maxCoins,
  });

  final String id;
  final String name;
  final int durationHours;
  final int minEnergy;
  final int energyCost;
  final PetStage minStage;
  final int minCoins;
  final int maxCoins;

  Destination copyWith({
    String? id,
    String? name,
    int? durationHours,
    int? minEnergy,
    int? energyCost,
    PetStage? minStage,
    int? minCoins,
    int? maxCoins,
  }) {
    return Destination(
      id: id ?? this.id,
      name: name ?? this.name,
      durationHours: durationHours ?? this.durationHours,
      minEnergy: minEnergy ?? this.minEnergy,
      energyCost: energyCost ?? this.energyCost,
      minStage: minStage ?? this.minStage,
      minCoins: minCoins ?? this.minCoins,
      maxCoins: maxCoins ?? this.maxCoins,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'durationHours': durationHours,
        'minEnergy': minEnergy,
        'energyCost': energyCost,
        'minStage': minStage.name,
        'minCoins': minCoins,
        'maxCoins': maxCoins,
      };

  factory Destination.fromJson(Map<String, dynamic> json) {
    final stageName = (json['minStage'] as String?)?.toLowerCase();
    final minStage = PetStage.values.firstWhere(
      (stage) => stage.name == stageName,
      orElse: () => PetStage.bayi,
    );
    final rawDuration = json['hours'] ?? json['durationHours'] ?? json['duration'];
    return Destination(
      id: json['id'] as String,
      name: json['name'] as String,
      durationHours: (rawDuration as num).toInt(),
      minEnergy: (json['minEnergy'] as num).toInt(),
      energyCost: (json['energyCost'] as num).toInt(),
      minStage: minStage,
      minCoins: ((json['coinMin'] ?? json['minCoins']) as num).toInt(),
      maxCoins: ((json['coinMax'] ?? json['maxCoins']) as num).toInt(),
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
          energyCost == other.energyCost &&
          minStage == other.minStage &&
          minCoins == other.minCoins &&
          maxCoins == other.maxCoins;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        durationHours,
        minEnergy,
        energyCost,
        minStage,
        minCoins,
        maxCoins,
      );
}
