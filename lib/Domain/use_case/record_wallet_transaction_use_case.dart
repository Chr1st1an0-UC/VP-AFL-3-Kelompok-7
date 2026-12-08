import '../Repository/wallet_repository.dart';

class RecordWalletTransactionUseCase {
  RecordWalletTransactionUseCase({required WalletRepository walletRepository})
      : _walletRepository = walletRepository;

  final WalletRepository _walletRepository;

  Future<void> call({
    required int hour,
    required int amount,
    required String description,
  }) async {
    await _walletRepository.recordTransaction(
      hour: hour,
      amount: amount,
      description: description,
    );
  }
}