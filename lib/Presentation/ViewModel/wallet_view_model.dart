import 'package:flutter/foundation.dart';
import '../../Domain/Model/wallet_transaction.dart';
import '../../Domain/Repository/wallet_repository.dart';

class WalletViewModel extends ChangeNotifier {
  WalletViewModel({required WalletRepository walletRepository})
      : _walletRepository = walletRepository {
    _walletRepository.addListener(_onWalletChanged);
  }

  final WalletRepository _walletRepository;
  bool _isLoading = false;

  int get balance => _walletRepository.balance;
  bool get isLoading => _isLoading;
  bool get isBusy => _walletRepository.isBusy;
  List<WalletTransaction> get transactions => _walletRepository.recentTransactions;

  void _onWalletChanged() {
    notifyListeners();
  }

  Future<void> loadWallet() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _walletRepository.load();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _walletRepository.removeListener(_onWalletChanged);
    super.dispose();
  }
}