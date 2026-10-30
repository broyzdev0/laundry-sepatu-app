👟 SoleCare Kas - Aplikasi Manajemen Kas & Inventaris Laundry Sepatu

Aplikasi mobile berbasis Flutter yang dirancang khusus untuk membantu mitra usaha laundry sepatu dalam mengelola pencatatan transaksi kas, inventaris stok bahan/peralatan, status pengerjaan cuci sepatu pelanggan, serta pengiriman nota digital via WhatsApp.

Aplikasi ini dikembangkan dengan pendekatan Offline-First, di mana seluruh data disimpan secara aman langsung di local storage perangkat HP tanpa memerlukan server/backend berbayar.

📋 Requirement & Versi Minimum

Sebelum menjalankan project ini, pastikan perangkat lokal kamu memenuhi spesifikasi berikut:

Flutter SDK: >=3.41.0 (Channel stable)

Dart SDK: >=3.5.0 <4.0.0

OS Target: Android (API 21 / Android 5.0 Lollipop atau lebih baru) & iOS 12+

Environment: Windows 10/11, macOS, atau Linux

IDE Recommended: VS Code / Android Studio

🛠️ Panduan Instalasi Environment (Windows)

Jika kamu belum memiliki Flutter SDK di perangkatmu, kamu bisa menginstallnya dengan mudah menggunakan Chocolatey di terminal Windows.

1. Install Flutter via Chocolatey

Buka PowerShell sebagai Administrator (klik kanan PowerShell -> Run as Administrator), lalu jalankan perintah:

choco install flutter


2. Verifikasi Instalasi & Lisensi Android

Setelah instalasi selesai, buka terminal baru dan jalankan verifikasi sistem:

flutter doctor


Jika terdapat peringatan lisensi Android, selesaikan dengan perintah:

flutter doctor --android-licenses


(Tekan y pada setiap pertanyaan persetujuan lisensi yang muncul).

📁 Struktur Folder Project (Clean & Simple)

Aplikasi ini menggunakan struktur direktori yang praktis dan developer-friendly untuk mempercepat proses pengembangan modul:

lib/
├── constants/       # Konstanta warna (Theme), typography, dan spacing
├── models/          # Model data (order_model.dart, stock_model.dart, transaction_model.dart)
├── services/        # Logika local database (Hive) & integrasi WhatsApp Deep Link
├── views/           # Halaman UI utama:
│   ├── kas/         # Modul Kas (Pemasukan, Pengeluaran, Saldo)
│   ├── status/      # Modul Status Pengerjaan Sepatu Pelanggan & Nota WA
│   ├── stok/        # Modul Inventaris Bahan & Peralatan Cuci
│   └── laporan/     # Modul Rekapitulasi Kas & Ekspor Excel
├── widgets/         # Komponen UI terpisah yang reusable (Card, Custom Input, Badge)
└── main.dart        # Entrypoint utama aplikasi


⚙️ Cara Menjalankan Project (Local Development)

Ikuti langkah-langkah berikut untuk menjalankan project di perangkat lokal:

1. Clone Repository

git clone https://github.com/broyzdev0/laundry-sepatu-app.git
cd laundry-sepatu-app


2. Install Dependencies

Jalankan perintah ini untuk mengunduh semua package yang terdaftar di pubspec.yaml:

flutter pub get


3. Generate Hive Adapters (Local Database)

Karena aplikasi menggunakan Hive untuk local storage, jalankan build_runner untuk meng-generate adapter data secara otomatis:

flutter pub run build_runner build --delete-conflicting-outputs


4. Jalankan Aplikasi

Pastikan emulator atau HP Android fisik kamu sudah terhubung (USB Debugging Aktif), lalu jalankan:

flutter run


📦 Package & Dependencies Utama

provider (^6.1.2): State management sederhana dan efisien.

hive & hive_flutter (^2.2.3): Database NoSQL lokal berkecepatan tinggi tanpa backend.

url_launcher (^6.3.1): Integrasi WhatsApp Deep Link untuk pengiriman nota digital instan.

intl (^0.19.0): Formatting mata uang Rupiah (Rp) dan tanggal transaksi.

excel (^4.0.3): Memunculkan dan mengekspor laporan keuangan ke format .xlsx.

uuid (^4.4.0): Generasi ID resi unik otomatis (misal: SHOE-20261030-01).

🚀 Cara Build Aplikasi (APK Android)

Untuk menghasilkan file installer .apk yang siap di-install ke HP mitra/kasir:

flutter build apk --release


File APK hasil build dapat ditemukan di direktori:
build/app/outputs/flutter-apk/app-release.apk

👥 Tim Pengembang (Kelompok Abdimas)

Irfan Afandi (103042400057) - Ketua / Backend & Data Logic

Gibran Elmora - Quality Assurance (QA) & Tester

Adryan - Integration & Build Developer

Angga - Frontend Developer (Flutter UI/UX)