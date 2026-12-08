import '../Model/wallet_transaction.dart';
import '../Repository/wallet_repository.dart';

class GetWalletTransactionsUseCase {
  GetWalletTransactionsUseCase({required WalletRepository walletRepository})
      : _walletRepository = walletRepository;

  final WalletRepository _walletRepository;

  Future<List<WalletTransaction>> call({bool recentOnly = true}) async {
    await _walletRepository.load();
    return recentOnly
        ? _walletRepository.recentTransactions
        : _walletRepository.transactions;
  }
}