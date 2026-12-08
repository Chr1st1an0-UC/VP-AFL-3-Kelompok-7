class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardCoins,
    this.isUnlocked = false,
    this.unlockedHour,
  });

  final String id;
  final String title;
  final String description;
  final int rewardCoins;
  final bool isUnlocked;
  final int? unlockedHour;

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    int? rewardCoins,
    bool? isUnlocked,
    int? unlockedHour,
    bool clearUnlockedHour = false,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      rewardCoins: rewardCoins ?? this.rewardCoins,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedHour:
          clearUnlockedHour ? null : (unlockedHour ?? this.unlockedHour),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'rewardCoins': rewardCoins,
        'isUnlocked': isUnlocked,
        'unlockedHour': unlockedHour,
      };

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      rewardCoins: (json['rewardCoins'] as num?)?.toInt() ?? 0,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      unlockedHour: (json['unlockedHour'] as num?)?.toInt(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Achievement &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          rewardCoins == other.rewardCoins &&
          isUnlocked == other.isUnlocked &&
          unlockedHour == other.unlockedHour;

  @override
  int get hashCode => Object.hash(
        id,
        title,
        description,
        rewardCoins,
        isUnlocked,
        unlockedHour,
      );
}
