import '../Repository/wallet_repository.dart';

class GetWalletBalanceUseCase {
  GetWalletBalanceUseCase({required WalletRepository walletRepository})
      : _walletRepository = walletRepository;

  final WalletRepository _walletRepository;

  Future<int> call() async {
    await _walletRepository.load();
    return _walletRepository.balance;
  }
}