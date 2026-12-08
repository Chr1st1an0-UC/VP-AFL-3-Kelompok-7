import '../Model/shop_item.dart';
import '../Repository/shop_repository.dart';

class FetchShopCatalogUseCase {
  FetchShopCatalogUseCase({required ShopRepository shopRepository})
      : _shopRepository = shopRepository;

  final ShopRepository _shopRepository;

  Future<List<ShopItem>> call() {
    return _shopRepository.fetchCatalog();
  }
}
