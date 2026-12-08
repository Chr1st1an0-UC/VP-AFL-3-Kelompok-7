class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    this.isUnlocked = false,
    this.unlockedHour,
    this.progress = 0,
    this.target = 1,
  });

  final String id;
  final String title;
  final String description;
  final bool isUnlocked;
  final int? unlockedHour;
  final int progress;
  final int target;

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    bool? isUnlocked,
    int? unlockedHour,
    bool clearUnlockedHour = false,
    int? progress,
    int? target,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedHour:
          clearUnlockedHour ? null : (unlockedHour ?? this.unlockedHour),
      progress: progress ?? this.progress,
      target: target ?? this.target,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'isUnlocked': isUnlocked,
        'unlockedHour': unlockedHour,
        'progress': progress,
        'target': target,
      };

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      unlockedHour: (json['unlockedHour'] as num?)?.toInt(),
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      target: (json['target'] as num?)?.toInt() ?? 1,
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
          isUnlocked == other.isUnlocked &&
          unlockedHour == other.unlockedHour &&
          progress == other.progress &&
          target == other.target;

  @override
  int get hashCode => Object.hash(
        id,
        title,
        description,
        isUnlocked,
        unlockedHour,
        progress,
        target,
      );
}
