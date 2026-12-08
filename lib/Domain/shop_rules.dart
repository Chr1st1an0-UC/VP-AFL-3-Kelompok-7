abstract final class ShopRules {
  static const int initialCoins = 100;
  static const int initialBiscuitCount = 2;
  static const int maxInventoryCapacity = 10;
  static const int maxToyQuantity = 1;
  static const int maxDailyMedicinePurchases = 2;
  static const int maxRecentTransactions = 20;
  static const int fullInventoryRewardCoins = 5;
  static const int maxDailyVitamins = 1;

  static const String bagFullMessage = 'Tas penuh';
  static const String shopBusyMessage = 'Toko sedang sibuk, coba lagi';
  static const String maxBallMessage = 'Bola maksimal 1';
  static const String medicineOutOfStockMessage = 'Stok Obat habis';
  static const String outOfStockMessage = 'Barang habis';
  static const String vitaminAlreadyGivenMessage = 'Sudah minum vitamin hari ini';
  static const String insufficientCoinsMessage = 'Koin tidak cukup';

  static int dayFromHour(int hour) {
    if (hour <= 0) return 0;
    return hour ~/ 24;
  }

  static int sellPriceFor({
    required String itemId,
    required int purchasePrice,
  }) {
    if (itemId == 'ikan') return 12;
    if (itemId == 'biskuit') return 5;
    return (purchasePrice * 0.5).floor();
  }

  static String purchaseDescription(String itemName, int quantity) {
    return 'Beli $itemName ×$quantity';
  }

  static String sellDescription(String itemName) {
    return 'Jual $itemName';
  }
}