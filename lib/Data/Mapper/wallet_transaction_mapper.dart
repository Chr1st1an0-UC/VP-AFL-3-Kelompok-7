import '../../Domain/Model/wallet_transaction.dart';

abstract final class WalletTransactionMapper {
  static WalletTransaction fromMap(Map<String, dynamic> map) {
    return WalletTransaction(
      id: map['id'] as String,
      hour: (map['hour'] as num).toInt(),
      amount: (map['amount'] as num).toInt(),
      description: map['description'] as String,
    );
  }

  static Map<String, dynamic> toMap(WalletTransaction tx) {
    return {
      'id': tx.id,
      'hour': tx.hour,
      'amount': tx.amount,
      'description': tx.description,
    };
  }
}