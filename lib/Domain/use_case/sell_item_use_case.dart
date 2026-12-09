import '../Model/shop_item.dart';
import '../Repository/inventory_repository.dart';
import '../Repository/wallet_repository.dart';
import '../shop_rules.dart';

class SellItemUseCase {
  SellItemUseCase({
    required InventoryRepository inventoryRepository,
    required WalletRepository walletRepository,
  })  : _inventoryRepository = inventoryRepository,
        _walletRepository = walletRepository;

  final InventoryRepository _inventoryRepository;
  final WalletRepository _walletRepository;

  Future<int> call({
    required ShopItem item,
    required int hour,
    int quantity = 1,
  }) async {
    if (quantity <= 0) return 0;
    await _inventoryRepository.load();
    await _walletRepository.load();

    if (!_inventoryRepository.hasItem(item.id, minQuantity: quantity)) {
      throw StateError(ShopRules.outOfStockMessage);
    }

    final earnedCoins = ShopRules.sellPriceFor(
          itemId: item.id,
          purchasePrice: item.price,
        ) *
        quantity;

    await _inventoryRepository.consumeItem(item.id, quantity: quantity);
    await _walletRepository.recordTransaction(
      hour: hour,
      amount: earnedCoins,
      description: ShopRules.sellDescription(item.name),
    );
    return earnedCoins;
  }
}