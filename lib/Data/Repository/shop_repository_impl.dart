import '../../Domain/Model/shop_item.dart';
import '../../Domain/Repository/shop_repository.dart';
import '../Mapper/shop_item_mapper.dart';
import '../Service/shop_service.dart';

class ShopRepositoryImpl implements ShopRepository {
  ShopRepositoryImpl({required ShopService shopService})
      : _shopService = shopService;

  final ShopService _shopService;

  @override
  Future<List<ShopItem>> fetchCatalog() async {
    final rawItems = await _shopService.fetchCatalog();
    return rawItems.map(ShopItemMapper.fromMap).toList(growable: false);
  }

  @override
  Future<void> purchaseItem({
    required ShopItem item,
    required int quantity,
  }) async {
    await _shopService.purchase(item.id, quantity);
  }
}