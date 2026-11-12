import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:laundry_sepatu_app/services/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_colors.dart';
import '../services/supabase_service.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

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
  final TextEditingController _waController = TextEditingController();
  
  String _metodeCuci = 'Fast Clean'; 
  String _metodeBayar = 'Tunai'; 
  DateTime _tanggalDipilih = DateTime.now();

  bool _isLoading = false;

  // --- FUNGSI PEMBERSIH NOMOR AMAN (Lokal & Internasional seperti +63, +60, dll) ---
  String _formatNomorGlobal(String rawNumber) {
    String trimmed = rawNumber.trim();
    if (trimmed.isEmpty) return '';

    // Jika user mengetik dengan awalan tanda '+' (misal +63 912...)
    if (trimmed.startsWith('+')) {
      // Hanya hapus semua simbol non-angka, biarkan kode negara aslinya utuh
      return trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    }

    // Hapus semua simbol non-angka untuk nomor lokal
    String cleaned = trimmed.replaceAll(RegExp(r'[^0-9]'), '');

    // Jika diawali angka '0', ubah jadi '62' (Standar Indonesia)
    if (cleaned.startsWith('0')) {
      return '62${cleaned.substring(1)}';
    } 
    // Jika lupa nulis angka 0 tapi langsung '8' (misal 81234567890)
    else if (cleaned.startsWith('8')) {
      return '62$cleaned';
    }

    // Jika sudah terlanjur menulis kode negara tanpa plus (misal 63912...)
    return cleaned;
  }

  Future<void> _prosesKirimWa(String noWa, String keterangan, double jumlah, String estimasiHari) async {
    // Format nominal agar rapi dengan titik ribuan
    final formatter = NumberFormat('#,###', 'id_ID');
    String formattedNomor = formatter.format(jumlah).replaceAll(',', '.');

    // Pisahkan jenis sepatu dan nama customer dari keterangan (misal: "Nike Air Jordan - Budi")
    final parts = keterangan.split('-');
    final jenisSepatu = parts.isNotEmpty ? parts[0].trim() : keterangan;
    final namaCustomer = parts.length > 1 ? parts[1].trim() : 'Pelanggan';

    // Rangkaian Pesan Nota WhatsApp
    String pesan = '''Halo Kak *$namaCustomer* 👋,
Terima kasih telah mempercayakan perawatan sepatu Anda di *SoleCare*! 🧼✨

Berikut adalah detail transaksi cucian Anda:
• *Sepatu:* $jenisSepatu
• *Metode:* $_metodeCuci
• *Estimasi Selesai:* $estimasiHari Hari
• *Total Biaya:* Rp $formattedNomor
• *Status:* 📥 Dalam Pengerjaan (Masuk)

Kami akan mengabari Kakak kembali jika sepatu sudah selesai dicuci dan siap diambil/dikirim. Jika ada pertanyaan, silakan balas pesan ini ya Kak. 🙏''';

    try {
      // Endpoint WA Gateway
      final url = Uri.parse('https://api.fonnte.com/send');
      
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Masukan Api Gateway', 
        },
        body: {
          'target': noWa,
          'message': pesan,
          'countryCode': '62', 
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nota WhatsApp berhasil dikirim otomatis!'), 
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal kirim WA via API: ${response.body}'), 
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error koneksi API WA: $e'), 
          backgroundColor: Colors.red,
        ),
      );
    }
  }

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

        String noWa = _formatNomorGlobal(_waController.text);

        futureStatus = Supabase.instance.client.from('sepatu_status').insert({
          'nama_customer': namaCustomer,
          'jenis_sepatu': jenisSepatu,
          'metode_cuci': _metodeCuci,
          'status': 'Masuk',
          'tanggal': _tanggalDipilih.toIso8601String(),
          'whatsapp': noWa,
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
        String noWaTersimpan = _formatNomorGlobal(_waController.text);
        _showWaDialog(keterangan, jumlah, noWaTersimpan); 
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

 void _showWaDialog(String keterangan, double jumlah, String initialNoWa) {
    final TextEditingController dialogWaController = TextEditingController(text: initialNoWa);
    final TextEditingController estimasiController = TextEditingController(text: '3'); 

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Kirim Nota WhatsApp', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Nomor WhatsApp Customer:', style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 6),
              TextField(
                controller: dialogWaController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.phone_android, size: 18),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Estimasi Selesai (Hari):', style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 6),
              TextField(
                controller: estimasiController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Contoh: 3',
                  suffixText: 'Hari',
                  prefixIcon: const Icon(Icons.timer_outlined, size: 18),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _resetForm();
              },
              child: const Text('Lewati', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton.icon(
              onPressed: () {
                String finalWa = dialogWaController.text.trim();
                String estimasiHari = estimasiController.text.trim().isEmpty ? '3' : estimasiController.text.trim();
                
                Navigator.pop(context);
               
                _prosesKirimWa(finalWa, keterangan, jumlah, estimasiHari);
                _resetForm();
              },
              icon: const Icon(Icons.send, size: 16, color: Colors.white),
              label: const Text('Kirim WA', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        );
      },
    );
  }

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
    _waController.clear();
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
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                CurrencyInputFormatter(), 
              ],
              decoration: InputDecoration(
                hintText: 'Contoh: 50.000',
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
              const Text('Nomor WhatsApp Pelanggan', style: TextStyle(fontSize: 12, color: AppColors.grayText, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextField(
                controller: _waController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: 'Contoh: 08123456789 atau +62...',
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 16),
            ],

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