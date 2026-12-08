class RunningExpedition {
  const RunningExpedition({
    required this.id,
    required this.petId,
    required this.destinationId,
    required this.destinationName,
    required this.startHour,
    required this.endHour,
  });

  final String id;
  final String petId;
  final String destinationId;
  final String destinationName;
  final int startHour;
  final int endHour;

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
  }) {
    return RunningExpedition(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      destinationId: destinationId ?? this.destinationId,
      destinationName: destinationName ?? this.destinationName,
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'destinationId': destinationId,
        'destinationName': destinationName,
        'startHour': startHour,
        'endHour': endHour,
      };

  factory RunningExpedition.fromJson(Map<String, dynamic> json) {
    final petId = json['petId'] as String;
    final startHour = (json['startHour'] as num).toInt();
    return RunningExpedition(
      id: json['id'] as String? ?? 'exp_${petId}_$startHour',
      petId: petId,
      destinationId: json['destinationId'] as String,
      destinationName: json['destinationName'] as String,
      startHour: startHour,
      endHour: (json['endHour'] as num).toInt(),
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
          endHour == other.endHour;

  @override
  int get hashCode => Object.hash(
        id,
        petId,
        destinationId,
        destinationName,
        startHour,
        endHour,
      );
}
