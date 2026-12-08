import '../Model/shop_item.dart';
import '../Repository/shop_repository.dart';

class SellItemUseCase {
  SellItemUseCase({required ShopRepository shopRepository})
      : _shopRepository = shopRepository;

  final ShopRepository _shopRepository;

  Future<int> call({
    required ShopItem item,
    required int hour,
    int quantity = 1,
  }) {
    return _shopRepository.sellItem(
      target: InventoryItemSellTarget(item: item, quantity: quantity),
      hour: hour,
    );
  }
}