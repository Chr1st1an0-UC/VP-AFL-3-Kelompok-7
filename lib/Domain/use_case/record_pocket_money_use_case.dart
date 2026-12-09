import '../Repository/wallet_repository.dart';

class RecordPocketMoneyUseCase {
  RecordPocketMoneyUseCase({required WalletRepository walletRepository})
      : _walletRepository = walletRepository;

  final WalletRepository _walletRepository;

  static const int defaultAmount = 20;
  static const String defaultDescription = 'Uang saku';

  Future<void> call({
    required int hour,
    int amount = defaultAmount,
    String description = defaultDescription,
  }) async {
    await _walletRepository.recordTransaction(
      hour: hour,
      amount: amount,
      description: description,
    );
  }
}