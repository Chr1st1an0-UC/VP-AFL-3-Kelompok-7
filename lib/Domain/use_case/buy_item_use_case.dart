import '../Model/shop_item.dart';
import '../Repository/shop_repository.dart';

class BuyItemUseCase {
  BuyItemUseCase({required ShopRepository shopRepository})
      : _shopRepository = shopRepository;

  final ShopRepository _shopRepository;

  Future<void> call({
    required ShopItem item,
    required int quantity,
    required int hour,
    int? day,
  }) {
    return _shopRepository.purchaseItem(
      item: item,
      quantity: quantity,
      hour: hour,
      day: day,
    );
  }
}