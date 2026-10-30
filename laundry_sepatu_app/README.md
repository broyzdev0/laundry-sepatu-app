# 👟 SoleCare Kas - Aplikasi Manajemen Kas & Inventaris Laundry Sepatu

Aplikasi mobile berbasis **Flutter** yang dirancang khusus untuk membantu pelaku usaha kecil (UMKM) *laundry* sepatu dalam mengelola pencatatan keuangan harian, stok bahan/peralatan, status pengerjaan pesanan, serta rekapitulasi laporan secara praktis dan efisien.

Aplikasi ini menggunakan pendekatan **Offline-First (Local Storage)** sehingga data transaksi tersimpan aman langsung di perangkat pengguna tanpa memerlukan server pusat yang rumit.

---

## 🚀 Fitur Utama

* **Pencatatan Transaksi Kas (RF-01, RF-02):** Mencatat uang masuk dari jasa cuci sepatu (Tunai, QRIS, Transfer) dan uang keluar untuk operasional harian (sabun, pembersih, parfum, listrik).
* **Manajemen Status Pengerjaan (RF-04):** Memantau progres sepatu pelanggan dengan status yang jelas: *Masuk* 🟡, *Dicuci* 🔵, hingga *Selesai* 🟢.
* **Pengiriman Nota via WhatsApp (RF-06):** Mengirimkan ringkasan nota/bukti pembayaran secara instan ke nomor WhatsApp pelanggan menggunakan *Deep Link* (`url_launcher`).
* **Manajemen Stok & Inventaris (RF-03):** Mencatat persediaan bahan cuci dan peralatan dengan indikator peringatan jika stok menipis.
* **Laporan & Rekapitulasi Kas (RF-05):** Menampilkan rekapitulasi pemasukan, pengeluaran, serta sisa saldo kas bulanan.

---

## 🛠️ Tech Stack & Dependencies

* **Framework:** Flutter (Dart, SDK 3.41.9)
* **Local Database:** Hive / Isar (Penyimpanan lokal berkecepatan tinggi)
* **State Management:** Provider
* **Utilities:** 
  * `intl` (Format mata uang Rupiah & tanggal)
  * `url_launcher` (Integrasi WhatsApp Deep Link)
  * `uuid` (Generator ID unik transaksi)

---

## 📁 Struktur Folder Project

Struktur direktori dirancang bersih dan *lightweight* agar mudah dikembangkan:

```text
laundry_mobile/
├── android/         # Konfigurasi platform Android
├── ios/             # Konfigurasi platform iOS
├── lib/
│   ├── constants/   # Warna, ukuran, dan string global
│   ├── models/      # Model data (Order, Transaksi, Stok)
│   ├── services/    # Manajemen database lokal & helper
│   ├── views/       # Tampilan antarmuka (UI Screens)
│   ├── widgets/     # Komponen UI modular yang bisa dipakai ulang
│   └── main.dart    # Titik masuk aplikasi
├── test/            # Unit & Widget testing
├── pubspec.yaml     # Daftar dependencies project
└── README.md        # Dokumentasi project
