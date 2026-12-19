# 👟 SoleCare Kas - Aplikasi Manajemen Kas & Inventaris Laundry Sepatu

Aplikasi mobile berbasis **Flutter** yang terhubung dengan **Supabase Cloud Database**, dirancang khusus untuk membantu pelaku usaha kecil (UMKM) *laundry* sepatu dalam mengelola pencatatan keuangan harian, status pengerjaan pesanan secara *real-time*, autentikasi staf/admin, serta rekapitulasi laporan secara praktis dan efisien.

---

## 🚀 Fitur Utama

* **Autentikasi Staf / Admin:** Sistem login berbasis akun aman menggunakan Supabase Auth untuk kasir dan pengelola.
* **Pencatatan Transaksi Kas & Sinkronisasi Status Sepatu:** Mencatat uang masuk dari jasa cuci sepatu (Tunai, QRIS, Transfer) yang otomatis memicu pembaruan ke tabel *Status Sepatu* (*Masuk*, *Dicuci*, *Selesai*).
* **Manajemen Status Pengerjaan (Real-time):** Memantau progres sepatu pelanggan lintas perangkat dengan tab status yang jelas (*Masuk* 🟡, *Dicuci* 🔵, hingga *Selesai* 🟢).
* **Pengiriman Nota via WhatsApp:** Mengirimkan ringkasan nota/bukti pembayaran secara instan ke nomor WhatsApp pelanggan menggunakan *Deep Link* (`url_launcher`).
* **Laporan & Rekapitulasi Kas:** Menampilkan rekapitulasi pemasukan, pengeluaran, serta sisa saldo kas bulanan secara *live* dari database pusat.

---

## 🛠️ Requirements & Spesifikasi Minimum

Sebelum memulai instalasi, pastikan sistem kamu memenuhi kriteria berikut:

* **Flutter SDK:** Version `>=3.41.0` (Channel `stable`)
* **Dart SDK:** Version `>=3.5.0 <4.0.0`
* **OS Target Device:** Android 5.0 (API Level 21) atau lebih baru (Didukung penuh izin Internet & Network State)
* **OS Development Environment:** Windows 10/11 (64-bit), macOS, atau Linux
* **IDE Recommended:** VS Code / Android Studio dengan ekstensi Flutter & Dart

---

## ⚙️ Panduan Penginstalan & Menjalankan Project

Ikuti langkah-langkah di bawah ini secara berurutan untuk menyiapkan dan menjalankan project di komputer lokalmu.

### Langkah 1: Clone Repository

Buka terminal pada direktori tempat kamu menyimpan project, lalu jalankan:

```bash
git clone https://github.com/broyzdev0/laundry-sepatu-app.git
cd laundry-sepatu-app
```

### Langkah 2: Install Dependencies

Unduh seluruh *packages* dan pustaka yang dibutuhkan oleh aplikasi:

```bash
flutter pub get
```

### Langkah 3: Konfigurasi Supabase & Izin Android

* Pastikan URL dan Anon Key Supabase sudah terkonfigurasi dengan benar di dalam file `main.dart`.
* Pastikan file **`AndroidManifest.xml`** di folder `android/app/src/main/` sudah memiliki izin akses internet (`INTERNET` dan `ACCESS_NETWORK_STATE`) agar aplikasi dapat terhubung ke server Supabase.

### Langkah 4: Jalankan Aplikasi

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

Jika kamu ingin menghasilkan file instalasi `.apk` yang siap dikirim dan diinstall di HP kasir/mitra lain yang terhubung ke Supabase yang sama:

```bash
flutter clean
flutter pub get
flutter build apk --release
```

Hasil file `.apk` dapat ditemukan pada path folder berikut:  
`build/app/outputs/flutter-apk/app-release.apk`

---

## 📁 Struktur Folder Project

Struktur direktori dirancang dengan arsitektur yang bersih, simpel, dan modular:

```text
laundry_mobile/
├── android/          # Konfigurasi platform Android & AndroidManifest.xml
├── ios/              # Konfigurasi platform iOS
├── lib/
│   ├── constants/    # Warna, ukuran, dan string global (AppColors, dll)
│   ├── models/       # Model data (Transaksi, Status Sepatu, dll)
│   ├── services/     # Layanan integrasi backend Supabase & WhatsApp launcher
│   ├── views/        # Tampilan UI utama (Login, Beranda, Catat, Status, dll)
│   ├── widgets/      # Komponen UI reusable (Card, Modal, Button)
│   └── main.dart     # Titik masuk utama & inisialisasi StreamBuilder Auth Supabase
├── test/             # Unit & Widget testing
├── pubspec.yaml      # Pengaturan dependencies project
└── README.md         # Dokumentasi project
```

---

## 📦 Package & Library Utama

* **[supabase_flutter](https://pub.dev/packages/supabase_flutter):** Backend-as-a-Service untuk manajemen database relasional, *real-time sync*, dan autentikasi pengguna.
* **[url_launcher](https://pub.dev/packages/url_launcher):** Integrasi WhatsApp Deep Link untuk pengiriman nota otomatis.
* **[intl](https://pub.dev/packages/intl):** Formatting mata uang Rupiah (`Rp`) dan tanggal.
* **[uuid](https://pub.dev/packages/uuid):** Generator ID unik untuk transaksi dan pesanan.

---

## 👥 Tim Pengembang (Project Abdimas)

Aplikasi ini dikembangkan sebagai bagian dari kegiatan pengabdian masyarakat program **S1 PJJ Informatika Universitas Telkom** (Kelas IF-48-03PJJ):

* **Irfan Afandi**  - *Ketua Tim / Koordinator Mitra*
* **Gibran Elmora** - *Anggota / UI/UX Designer, QA, Dokumentasi & Serah Terima*
* **Adryan** - *Anggota / QA, Dokumentasi, Laporan & Serah Terima*
* **Angga Nur Gunawan** - *Anggota / Full Stack Mobile Developer

---

## 📄 License
Project ini dilisensikan di bawah [MIT License](LICENSE) untuk mendukung digitalisasi UMKM Indonesia.
