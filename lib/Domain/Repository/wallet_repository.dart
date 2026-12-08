import 'package:flutter/foundation.dart';
import '../Model/wallet_transaction.dart';

abstract class WalletRepository implements Listenable {
  Future<void> load();
  int get balance;
  bool get isBusy;
  List<WalletTransaction> get transactions;
  List<WalletTransaction> get recentTransactions;

  Future<void> recordTransaction({
    required int hour,
    required int amount,
    required String description,
  });

  Future<void> replaceTransactions(List<WalletTransaction> newTransactions);
}