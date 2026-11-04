import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_colors.dart';
import '../services/supabase_service.dart';

class CatatView extends StatefulWidget {
  const CatatView({super.key});

  @override
  State<CatatView> createState() => _CatatViewState();
}

class _CatatViewState extends State<CatatView> {
  final SupabaseService _supabaseService = SupabaseService();
  final TextEditingController _nominalController = TextEditingController();
  final TextEditingController _keteranganController = TextEditingController();
  final TextEditingController _jumlahBarangController = TextEditingController(text: '1'); // Controller jumlah barang keluar

  int _selectedTab = 0; // 0: Uang masuk, 1: Uang keluar
  String _metodeCuci = 'Fast Clean';
  String _metodeBayar = 'Tunai'; // Default Tunai agar aman untuk semua
  bool _isLoading = false;
  
  // Variabel untuk menyimpan tanggal yang dipilih (default hari ini)
  DateTime _selectedDate = DateTime.now();

  // Fungsi untuk memunculkan dialog Kalender
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _simpanData({bool kirimWa = false}) async {
    if (_nominalController.text.isEmpty || _keteranganController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal dan keterangan harus diisi!')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Membersihkan format titik (misal "5.000" menjadi "5000")
      String cleanNominal = _nominalController.text.replaceAll('.', '').replaceAll(',', '');
      double jumlah = double.parse(cleanNominal);
      String jenis = _selectedTab == 0 ? 'Masuk' : 'Keluar';

      String finalKeterangan = _keteranganController.text;
      if (_selectedTab == 1) {
        int jml = int.tryParse(_jumlahBarangController.text) ?? 1;
        finalKeterangan = "${_keteranganController.text} ($jml unit)";
      }

      // 1. Simpan Transaksi Keuangan ke Supabase (Berlaku untuk Masuk & Keluar dengan Metode Bayar)
      await _supabaseService.tambahTransaksi(
        jenis: jenis,
        kategori: _selectedTab == 0 ? _metodeCuci : 'Operasional',
        jumlah: jumlah,
        metodeBayar: _metodeBayar,
        keterangan: finalKeterangan,
        tanggal: DateTime.now(),
      );

      // 2. JIKA UANG KELUAR: Otomatis tambah stok alat berdasarkan input jumlah barang
      if (_selectedTab == 1) {
        int jmlTambah = int.tryParse(_jumlahBarangController.text) ?? 1;
        await _supabaseService.tambahStokAlat(_keteranganController.text, jmlTambah);
      }

      if (kirimWa && _selectedTab == 0) {
        final whatsappUrl = Uri.parse(
          "https://wa.me/?text=Halo,%20terima%20kasih%20telah%20mencuci%20sepatu%20di%20Clean%20%26%20Care.%0ANota:%20${_keteranganController.text}%0ANominal:%20Rp%20${_nominalController.text}",
        );
        if (await canLaunchUrl(whatsappUrl)) {
          await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi & Pembaruan Stok Berhasil!')),
      );

      _nominalController.clear();
      _keteranganController.clear();
      _jumlahBarangController.text = '1';
      setState(() {
        _selectedDate = DateTime.now();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    String formattedDate = "${_selectedDate.day} ${_namaBulan(_selectedDate.month)} ${_selectedDate.year}";

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catat transaksi', style: TextStyle(color: AppColors.darkText, fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pilihan Tab Uang Masuk / Keluar
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _selectedTab == 0 ? AppColors.lightBlueBg : Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text('Uang masuk', style: TextStyle(color: _selectedTab == 0 ? AppColors.primaryBlue : AppColors.grayText, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _selectedTab == 1 ? AppColors.lightBlueBg : Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text('Uang keluar', style: TextStyle(color: _selectedTab == 1 ? AppColors.primaryBlue : AppColors.grayText, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Input Nominal
            const Text('Nominal', style: TextStyle(fontSize: 12, color: AppColors.grayText)),
            const SizedBox(height: 6),
            TextField(
              controller: _nominalController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Rp 25.000',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              ),
            ),
            const SizedBox(height: 16),
            
            // Input Keterangan
            const Text('Keterangan', style: TextStyle(fontSize: 12, color: AppColors.grayText)),
            const SizedBox(height: 6),
            TextField(
              controller: _keteranganController,
              decoration: InputDecoration(
                hintText: _selectedTab == 0 ? 'Sneakers Hitam - Panjul' : 'Beli Sabun Pembersih',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              ),
            ),
            const SizedBox(height: 16),

            // Form khusus Uang Keluar (Input Jumlah Barang yang dibeli agar stok bertambah akurat)
            if (_selectedTab == 1) ...[
              const Text('Jumlah Barang Dibeli (Opsional untuk stok)', style: TextStyle(fontSize: 12, color: AppColors.grayText)),
              const SizedBox(height: 6),
              TextField(
                controller: _jumlahBarangController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: '1',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Form khusus Uang Masuk (Metode cuci)
            if (_selectedTab == 0) ...[
              const Text('Metode cuci', style: TextStyle(fontSize: 12, color: AppColors.grayText)),
              const SizedBox(height: 6),
              Row(
                children: ['Fast Clean', 'Deep Clean'].map((method) {
                  bool isSelected = _metodeCuci == method;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: OutlinedButton(
                        onPressed: () => setState(() => _metodeCuci = method),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: isSelected ? AppColors.primaryBlue : Colors.grey[300]!),
                          backgroundColor: isSelected ? AppColors.lightBlueBg : Colors.white,
                        ),
                        child: Text(method, style: TextStyle(color: isSelected ? AppColors.primaryBlue : AppColors.grayText)),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],

            // Metode Bayar (Sekarang tampil untuk Uang Masuk maupun Uang Keluar)
            const Text('Metode bayar', style: TextStyle(fontSize: 12, color: AppColors.grayText)),
            const SizedBox(height: 6),
            Row(
              children: ['Tunai', 'QRIS', 'Transfer'].map((pay) {
                bool isSelected = _metodeBayar == pay;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: OutlinedButton(
                      onPressed: () => setState(() => _metodeBayar = pay),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: isSelected ? AppColors.primaryBlue : Colors.grey[300]!),
                        backgroundColor: isSelected ? AppColors.lightBlueBg : Colors.white,
                      ),
                      child: Text(pay, style: TextStyle(color: isSelected ? AppColors.primaryBlue : AppColors.grayText)),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Bagian Tanggal
            const Text('Tanggal', style: TextStyle(fontSize: 12, color: AppColors.grayText)),
            const SizedBox(height: 6),
            InkWell(
              onTap: () => _selectDate(context),
              child: InputDecorator(
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  suffixIcon: const Icon(Icons.calendar_today, size: 18),
                ),
                child: Text(formattedDate, style: const TextStyle(fontSize: 14, color: AppColors.darkText)),
              ),
            ),
            const SizedBox(height: 24),

            // Tombol Aksi Simpan
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : () => _simpanData(kirimWa: false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            
            // Tombol WhatsApp khusus Uang Masuk
            if (_selectedTab == 0) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _isLoading ? null : () => _simpanData(kirimWa: true),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primaryBlue),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Simpan & kirim nota via WhatsApp', style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _namaBulan(int bulan) {
    const listBulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return listBulan[bulan - 1];
  }
}