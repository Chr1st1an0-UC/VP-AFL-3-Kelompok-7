import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../Domain/Model/wallet_transaction.dart';
import '../../Domain/Repository/wallet_repository.dart';
import '../../Domain/shop_rules.dart';
import '../Mapper/wallet_transaction_mapper.dart';
import '../Service/storage_service.dart';

class WalletRepositoryImpl extends ChangeNotifier implements WalletRepository {
  WalletRepositoryImpl({required StorageService storageService})
      : _storageService = storageService;

  static const String _storageKey = 'piaraku_transactions_v1';

  final StorageService _storageService;
  List<WalletTransaction> _transactions = const [];
  bool _loaded = false;
  bool _inFlight = false;
  int _seq = 0;

  @override
  int get balance {
    final sum = _transactions.fold<int>(0, (acc, tx) => acc + tx.amount);
    return ShopRules.initialCoins + sum;
  }

  @override
  bool get isBusy => _inFlight;

  @override
  List<WalletTransaction> get transactions => List.unmodifiable(_transactions);

  @override
  List<WalletTransaction> get recentTransactions {
    final reversed = _transactions.reversed.toList(growable: false);
    if (reversed.length <= ShopRules.maxRecentTransactions) return reversed;
    return reversed.sublist(0, ShopRules.maxRecentTransactions);
  }

  @override
  Future<void> load() async {
    if (_loaded) return;
    final raw = await _storageService.read(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      final list = jsonDecode(raw) as List<dynamic>;
      _transactions = list
          .map(
            (e) => WalletTransactionMapper.fromMap(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
      _seq = _transactions.length;
    }
    _loaded = true;
    notifyListeners();
  }

  @override
  Future<void> recordTransaction({
    required int hour,
    required int amount,
    required String description,
  }) async {
    if (_inFlight) return;
    _inFlight = true;
    notifyListeners();

    try {
      await load();
      if (balance + amount < 0) {
        throw StateError(ShopRules.insufficientCoinsMessage);
      }

      _seq += 1;
      final tx = WalletTransaction(
        id: 'tx_${hour}_$_seq',
        hour: hour,
        amount: amount,
        description: description,
      );
      _transactions = [..._transactions, tx];
      await _persist();
      notifyListeners();
    } finally {
      _inFlight = false;
      notifyListeners();
    }
  }

  @override
  Future<void> replaceTransactions(
    List<WalletTransaction> newTransactions,
  ) async {
    _transactions = List<WalletTransaction>.from(newTransactions);
    _seq = _transactions.length;
    _loaded = true;
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final payload =
        _transactions.map(WalletTransactionMapper.toMap).toList(growable: false);
    await _storageService.write(_storageKey, jsonEncode(payload));
  }
}