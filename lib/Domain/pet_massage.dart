/// Semua pesan penolakan modul A (Bahasa Indonesia, persis seperti di SRS).
class PetMessages {
  PetMessages._();

  static const onExpedition = 'Sedang berekspedisi';
  static const sick = 'Sedang sakit';
  static const tooTired = 'Terlalu lelah';
  static const notSleepy = 'Belum mengantuk';
  static const outOfStock = 'Barang habis';
  static const sickNeedMedicine = 'Sedang sakit, beri Obat dulu';
  static const notSick = 'Tidak sedang sakit';
  static const stillFull = 'Masih kenyang';
  static const vitaminDone = 'Sudah minum vitamin hari ini';
  static const maxPets = 'Maksimal 3 peliharaan';
  static const needTeen = 'Butuh peliharaan Remaja';
  static const notEnoughCoins = 'Koin tidak cukup';
  static const petNotFound = 'Peliharaan tidak ditemukan';
  static const invalidItem = 'Barang ini tidak bisa diberikan';
  static const invalidName = 'Nama harus 1-12 karakter';
  static const nameTaken = 'Nama sudah dipakai';

  static String ranAway(String name) => '$name kabur karena tidak dirawat';
}