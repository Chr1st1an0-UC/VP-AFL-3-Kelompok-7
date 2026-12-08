import '../Model/inventory_item.dart';
import '../Repository/inventory_repository.dart';

class GetFeedableFoodItemsUseCase {
  GetFeedableFoodItemsUseCase({required InventoryRepository inventoryRepository})
      : _inventoryRepository = inventoryRepository;

  final InventoryRepository _inventoryRepository;

  Future<List<InventoryItem>> call() async {
    await _inventoryRepository.load();
    return _inventoryRepository.items
        .where((entry) => entry.item.isFood && entry.quantity > 0)
        .toList(growable: false);
  }
}
