class PendingReward {
  const PendingReward({
    required this.id,
    required this.petId,
    required this.petName,
    required this.destinationId,
    required this.destinationName,
    required this.completedHour,
  });

  final String id;
  final String petId;
  final String petName;
  final String destinationId;
  final String destinationName;
  final int completedHour;

  PendingReward copyWith({
    String? id,
    String? petId,
    String? petName,
    String? destinationId,
    String? destinationName,
    int? completedHour,
  }) {
    return PendingReward(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      petName: petName ?? this.petName,
      destinationId: destinationId ?? this.destinationId,
      destinationName: destinationName ?? this.destinationName,
      completedHour: completedHour ?? this.completedHour,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'petName': petName,
        'destinationId': destinationId,
        'destinationName': destinationName,
        'completedHour': completedHour,
      };

  factory PendingReward.fromJson(Map<String, dynamic> json) {
    return PendingReward(
      id: json['id'] as String,
      petId: json['petId'] as String,
      petName: json['petName'] as String,
      destinationId: json['destinationId'] as String,
      destinationName: json['destinationName'] as String,
      completedHour: (json['completedHour'] as num).toInt(),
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
          completedHour == other.completedHour;

  @override
  int get hashCode => Object.hash(
        id,
        petId,
        petName,
        destinationId,
        destinationName,
        completedHour,
      );
}
