import '../Repository/inventory_repository.dart';

class ConsumeInventoryItemUseCase {
  ConsumeInventoryItemUseCase({required InventoryRepository inventoryRepository})
      : _inventoryRepository = inventoryRepository;

  final InventoryRepository _inventoryRepository;

  Future<void> call(
    String itemId, {
    int quantity = 1,
    int? day,
  }) {
    return _inventoryRepository.consumeItem(
      itemId,
      quantity: quantity,
      day: day,
    );
  }
}