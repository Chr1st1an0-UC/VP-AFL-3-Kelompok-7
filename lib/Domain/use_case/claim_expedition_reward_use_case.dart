import '../Model/shop_item.dart';
import '../Repository/inventory_repository.dart';
import '../Repository/wallet_repository.dart';
import '../shop_rules.dart';

class ClaimExpeditionRewardUseCase {
  ClaimExpeditionRewardUseCase({
    required InventoryRepository inventoryRepository,
    required WalletRepository walletRepository,
  })  : _inventoryRepository = inventoryRepository,
        _walletRepository = walletRepository;

  static const String rewardTransactionDescription =
      'Hadiah ekspedisi Taman Kota';
  static const String fullBagTransactionDescription = 'Hadiah (tas penuh)';

  final InventoryRepository _inventoryRepository;
  final WalletRepository _walletRepository;

  Future<void> call({
    required int hour,
    required int coins,
    ShopItem? rewardItem,
    int itemQuantity = 1,
  }) async {
    await _inventoryRepository.load();
    await _walletRepository.load();

    var totalCoins = coins;
    var description = rewardTransactionDescription;

    if (rewardItem != null && itemQuantity > 0) {
      final validationError = _inventoryRepository.validateAddItem(
        rewardItem,
        quantity: itemQuantity,
      );
      if (validationError == null) {
        await _inventoryRepository.addItem(rewardItem, quantity: itemQuantity);
      } else if (validationError == ShopRules.bagFullMessage &&
          rewardItem.id == 'biskuit') {
        totalCoins += ShopRules.fullInventoryRewardCoins * itemQuantity;
        description = fullBagTransactionDescription;
      } else {
        throw StateError(validationError);
      }
    }

    if (totalCoins != 0) {
      await _walletRepository.recordTransaction(
        hour: hour,
        amount: totalCoins,
        description: description,
      );
    }
  }
}