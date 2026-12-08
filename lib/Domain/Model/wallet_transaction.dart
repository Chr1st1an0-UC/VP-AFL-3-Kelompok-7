class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.hour,
    required this.amount,
    required this.description,
  });

  final String id;
  final int hour;
  final int amount;
  final String description;

  WalletTransaction copyWith({
    String? id,
    int? hour,
    int? amount,
    String? description,
  }) {
    return WalletTransaction(
      id: id ?? this.id,
      hour: hour ?? this.hour,
      amount: amount ?? this.amount,
      description: description ?? this.description,
    );
  }
}