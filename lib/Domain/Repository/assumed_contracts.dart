import 'package:flutter/foundation.dart';

import '../pet.dart';

/// Milik Modul B.
abstract class InventoryRepository implements Listenable {
  /// itemId -> jumlah.
  Map<String, int> get items;

  int countOf(String itemId);

  /// Mengurangi item. false jika stok tidak cukup.
  Future<bool> removeItem(String itemId, {int quantity = 1});
}

/// Milik Modul B.
abstract class WalletRepository implements Listenable {
  int get balance;

  /// Mencatat transaksi (amount +/-). false jika saldo akan negatif (FR-TKO-07).
  Future<bool> recordTransaction({
    required int hour,
    required int amount,
    required String description,
  });
}

/// Milik Modul C.
abstract class ExpeditionRepository implements Listenable {
  bool isOnExpedition(String petId);

  /// Jam selesai ekspedisi pet, atau null jika tidak sedang ekspedisi.
  int? endHourOf(String petId);

  /// Menandai ekspedisi yang end hour-nya sudah tercapai (FR-EKS-04).
  Future<void> markFinished(int hour);
}

/// Milik Modul C.
abstract class AchievementTracker {
  /// Evaluasi semua achievement.
  Future<void> evaluate();

  /// Dipanggil setelah Feed sukses (Sahabat Pertama, Dokter Hewan).
  Future<void> onPetFed({
    required Pet before,
    required Pet after,
    required String itemId,
  });
}