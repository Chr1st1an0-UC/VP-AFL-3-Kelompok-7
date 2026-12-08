ADR-1: Kontrak Antar-Modul Melalui Abstract Repository dan Use-Case
Author: Revaline

.
.
.


Architecture Decision Record (ADR) — Modul B: Shop, Inventory, & Wallet (PiaraKu)
Author : Angelinn Gozal

Target Repositori / Branch: VP-PiaraKu-Kelompok7 (feature/module-b-domain-data, feature/wallet, feature/shop)


1. Konteks & Latar Belakang (Context)
Aplikasi virtual pet PiaraKu membutuhkan sistem ekonomi dan manajemen inventaris yang tangguh untuk mendukung siklus perawatan hewan peliharaan (memberi makan, merawat kesehatan dengan vitamin/obat, bermain dengan mainan, hingga mengelola koin dari uang saku, hadiah ekspedisi, dan jual-beli barang).

Berdasarkan SRS dan spesifikasi pengujian (TC & TW-07), arsitektur Modul B harus menjamin:

Integritas Transaksional & Konsistensi Saldo: Saldo koin harus selalu konsisten dengan rumus 100 + jumlah seluruh transaksi, tidak boleh berubah ketika permintaan ke ShopService gagal (failureRate: 1.0), dan terlindungi dari transaksi ganda akibat double-tap cepat (TC-11, TC-13, TC-23, TC-26).

Penegakan Aturan Domain Secara Ketat:

Kapasitas tas maksimal 10 item total (TC-12, TC-20).

Item mainan (Bola) dibatasi maksimal 1 unit di tas (TC-14).

Pembelian Obat dibatasi maksimal 2 unit per hari (TW-07), dan konsumsi Vitamin dibatasi 1 kali per hari (TC-16).

Penjualan item menghasilkan koin sesuai aturan harga jual (Ikan Bakar = +12, Biskuit = +5, dan item lain 50% dari harga beli) (TC-15).

Sinkronisasi Reaktif Lintas Layar & Persistensi: Perubahan koin maupun isi tas dari layar Shop harus langsung tercermin di layar Wallet, Pets (Feed), dan Expeditions tanpa perlu me-restart aplikasi (TC-24), serta tetap bertahan setelah aplikasi ditutup dan dibuka ulang (TC-25).


Keputusan Arsitektur (Architecture Decisions)
ADR-001: Pemisahan Tiga Layer (Data, Domain, Presentation) dengan Kontrak Repository Abstrak
Keputusan: Memisahkan kode Modul B ke dalam tiga lapisan tegas:

Domain Layer: Berisi entitas model (ShopItem, InventoryItem, WalletTransaction), aturan bisnis terpusat (ShopRules), kontrak abstrak (ShopRepository, InventoryRepository, WalletRepository), serta use case eksplisit (BuyItemUseCase, SellItemUseCase).

Data Layer: Berisi implementasi konkret repository (ShopRepositoryImpl, InventoryRepositoryImpl, WalletRepositoryImpl), mapper serialisasi (ShopItemMapper, InventoryItemMapper, WalletTransactionMapper), dan layanan eksternal/penyimpanan (ShopService, StorageService).

Presentation Layer: Berisi state holder (ShopViewModel, WalletViewModel) dan antarmuka pengguna (ShopScreen, WalletScreen).

Alasan: Memisahkan aturan validasi bisnis dari detail penyimpanan lokal maupun simulasi jaringan (latency dan failureRate pada ShopService), sehingga aturan TC dan TW-07 dapat diuji secara terisolasi maupun terintegrasi.

ADR-002: Ledger-Based Balance Calculation & Bounded History pada Wallet
Keputusan: Saldo koin di WalletRepositoryImpl tidak disimpan sebagai angka terpisah yang rentan tidak sinkron, melainkan dihitung secara deterministik dari saldo awal ditambah seluruh riwayat transaksi.Sementara itu, metode recentTransactions mengembalikan maksimal 20 transaksi terbaru dengan urutan newest-first.

Alasan: Memenuhi TC-23 secara matematis, mencegah ketidaksesuaian antara angka saldo dan daftar mutasi transaksi, serta memastikan riwayat panjang tetap ringan saat ditampilkan di WalletScreen.

ADR-003: Single Source of Truth Terpusat pada ShopRules
Keputusan: Seluruh konstanta batas kuota, rumus harga jual, format deskripsi transaksi, konversi waktu ke hari (dayFromHour), dan teks pesan error wajib ditempatkan dalam satu kelas statis ShopRules.

Alasan: Menghindari magic strings dan magic numbers yang tersebar di banyak file, serta menjamin keseragaman pesan validasi yang diuji langsung oleh skenario TC & TW-07 ("Tas penuh", "Bola maksimal 1", "Stok Obat habis", "Toko sedang sibuk, coba lagi", "Sudah minum vitamin hari ini", "Beli <Item> ×<Qty>", "Jual <Item>").

ADR-004: Validasi Pra-Eksekusi (Fail-Fast) & Atomisitas Transaksi Pembelian
Keputusan: Pada alur ShopRepositoryImpl.purchaseItem dan ShopViewModel.buyItem, validasi dilakukan secara berurutan sebelum memanggil ShopService.purchase:
- Cek kunci in-flight (_inFlight / _isSubmitting).Validasi batas harian Obat (TW-07: maksimal 2 per day).
- Validasi aturan inventaris (InventoryRepository.validateAddItem: cek "Bola maksimal 1" dan kapasitas "Tas penuh").
- Validasi kecukupan saldo koin (balance >= price * quantity).
- Eksekusi ShopService.purchase $\rightarrow$ catat transaksi WalletRepository.recordTransaction $\rightarrow$ tambahkan item InventoryRepository.addItem $\rightarrow$ perbarui log harian Obat.

Alasan:

Memenuhi TC-12 dan TC-14: penolakan dilakukan seketika tanpa memicu loading jaringan atau pemotongan saldo.

Memenuhi TC-13: jika ShopService.purchase melempar kegagalan, transaksi wallet dan penambahan inventaris belum pernah dieksekusi sehingga status tetap utuh (rollback-safe) dan error dikonversi menjadi "Toko sedang sibuk, coba lagi".

ADR-005: Pelacakan Kuota Harian Obat Berbasis day dengan Fallback hour ~/ 24 (TW-07)
Keputusan: Menambahkan pelacakan pembelian Obat per hari (maxDailyMedicinePurchases = 2) di ShopRepositoryImpl dan ShopViewModel dengan parameter opsional int? day. Jika day tidak diberikan secara eksplisit oleh pemanggil, sistem menurunkan nilai hari menggunakan ShopRules.dayFromHour(hour) (hour ~/ 24) dan menyimpannya ke StorageService (piaraku_medicine_daily_v1).

Alasan: Memenuhi TW-07 secara akurat baik ketika modul utama mengirimkan penanda hari (day) secara langsung maupun ketika hanya tersedia informasi jam (hour), sekaligus menjaga agar kuota harian Obat tidak ter-reset jika aplikasi ditutup dan dibuka kembali pada hari yang sama.

ADR-006: Pencegahan Race Condition & Double-Tap dengan In-Flight Guard
Keputusan: Menerapkan penjagaan status aktif (_inFlight pada tingkat repository dan _isSubmitting pada tingkat ViewModel) yang mengabaikan pemicuan aksi baru selama operasi asinkron pembelian atau penjualan sedang berlangsung, sekaligus menonaktifkan tombol aksi di ShopScreen saat isSubmitting == true.

Alasan: Memenuhi TC-26 (dan pencegahan klaim ganda pada TC-19) ketika pengguna menekan tombol beli/jual berulang kali dengan cepat selama jeda latency ShopService.


ADR-007: Sinkronisasi State Lintas Layar Menggunakan ChangeNotifier & Persistensi Lokal
Keputusan: Seluruh repository berbasis state (InventoryRepository, WalletRepository) dan ViewModel (ShopViewModel, WalletViewModel) memperluas ChangeNotifier. ShopViewModel dan WalletViewModel mendaftarkan listener ke repository terkait, sedangkan ShopScreen dan WalletScreen merender ulang UI melalui AnimatedBuilder. Setiap mutasi data langsung diserialisasikan ke JSON melalui StorageService.

Alasan:

Memenuhi TC-24: perubahan saldo dan item di Shop otomatis memperbarui WalletScreen serta layar lain yang mendengarkan InventoryRepository/WalletRepository tanpa perlu restart.

Memenuhi TC-25: seluruh riwayat transaksi, isi tas, dan batas harian tetap terjaga setelah aplikasi ditutup dan dibuka kembali.

ADR-008: Penyeragaman Kontrak Penamaan Kelas Utama & Isolasi Branch Git
Keputusan: Menetapkan penamaan kelas publik yang konsisten di seluruh lapisan (ShopRepository, InventoryRepository, WalletRepository, BuyItemUseCase, SellItemUseCase, ShopViewModel, WalletViewModel, ShopScreen, WalletScreen) dengan struktur satu kelas utama per file, serta memisahkan pengembangan ke dalam branch terstruktur (feature/module-b-domain-data, feature/wallet, feature/shop).

Alasan: Memudahkan integrasi antaranggota tim pada modul berbeda (Pets, Expeditions, Achievements) tanpa konflik penamaan kelas maupun konflik merge di repositori Git.

4. Konsekuensi & Trade-off (Consequences)Keuntungan (Positif)Konsistensi Data Tinggi: Perhitungan saldo berbasis riwayat transaksi dan validasi pra-eksekusi mencegah kondisi saldo minus atau barang bertambah saat jaringan gagal.Kesiapan Integrasi Modul Lain: Modul Pets (untuk Feed dan Vitamin), Expeditions (untuk hadiah koin/item), dan Achievements (untuk pencapaian Juragan saat saldo $\ge 300$) dapat langsung membaca atau memutasi state melalui InventoryRepository dan WalletRepository tanpa duplikasi logika.Kemudahan Pengujian: Ketergantungan pada kontrak abstrak (repository dan service) memungkinkan pengujian unit maupun widget test berjalan deterministik tanpa ketergantungan penyimpanan fisik.


Keterbatasan & Hal yang Perlu Diperhatikan (Negatif / Risiko)
Sinkronisasi Hari (day) Antar-Modul: Karena TW-07 mengizinkan day bersifat opsional (dengan fallback hour ~/ 24), modul pemanggil utama (game loop / time controller) sebaiknya selalu mengirimkan parameter day yang konsisten agar tidak terjadi perbedaan definisi pergantian hari.

Penyimpanan JSON Lokal: Penggunaan serialisasi JSON melalui StorageService sangat memadai untuk skala data game lokal (maxRecentTransactions = 20, kapasitas tas 10), namun seluruh daftar transaksi tetap disimpan di memori untuk menghitung total saldo sehingga perlu dijaga agar tidak terjadi penulisan berulang yang tidak perlu di luar mutasi transaksi.