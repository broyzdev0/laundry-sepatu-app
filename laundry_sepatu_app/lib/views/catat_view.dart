import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_colors.dart';
import '../services/supabase_service.dart';

class CatatView extends StatefulWidget {
  const CatatView({super.key});

  @override
  State<CatatView> createState() => _CatatViewState();
}

class _CatatViewState extends State<CatatView> {
  final SupabaseService _supabaseService = SupabaseService();

  String _jenisTransaksi = 'Masuk'; 
  final TextEditingController _nominalController = TextEditingController();
  final TextEditingController _keteranganController = TextEditingController();
  
  String _metodeCuci = 'Fast Clean'; 
  String _metodeBayar = 'Tunai'; 
  DateTime _tanggalDipilih = DateTime.now();

  bool _isLoading = false;
  Future<void> _simpanData({bool kirimWa = false}) async {
    final nominalStr = _nominalController.text.trim();
    final keterangan = _keteranganController.text.trim();

    if (nominalStr.isEmpty || keterangan.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal dan Keterangan tidak boleh kosong!'), backgroundColor: Colors.red),
      );
      return;
    }

    final double? jumlah = double.tryParse(nominalStr.replaceAll(RegExp(r'[^0-9]'), ''));
    if (jumlah == null || jumlah <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal angka tidak valid!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final futureTransaksi = _supabaseService.tambahTransaksi(
        jenis: _jenisTransaksi,
        jumlah: jumlah,
        keterangan: keterangan,
        kategori: _jenisTransaksi == 'Masuk' ? _metodeCuci : 'Operasional',
        metodeBayar: _metodeBayar,
        tanggal: _tanggalDipilih, 
      );

      Future<dynamic>? futureStatus;
      if (_jenisTransaksi == 'Masuk') {
        final parts = keterangan.split('-');
        final jenisSepatu = parts.isNotEmpty ? parts[0].trim() : keterangan;
        final namaCustomer = parts.length > 1 ? parts[1].trim() : 'Customer';

        futureStatus = Supabase.instance.client.from('sepatu_status').insert({
          'nama_customer': namaCustomer,
          'jenis_sepatu': jenisSepatu,
          'metode_cuci': _metodeCuci,
          'status': 'Masuk',
          'tanggal': _tanggalDipilih.toIso8601String(),
        });
      }

      if (futureStatus != null) {
        await Future.wait([futureTransaksi, futureStatus]).timeout(
          const Duration(seconds: 20),
          onTimeout: () => throw 'Koneksi lambat (Timeout). Silakan periksa jaringan internet.',
        );
      } else {
        await futureTransaksi.timeout(
          const Duration(seconds: 20),
          onTimeout: () => throw 'Koneksi lambat (Timeout). Silakan periksa jaringan internet.',
        );
      }

      if (!mounted) return;

      if (kirimWa && _jenisTransaksi == 'Masuk') {
        setState(() => _isLoading = false);
        _showWaDialog(keterangan, jumlah);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaksi & Status Sepatu berhasil dicatat!'), backgroundColor: Colors.green),
        );
        _resetForm();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e'), backgroundColor: Colors.red),
      );
    }
  }
  void _showWaDialog(String keterangan, double jumlah) {
    final TextEditingController waController = TextEditingController();
    final TextEditingController estimasiController = TextEditingController(text: '2 Hari (Selesai tepat waktu)');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Kirim Nota WhatsApp', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Masukkan nomor WhatsApp customer untuk mengirimkan nota digital.', style: TextStyle(fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 16),
              TextField(
                controller: waController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Nomor WhatsApp (Contoh: 0812345...)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  prefixIcon: const Icon(Icons.phone),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: estimasiController,
                decoration: InputDecoration(
                  labelText: 'Estimasi Selesai',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  prefixIcon: const Icon(Icons.timer_outlined),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _resetForm();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaksi tersimpan!')));
              },
              child: const Text('Lewati', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue),
              onPressed: () {
                String noWa = waController.text.trim();
                String estimasi = estimasiController.text.trim();

                if (noWa.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nomor WA wajib diisi!')));
                  return;
                }

                if (noWa.startsWith('0')) {
                  noWa = '62${noWa.substring(1)}';
                }

                Navigator.pop(context);
                _sendWhatsAppMessage(noWa, keterangan, jumlah, estimasi);
              },
              child: const Text('Kirim WhatsApp', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // Membuka WhatsApp dengan Pesan Nota Rapi
  Future<void> _sendWhatsAppMessage(String phone, String keterangan, double jumlah, String estimasi) async {
    final pesan = "Halo Kak! 👋\n\n"
        "Terima kasih telah mempercayakan perawatan sepatunya di *SoleCare*.\n\n"
        "📋 *NOTA TRANSAKSI*\n"
        "• Layanan/Item: $keterangan\n"
        "• Jenis Cuci: $_metodeCuci\n"
        "• Metode Bayar: $_metodeBayar\n"
        "• Total Harga: Rp ${jumlah.toInt()}\n"
        "• Estimasi Selesai: $estimasi\n\n"
        "Barang akan kami rawat dengan maksimal. Pesan ini dikirim otomatis via SoleCare Kas.";

    final Uri url = Uri.parse("https://wa.me/$phone?text=${Uri.encodeComponent(pesan)}");

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw 'Tidak dapat membuka WhatsApp';
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuka WhatsApp: $e'), backgroundColor: Colors.red),
      );
    } finally {
      _resetForm();
    }
  }

  void _resetForm() {
    _nominalController.clear();
    _keteranganController.clear();
    setState(() {
      _isLoading = false;
      _tanggalDipilih = DateTime.now();
    });
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _tanggalDipilih,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _tanggalDipilih = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Catat Transaksi', style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _jenisTransaksi == 'Masuk' ? AppColors.primaryBlue : Colors.grey.shade200,
                      foregroundColor: _jenisTransaksi == 'Masuk' ? Colors.white : AppColors.darkText,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () => setState(() => _jenisTransaksi = 'Masuk'),
                    child: const Text('Uang masuk', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _jenisTransaksi == 'Keluar' ? AppColors.dangerRed : Colors.grey.shade200,
                      foregroundColor: _jenisTransaksi == 'Keluar' ? Colors.white : AppColors.darkText,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () => setState(() => _jenisTransaksi = 'Keluar'),
                    child: const Text('Uang keluar', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            const Text('Nominal', style: TextStyle(fontSize: 12, color: AppColors.grayText, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: _nominalController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Contoh: 50000',
                prefixText: 'Rp ',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 16),

            const Text('Keterangan', style: TextStyle(fontSize: 12, color: AppColors.grayText, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: _keteranganController,
              decoration: InputDecoration(
                hintText: 'Contoh: Nike hitam - Angga',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 16),

            if (_jenisTransaksi == 'Masuk') ...[
              const Text('Metode cuci', style: TextStyle(fontSize: 12, color: AppColors.grayText, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Row(
                children: ['Fast Clean', 'Deep Clean'].map((metode) {
                  bool isSelected = _metodeCuci == metode;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: isSelected ? AppColors.primaryBlue : Colors.grey.shade300),
                          backgroundColor: isSelected ? AppColors.lightBlueBg : Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () => setState(() => _metodeCuci = metode),
                        child: Text(metode, style: TextStyle(color: isSelected ? AppColors.primaryBlue : AppColors.darkText)),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],

            const Text('Metode bayar', style: TextStyle(fontSize: 12, color: AppColors.grayText, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Row(
              children: ['Tunai', 'QRIS', 'Transfer'].map((metode) {
                bool isSelected = _metodeBayar == metode;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: isSelected ? AppColors.primaryBlue : Colors.grey.shade300),
                        backgroundColor: isSelected ? AppColors.lightBlueBg : Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => setState(() => _metodeBayar = metode),
                      child: Text(metode, style: TextStyle(color: isSelected ? AppColors.primaryBlue : AppColors.darkText)),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            const Text('Tanggal', style: TextStyle(fontSize: 12, color: AppColors.grayText, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${_tanggalDipilih.day} ${_namaBulan(_tanggalDipilih.month)} ${_tanggalDipilih.year}'),
                    const Icon(Icons.calendar_today, size: 18, color: AppColors.grayText),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _isLoading ? null : () => _simpanData(kirimWa: false),
                child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 12),

            if (_jenisTransaksi == 'Masuk')
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primaryBlue),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _isLoading ? null : () => _simpanData(kirimWa: true),
                  child: const Text('Simpan & kirim nota via WhatsApp', style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold)),
                ),
              ),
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