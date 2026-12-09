import '../Model/shop_item.dart';
import '../Repository/inventory_repository.dart';
import '../Repository/shop_repository.dart';
import '../Repository/wallet_repository.dart';
import '../shop_rules.dart';

class BuyItemUseCase {
  BuyItemUseCase({
    required ShopRepository shopRepository,
    required InventoryRepository inventoryRepository,
    required WalletRepository walletRepository,
  }) : _shopRepository = shopRepository,
       _inventoryRepository = inventoryRepository,
       _walletRepository = walletRepository;

  final ShopRepository _shopRepository;
  final InventoryRepository _inventoryRepository;
  final WalletRepository _walletRepository;

  Future<void> call({
    required ShopItem item,
    required int quantity,
    required int hour,
    int? day,
  }) async {
    if (quantity < 1 || quantity > 5) {
      throw StateError(ShopRules.invalidQuantityMessage);
    }

    await _inventoryRepository.load();
    await _walletRepository.load();

    if (item.isToy && (quantity > 1 || _inventoryRepository.hasBall)) {
      throw StateError(ShopRules.maxBallMessage);
    }

    final totalCost = item.price * quantity;
    if (_walletRepository.balance < totalCost) {
      throw StateError(ShopRules.insufficientCoinsMessage);
    }

    final inventoryError = _inventoryRepository.validateAddItem(
      item,
      quantity: quantity,
    );
    if (inventoryError != null) {
      throw StateError(inventoryError);
    }

    final effectiveDay = day ?? ShopRules.dayFromHour(hour);
    if (item.isMedicine) {
      final boughtToday = await _shopRepository.medicineCountForDay(
        effectiveDay,
      );
      if (boughtToday + quantity > ShopRules.maxDailyMedicinePurchases) {
        throw StateError(ShopRules.medicineOutOfStockMessage);
      }
    }

    await _shopRepository.purchaseItem(item: item, quantity: quantity);
    await _walletRepository.recordTransaction(
      hour: hour,
      amount: -totalCost,
      description: ShopRules.purchaseDescription(item.name, quantity),
    );
    await _inventoryRepository.addItem(item, quantity: quantity);

    if (item.isMedicine) {
      await _shopRepository.recordMedicinePurchase(
        day: effectiveDay,
        quantity: quantity,
      );
    }
  }
}
