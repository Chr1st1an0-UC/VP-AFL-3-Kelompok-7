import '../../Domain/game_rules.dart';

enum PetStatus { sakit, lapar, lelah, sehat }

enum PetStage { bayi, remaja, dewasa }

class Pet {
  const Pet({
    required this.id,
    required this.name,
    required this.hunger,
    required this.happiness,
    required this.energy,
    required this.age,
    required this.carePoints,
    this.sickHours = 0,
    this.lastVitaminDay,
  });

  factory Pet.newPet({required String id, required String name}) => Pet(
        id: id,
        name: name,
        hunger: GameRules.initialHunger,
        happiness: GameRules.initialHappiness,
        energy: GameRules.initialEnergy,
        age: 0,
        carePoints: 0,
      );

  final String id;
  final String name;
  final int hunger;
  final int happiness;
  final int energy;
  final int age;
  final int carePoints;
  final int sickHours;
  final int? lastVitaminDay;


  PetStatus get status {
    if (hunger >= GameRules.sickHungerThreshold ||
        happiness <= GameRules.sickHappinessThreshold) {
      return PetStatus.sakit;
    }
    if (hunger >= GameRules.hungryThreshold) return PetStatus.lapar;
    if (energy <= GameRules.tiredThreshold) return PetStatus.lelah;
    return PetStatus.sehat;
  }

  PetStage get stage {
    if (age >= GameRules.adultAgeHours &&
        carePoints >= GameRules.adultMinCarePoints) {
      return PetStage.dewasa;
    }
    if (age >= GameRules.teenAgeHours) return PetStage.remaja;
    return PetStage.bayi;
  }

  Pet copyWith({
    String? name,
    int? hunger,
    int? happiness,
    int? energy,
    int? age,
    int? carePoints,
    int? sickHours,
    int? lastVitaminDay,
  }) {
    return Pet(
      id: id,
      name: name ?? this.name,
      hunger: _clamp(hunger ?? this.hunger),
      happiness: _clamp(happiness ?? this.happiness),
      energy: _clamp(energy ?? this.energy),
      age: age ?? this.age,
      carePoints: carePoints ?? this.carePoints,
      sickHours: sickHours ?? this.sickHours,
      lastVitaminDay: lastVitaminDay ?? this.lastVitaminDay,
    );
  }

  static int _clamp(int v) =>
      v.clamp(GameRules.minStat, GameRules.maxStat).toInt();


  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'hunger': hunger,
        'happiness': happiness,
        'energy': energy,
        'age': age,
        'carePoints': carePoints,
        'sickHours': sickHours,
        'lastVitaminDay': lastVitaminDay,
      };

  factory Pet.fromJson(Map<String, dynamic> json) => Pet(
        id: json['id'] as String,
        name: json['name'] as String,
        hunger: json['hunger'] as int,
        happiness: json['happiness'] as int,
        energy: json['energy'] as int,
        age: json['age'] as int,
        carePoints: json['carePoints'] as int,
        sickHours: json['sickHours'] as int? ?? 0,
        lastVitaminDay: json['lastVitaminDay'] as int?,
      );
}