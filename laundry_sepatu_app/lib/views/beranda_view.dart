import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/supabase_service.dart';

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

  // Fungsi untuk memfilter dan mengurutkan transaksi dari yang terbaru
// Fungsi filter & sorting mutlak berdasarkan DateTime (Anti Gagal / Anti Ngacak)
  void _applyFilter() {
    List filtered = List.from(_transaksiList);

    // SORTING MUTLAK BERDASARKAN WAKTU/TANGGAL TERBARU
    filtered.sort((a, b) {
      String strA = (a['tanggal'] ?? '').toString();
      String strB = (b['tanggal'] ?? '').toString();

      DateTime? dateA = DateTime.tryParse(strA);
      DateTime? dateB = DateTime.tryParse(strB);

      // Jika gagal parse, fallback ke urutan teks terbalik
      if (dateA == null || dateB == null) {
        return strB.compareTo(strA);
      }

      // Bandingkan: Tanggal yang paling besar/baru ditaruh di atas (descending)
      return dateB.compareTo(dateA);
    });

    // Filter berdasarkan tanggal jika dipilih lewat ikon kalender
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

  // Helper untuk menampilkan tanggal transaksi dengan aman
  // Helper untuk memformat TANGGAL dan JAM secara kondisional
  String _formatWaktu(Map<String, dynamic> item) {
    String rawDate = (item['tanggal'] ?? '').toString();
    if (rawDate.isEmpty || rawDate == 'null') return '-';
    
    try {
      DateTime dt = DateTime.parse(rawDate).toLocal();
      DateTime now = DateTime.now();

      String tgl = '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
      String jam = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
      
      // Cek apakah transaksi terjadi HARI INI
      bool isHariIni = dt.year == now.year && dt.month == now.month && dt.day == now.day;

      // Jika hari ini DAN ada info jamnya, tampilkan Jam (misal: "13:46")
      if (isHariIni && (rawDate.contains('T') || rawDate.contains(':'))) {
        return 'Hari ini, $jam'; // atau bisa langsung format '$jam' saja
      }
      
      // Jika bukan hari ini, tampilkan tanggalnya saja (misal: "2026-11-04")
      return tgl;
    } catch (_) {
      return rawDate.split('T')[0];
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

  void _showProfileMenu(BuildContext context) {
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
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.lightBlueBg,
                    child: const Icon(Icons.person, color: AppColors.primaryBlue, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Arrifan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.darkText)),
                      SizedBox(height: 2),
                      Text('Admin SoleCare Kas', style: TextStyle(fontSize: 12, color: AppColors.grayText)),
                    ],
                  ),
                ],
              ),
              const Divider(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Versi Aplikasi', style: TextStyle(fontSize: 14, color: AppColors.grayText)),
                  Text('v1.0.0 (Production)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.darkText)),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Berhasil keluar (Logout)')),
                    );
                  },
                  icon: const Icon(Icons.logout, color: AppColors.dangerRed),
                  label: const Text('Logout', style: TextStyle(color: AppColors.dangerRed, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.dangerRed),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double sisaKas = _totalMasuk - _totalKeluar;
    String filterText = _selectedFilterDate == null
        ? 'Semua Riwayat Transaksi'
        : 'Filter: ${_selectedFilterDate!.day} ${_namaBulan(_selectedFilterDate!.month)} ${_selectedFilterDate!.year}';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Halo, Arrifan!', style: TextStyle(color: AppColors.darkText, fontSize: 16, fontWeight: FontWeight.bold)),
            Text('Rekap Kas SoleCare', style: TextStyle(color: AppColors.grayText, fontSize: 12)),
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
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Kartu Saldo Kas
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Sisa kas periode ini', style: TextStyle(color: Colors.white70, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text('Rp ${sisaKas.toInt()}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Uang masuk', style: TextStyle(color: Colors.white70, fontSize: 11)),
                                  Text('Rp ${_totalMasuk.toInt()}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Uang keluar', style: TextStyle(color: Colors.white70, fontSize: 11)),
                                  Text('Rp ${_totalKeluar.toInt()}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Baris Filter Tanggal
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
                    const SizedBox(height: 8),

                    // Daftar Transaksi Terfilter & Terurut Terbaru
                    _filteredTransaksiList.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24.0),
                            child: Center(child: Text('Tidak ada transaksi pada tanggal ini.', style: TextStyle(color: AppColors.grayText))),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _filteredTransaksiList.length,
                            itemBuilder: (context, index) {
                              final item = _filteredTransaksiList[index];
                              bool isMasuk = item['jenis'] == 'Masuk';
                              int nominalInt = (item['jumlah'] as num?)?.toInt() ?? 0;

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
                                    Text(
                                      '${isMasuk ? '+' : '-'}Rp $nominalInt',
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
                  ],
                ),
              ),
            ),
    );
  }

  String _namaBulan(int bulan) {
    const listBulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return listBulan[bulan - 1];
  }
}