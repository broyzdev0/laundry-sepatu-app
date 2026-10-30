# 👟 SoleCare Kas - Aplikasi Manajemen Kas & Inventaris Laundry Sepatu

Aplikasi mobile berbasis **Flutter** yang dirancang khusus untuk membantu pelaku usaha kecil (UMKM) *laundry* sepatu dalam mengelola pencatatan keuangan harian, stok bahan/peralatan, status pengerjaan pesanan, serta rekapitulasi laporan secara praktis dan efisien.

Aplikasi ini menggunakan pendekatan **Offline-First (Local Storage)** sehingga data transaksi tersimpan aman langsung di perangkat pengguna tanpa memerlukan server pusat.

---

## 🚀 Fitur Utama

* **Pencatatan Transaksi Kas (RF-01, RF-02):** Mencatat uang masuk dari jasa cuci sepatu (Tunai, QRIS, Transfer) dan uang keluar untuk operasional harian (sabun, pembersih, parfum, listrik).
* **Manajemen Status Pengerjaan (RF-04):** Memantau progres sepatu pelanggan dengan status yang jelas: *Masuk* 🟡, *Dicuci* 🔵, hingga *Selesai* 🟢.
* **Pengiriman Nota via WhatsApp (RF-06):** Mengirimkan ringkasan nota/bukti pembayaran secara instan ke nomor WhatsApp pelanggan menggunakan *Deep Link* (`url_launcher`).
* **Manajemen Stok & Inventaris (RF-03):** Mencatat persediaan bahan cuci dan peralatan dengan indikator peringatan jika stok menipis.
* **Laporan & Rekapitulasi Kas (RF-05):** Menampilkan rekapitulasi pemasukan, pengeluaran, serta sisa saldo kas bulanan.

---

## 🛠️ Requirements & Spesifikasi Minimum

Sebelum memulai instalasi, pastikan sistem kamu memenuhi kriteria berikut:

* **Flutter SDK:** Version `>=3.41.0` (Channel `stable`)
* **Dart SDK:** Version `>=3.5.0 <4.0.0`
* **OS Target Device:** Android 5.0 (API Level 21) atau lebih baru
* **OS Development Environment:** Windows 10/11 (64-bit), macOS, atau Linux
* **IDE Recommended:** VS Code / Android Studio dengan ekstensi Flutter & Dart

---

## ⚙️ Panduan Penginstalan & Menjalankan Project

Ikuti langkah-langkah di bawah ini secara berurutan untuk menyiapkan dan menjalankan project di komputer lokalmu.

### Langkah 1: Persiapan Flutter SDK (Windows)

Jika kamu **belum menginstall Flutter**, kamu bisa menginstallnya dengan mudah via **Chocolatey** di PowerShell (Run as Administrator):

```powershell
choco install flutter
```

Atau unduh SDK Flutter secara manual melalui [Dokumentasi Resmi Flutter](https://docs.flutter.dev/get-started/install).

### Langkah 2: Verifikasi Environment & Lisensi Android

Buka terminal baru (PowerShell / Command Prompt) dan jalankan:

```bash
flutter doctor
```

Jika ada peringatan lisensi Android yang belum disetujui, jalankan perintah ini dan ketik `y` untuk semua persetujuan:

```bash
flutter doctor --android-licenses
```

### Langkah 3: Clone Repository

Buka terminal pada direktori tempat kamu menyimpan project (misal `D:\project`), lalu jalankan:

```bash
git clone https://github.com/broyzdev0/laundry-sepatu-app.git
cd laundry-sepatu-app
```

### Langkah 4: Install Dependencies

Unduh seluruh *packages* yang dibutuhkan oleh aplikasi:

```bash
flutter pub get
```

### Langkah 5: Generate Database Adapter (Hive)

Karena aplikasi ini menggunakan **Hive** untuk database lokal (*offline-first*), jalankan *code generator* berikut:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Langkah 6: Jalankan Aplikasi

1. Hubungkan HP Android fisik via kabel USB (Pastikan **USB Debugging** aktif) atau jalankan **Android Emulator**.
2. Cek apakah perangkat sudah terdeteksi:
   ```bash
   flutter devices
   ```
3. Jalankan aplikasi:
   ```bash
   flutter run
   ```

---

## 🚀 Cara Build Installer APK Android

Jika kamu ingin menghasilkan file instalasi `.apk` yang siap dikirim dan diinstall di HP kasir/mitra:

```bash
flutter build apk --release
```

Hasil file `.apk` dapat ditemukan pada path folder berikut:  
`build/app/outputs/flutter-apk/app-release.apk`

---

## 📁 Struktur Folder Project

Struktur direktori dirancang dengan arsitektur yang bersih, simpel, dan modular:

```text
laundry_mobile/
├── android/         # Konfigurasi platform Android
├── ios/             # Konfigurasi platform iOS
├── lib/
│   ├── constants/   # Warna, ukuran, dan string global
│   ├── models/      # Model data (Order, Transaksi, Stok)
│   ├── services/    # Manajemen database lokal (Hive) & WhatsApp launcher
│   ├── views/       # Tampilan UI utama (Kas, Status, Stok, Laporan)
│   ├── widgets/     # Komponen UI reusable (Card, Modal, Button)
│   └── main.dart    # Titik masuk utama aplikasi
├── test/            # Unit & Widget testing
├── pubspec.yaml     # Pengaturan dependencies project
└── README.md        # Dokumentasi project
```

---

## 📦 Package & Library Utama

* **[provider](https://pub.dev/packages/provider):** State management ringkas dan efisien.
* **[hive](https://pub.dev/packages/hive) & [hive_flutter](https://pub.dev/packages/hive_flutter):** Database NoSQL lokal super cepat tanpa backend server.
* **[url_launcher](https://pub.dev/packages/url_launcher):** Integrasi WhatsApp Deep Link untuk pengiriman nota otomatis.
* **[intl](https://pub.dev/packages/intl):** Formatting mata uang Rupiah (`Rp`) dan tanggal.
* **[uuid](https://pub.dev/packages/uuid):** Generator ID unik untuk transaksi dan resi pesanan.

---

## 👥 Tim Pengembang (Project Abdimas)

Aplikasi ini dikembangkan sebagai bagian dari kegiatan pengabdian masyarakat program **S1 PJJ Informatika Universitas Telkom** (Kelas IF-48-03PJJ):

* **Irfan Afandi** (103042400057) - *Ketua / Backend & Data Logic*
* **Gibran Elmora** - *Quality Assurance (QA) & Tester*
* **Adryan** - *Integration & Build Developer*
* **Angga Nur Gunawan** - *Frontend Developer (Flutter UI/UX)*

---

## 📄 License
Project ini dilisensikan di bawah [MIT License](LICENSE) untuk mendukung digitalisasi UMKM Indonesia.
