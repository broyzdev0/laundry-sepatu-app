import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart'; // Pastikan package intl sudah terimport
import '../constants/app_colors.dart';
import '../services/supabase_service.dart';
import 'login_view.dart';

class BerandaView extends StatefulWidget {
  const BerandaView({super.key});

  @override
  State<BerandaView> createState() => _BerandaViewState();
}

class _BerandaViewState extends State<BerandaView> {
  final SupabaseService _supabaseService = SupabaseService();
  List _transaksiList = [];
  List _filteredTransaksiList = [];
  bool _isLoading = true;
  double _totalMasuk = 0;
  double _totalKeluar = 0;

  DateTime? _selectedFilterDate;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // FUNGSI PEMBANTU FORMAT RUPIAH DENGAN TITIK
  String _formatRupiah(num angka) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return formatter.format(angka).replaceAll(',', '.');
  }

  Future<void> _loadData() async {
    try {
      final data = await _supabaseService.getTransaksi();
      
      if (!mounted) return;

      setState(() {
        _transaksiList = data;
        _applyFilter();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _applyFilter() {
    List filtered = List.from(_transaksiList);

    filtered.sort((a, b) {
      String strA = (a['tanggal'] ?? '').toString();
      String strB = (b['tanggal'] ?? '').toString();

      DateTime? dateA = DateTime.tryParse(strA);
      DateTime? dateB = DateTime.tryParse(strB);

      if (dateA == null || dateB == null) {
        return strB.compareTo(strA);
      }

      return dateB.compareTo(dateA);
    });

    if (_selectedFilterDate != null) {
      String formattedFilter = _selectedFilterDate!.toIso8601String().split('T')[0];
      filtered = filtered.where((item) {
        String itemDate = (item['tanggal'] ?? '').toString().split('T')[0];
        return itemDate == formattedFilter;
      }).toList();
    }

    double masuk = 0;
    double keluar = 0;

    for (var item in filtered) {
      double jumlah = (item['jumlah'] as num?)?.toDouble() ?? 0;
      if (item['jenis'] == 'Masuk') {
        masuk += jumlah;
      } else {
        keluar += jumlah;
      }
    }

    setState(() {
      _filteredTransaksiList = filtered;
      _totalMasuk = masuk;
      _totalKeluar = keluar;
    });
  }

  // DIPERBAIKI: Menampilkan Tanggal DAN Jam secara lengkap
  String _formatWaktu(Map<String, dynamic> item) {
    String rawDate = (item['tanggal'] ?? item['created_at'] ?? '').toString();
    if (rawDate.isEmpty || rawDate == 'null') return '-';
    
    try {
      DateTime dt = DateTime.parse(rawDate).toLocal();

      String hari = dt.day.toString().padLeft(2, '0');
      String bulan = _namaBulan(dt.month);
      String tahun = dt.year.toString();
      
      String jam = dt.hour.toString().padLeft(2, '0');
      String menit = dt.minute.toString().padLeft(2, '0');
      
      return '$hari $bulan $tahun, $jam:$menit';
    } catch (_) {
      return rawDate;
    }
  }

  // FUNGSI EXPORT EXCEL (CSV)
  Future<void> _exportToExcel() async {
    if (_filteredTransaksiList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada data transaksi untuk diexport!')),
      );
      return;
    }

    try {
      String csvData = "Tanggal,Keterangan,Jenis,Metode Bayar,Jumlah (Rp)\n";

      for (var item in _filteredTransaksiList) {
        String tanggal = (item['tanggal'] ?? '').toString().replaceAll(',', ' ');
        String keterangan = (item['keterangan'] ?? '-').toString().replaceAll(',', ' ');
        String jenis = (item['jenis'] ?? '-').toString();
        String metode = (item['metode_bayar'] ?? item['kategori'] ?? 'Tunai').toString();
        num jumlah = (item['jumlah'] as num?) ?? 0;

        csvData += "$tanggal,$keterangan,$jenis,$metode,$jumlah\n";
      }

      final directory = await getApplicationDocumentsDirectory();
      final path = "${directory.path}/Rekap_Kas_SoleCare_${DateTime.now().millisecondsSinceEpoch}.csv";
      final file = File(path);

      await file.writeAsString(csvData);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Berhasil mengunduh rekap kas! Membuka file...')),
      );

      await OpenFile.open(path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat laporan: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _pickFilterDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedFilterDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedFilterDate = picked;
        _applyFilter();
      });
    }
  }

  void _resetFilter() {
    setState(() {
      _selectedFilterDate = null;
      _applyFilter();
    });
  }

  Future<void> _handleLogout(BuildContext context) async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (!context.mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginView()), 
        (route) => false, 
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal logout: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showProfileMenu(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final String userEmail = user?.email ?? 'Staf Kasir';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.lightBlueBg,
                    child: Icon(Icons.person, color: AppColors.primaryBlue, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userEmail,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.darkText),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        const Text('Staf / Kasir SoleCare', style: TextStyle(fontSize: 12, color: AppColors.grayText)),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 32),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Versi Aplikasi', style: TextStyle(fontSize: 14, color: AppColors.grayText)),
                  Text('v1.0.0 (Production)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.darkText)),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await _handleLogout(context);
                  },
                  icon: const Icon(Icons.logout, color: AppColors.dangerRed),
                  label: const Text('Logout', style: TextStyle(color: AppColors.dangerRed, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.dangerRed),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final String sapaanUser = user?.email?.split('@').first ?? 'Kasir';

    double sisaKas = _totalMasuk - _totalKeluar;
    String filterText = _selectedFilterDate == null
        ? 'Transaksi terakhir'
        : 'Filter: ${_selectedFilterDate!.day} ${_namaBulan(_selectedFilterDate!.month)} ${_selectedFilterDate!.year}';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Halo, $sapaanUser!', style: const TextStyle(color: AppColors.darkText, fontSize: 16, fontWeight: FontWeight.bold)),
            const Text('Rekap Kas SoleCare', style: TextStyle(color: AppColors.grayText, fontSize: 12)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () => _showProfileMenu(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.lightBlueBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: AppColors.primaryBlue, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // KARTU SALDO UTAMA
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Sisa kas bulan ini', style: TextStyle(color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 4),
                        // Menggunakan _formatRupiah agar ada titiknya
                        Text('Rp ${_formatRupiah(sisaKas)}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Uang masuk', style: TextStyle(color: Colors.white70, fontSize: 11)),
                                Text('Rp ${_formatRupiah(_totalMasuk)}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Uang keluar', style: TextStyle(color: Colors.white70, fontSize: 11)),
                                Text('Rp ${_formatRupiah(_totalKeluar)}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(filterText, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.darkText)),
                      Row(
                        children: [
                          if (_selectedFilterDate != null)
                            TextButton(
                              onPressed: _resetFilter,
                              child: const Text('Reset', style: TextStyle(fontSize: 12, color: AppColors.dangerRed)),
                            ),
                          IconButton(
                            icon: const Icon(Icons.filter_list, color: AppColors.primaryBlue),
                            onPressed: () => _pickFilterDate(context),
                            tooltip: 'Filter Tanggal',
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // DAFTAR TRANSAKSI
                  Expanded(
                    child: _filteredTransaksiList.isEmpty
                        ? const Center(child: Text('Tidak ada transaksi pada tanggal ini.', style: TextStyle(color: AppColors.grayText)))
                        : ListView.builder(
                            itemCount: _filteredTransaksiList.length,
                            itemBuilder: (context, index) {
                              final item = _filteredTransaksiList[index];
                              bool isMasuk = item['jenis'] == 'Masuk';
                              num nominalNum = (item['jumlah'] as num?) ?? 0;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.cardBg,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item['keterangan'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.darkText)),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${_formatWaktu(item)} • ${item['metode_bayar'] ?? item['kategori'] ?? 'Tunai'}', 
                                          style: const TextStyle(color: AppColors.grayText, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                    // Nominal Transaksi dengan titik ribuan
                                    Text(
                                      '${isMasuk ? '+' : '-'}Rp ${_formatRupiah(nominalNum)}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold, 
                                        fontSize: 14, 
                                        color: isMasuk ? AppColors.successGreen : AppColors.dangerRed,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: _exportToExcel,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primaryBlue),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Unduh laporan (Excel)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlue,
                        ),
                      ),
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