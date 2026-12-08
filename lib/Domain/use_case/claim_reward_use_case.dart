import '../Model/claimed_reward_data.dart';
import '../Model/shop_item.dart';
import '../Repository/assumed_contracts.dart' show AchievementTracker;
import '../Repository/expedition_repository.dart';
import '../Repository/game_clock_repository.dart';
import '../Repository/inventory_repository.dart';
import '../Repository/wallet_repository.dart';
import '../action_result.dart';
import '../shop_rules.dart';

class ClaimRewardUseCase {
  ClaimRewardUseCase({
    required this._expeditionRepository,
    required this._walletRepository,
    required this._inventoryRepository,
    required this._clockRepository,
    required this._achievementTracker,
  });

  static const String rewardNotFoundMessage = 'Hadiah tidak ditemukan';
  static const String claimFailedMessage = 'Gagal mengambil hadiah, coba lagi';
  static const String fullBagDescription = 'Hadiah (tas penuh)';

  static const Map<String, ShopItem> _rewardItemCatalog = {
    'biskuit': ShopItem(
      id: 'biskuit',
      name: 'Biskuit',
      price: 10,
      type: 'food',
      hungerEffect: 15,
    ),
    'ikan': ShopItem(
      id: 'ikan',
      name: 'Ikan Bakar',
      price: 25,
      type: 'food',
      hungerEffect: 35,
    ),
    'obat': ShopItem(
      id: 'obat',
      name: 'Obat',
      price: 40,
      type: 'medicine',
    ),
    'vitamin': ShopItem(
      id: 'vitamin',
      name: 'Vitamin',
      price: 35,
      type: 'supplement',
    ),
    'bola': ShopItem(
      id: 'bola',
      name: 'Bola',
      price: 30,
      type: 'toy',
    ),
  };

  final ExpeditionRepository _expeditionRepository;
  final WalletRepository _walletRepository;
  final InventoryRepository _inventoryRepository;
  final GameClockRepository _clockRepository;
  final AchievementTracker _achievementTracker;

  Future<ActionResult> call(String rewardId) async {
    final pending = _expeditionRepository.findPendingRewardById(rewardId);
    if (pending == null) {
      return ActionResult.rejected(rewardNotFoundMessage);
    }

    final ClaimedRewardData claimed;
    try {
      claimed = await _expeditionRepository.claimRewardFromServer(
        pending.destinationId,
      );
    } catch (_) {
      return ActionResult.rejected(claimFailedMessage);
    }

    final hour = _clockRepository.hour;
    final notices = <String>[];

    await _walletRepository.recordTransaction(
      hour: hour,
      amount: claimed.coins,
      description: 'Hadiah ekspedisi ${pending.destinationName}',
    );

    final itemId = claimed.itemId;
    if (itemId != null) {
      final shopItem = _rewardItemCatalog[itemId];
      if (shopItem != null) {
        final isBagFull =
            _inventoryRepository.totalItemCount >= ShopRules.maxInventoryCapacity ||
                !_inventoryRepository.canAddItem(shopItem, quantity: 1);

        if (isBagFull) {
          final compensationCoins = shopItem.price ~/ 2;
          await _walletRepository.recordTransaction(
            hour: hour,
            amount: compensationCoins,
            description: fullBagDescription,
          );
          notices.add(
            'Hadiah diklaim: +${claimed.coins} koin & +$compensationCoins koin (tas penuh)',
          );
        } else {
          await _inventoryRepository.addItem(shopItem, quantity: 1);
          notices.add(
            'Hadiah diklaim: +${claimed.coins} koin & 1 ${shopItem.name}',
          );
        }
      } else {
        notices.add('Hadiah diklaim: +${claimed.coins} koin');
      }
    } else {
      notices.add('Hadiah diklaim: +${claimed.coins} koin');
    }

    await _expeditionRepository.removePendingReward(
      pending.id,
      incrementClaimed: true,
    );

    await _achievementTracker.evaluate();

    return ActionResult.success(notices: notices);
  }
}
