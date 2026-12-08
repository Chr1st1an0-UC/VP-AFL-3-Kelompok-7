import '../Repository/wallet_repository.dart';
import '../shop_rules.dart';

class RecordFullInventoryRewardUseCase {
  RecordFullInventoryRewardUseCase({required WalletRepository walletRepository})
      : _walletRepository = walletRepository;

  final WalletRepository _walletRepository;

  static const String defaultDescription = 'Hadiah (tas penuh)';

  Future<void> call({
    required int hour,
    int amount = ShopRules.fullInventoryRewardCoins,
    String description = defaultDescription,
  }) async {
    await _walletRepository.recordTransaction(
      hour: hour,
      amount: amount,
      description: description,
    );
  }
}