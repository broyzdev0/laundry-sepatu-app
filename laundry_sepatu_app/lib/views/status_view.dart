import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_colors.dart';

class StatusView extends StatefulWidget {
  const StatusView({super.key});

  @override
  State<StatusView> createState() => _StatusViewState();
}

class _StatusViewState extends State<StatusView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final SupabaseClient _supabase = Supabase.instance.client;

  List _sepatuList = [];
  bool _isLoading = true;
  String _searchQuery = '';
  DateTime? _filterDate;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadStatusData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Mengambil data dari tabel Supabase
  Future<void> _loadStatusData() async {
    try {
      setState(() => _isLoading = true);
      final response = await _supabase
          .from('sepatu_status')
          .select()
          .order('tanggal', ascending: false);

      if (!mounted) return;

      setState(() {
        _sepatuList = List.from(response);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data status: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _updateStatus(int id, String statusBaru) async {
    try {
      await _supabase
          .from('sepatu_status')
          .update({'status': statusBaru})
          .eq('id', id);

      _loadStatusData(); 
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status berhasil diperbarui ke: $statusBaru'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status: $e'), backgroundColor: Colors.red),
      );
    }
  }

  List _filterDataByStatus(String status) {
    return _sepatuList.where((item) {
      final itemStatus = item['status'] ?? 'Masuk';
      final matchStatus = itemStatus == status;

      final searchLower = _searchQuery.toLowerCase();
      final customer = (item['nama_customer'] ?? '').toString().toLowerCase();
      final jenis = (item['jenis_sepatu'] ?? '').toString().toLowerCase();
      final matchSearch = customer.contains(searchLower) || jenis.contains(searchLower);
      bool matchDate = true;
      if (_filterDate != null && item['tanggal'] != null) {
        final itemDate = DateTime.parse(item['tanggal']).toLocal();
        matchDate = itemDate.year == _filterDate!.year &&
                    itemDate.month == _filterDate!.month &&
                    itemDate.day == _filterDate!.day;
      }

      return matchStatus && matchSearch && matchDate;
    }).toList();
  }

  Future<void> _pickFilterDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _filterDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _filterDate = picked);
    }
  }

  String _formatTanggal(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return '-';
    try {
      DateTime dt = DateTime.parse(rawDate).toLocal();
      const listBulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
      return '${dt.day} ${listBulan[dt.month - 1]}';
    } catch (_) {
      return rawDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    int countMasuk = _filterDataByStatus('Masuk').length;
    int countDicuci = _filterDataByStatus('Dicuci').length;
    int countSelesai = _filterDataByStatus('Selesai').length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Status Sepatu', style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryBlue,
          unselectedLabelColor: AppColors.grayText,
          indicatorColor: AppColors.primaryBlue,
          tabs: [
            Tab(text: 'Masuk ($countMasuk)'),
            Tab(text: 'Dicuci ($countDicuci)'),
            Tab(text: 'Selesai ($countSelesai)'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Cari nama customer / sepatu...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(Icons.filter_list, color: _filterDate != null ? AppColors.primaryBlue : AppColors.grayText),
                  onPressed: _pickFilterDate,
                  tooltip: 'Filter Tanggal',
                ),
                if (_filterDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear, color: AppColors.dangerRed, size: 18),
                    onPressed: () => setState(() => _filterDate = null),
                    tooltip: 'Reset Filter',
                  ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildStatusList('Masuk', 'Proses Cuci', 'Dicuci'),
                      _buildStatusList('Dicuci', 'Tandai Selesai', 'Selesai'),
                      _buildStatusList('Selesai', '', ''),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusList(String statusTab, String labelTombol, String targetStatus) {
    final listData = _filterDataByStatus(statusTab);

    if (listData.isEmpty) {
      return const Center(
        child: Text('Tidak ada antrean sepatu pada status ini.', style: TextStyle(color: AppColors.grayText)),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadStatusData,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: listData.length,
        itemBuilder: (context, index) {
          final item = listData[index];
          final int id = item['id'];
          final String customer = item['nama_customer'] ?? 'Tanpa Nama';
          final String jenisSepatu = item['jenis_sepatu'] ?? '-';
          final String metodeCuci = item['metode_cuci'] ?? 'Regular';
          final String tanggal = _formatTanggal(item['tanggal']);

          Color badgeColor = AppColors.primaryBlue;
          if (statusTab == 'Masuk') badgeColor = Colors.orange;
          if (statusTab == 'Dicuci') badgeColor = Colors.blue;
          if (statusTab == 'Selesai') badgeColor = AppColors.successGreen;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$jenisSepatu – $customer',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.darkText),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: badgeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        statusTab == 'Masuk' ? 'Belum Dicuci' : (statusTab == 'Dicuci' ? 'Sedang Dicuci' : 'Selesai Cuci'),
                        style: TextStyle(color: badgeColor, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Masuk $tanggal • $metodeCuci',
                  style: const TextStyle(color: AppColors.grayText, fontSize: 12),
                ),
                
                if (statusTab != 'Selesai') ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 38,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primaryBlue),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => _updateStatus(id, targetStatus),
                      child: Text(
                        labelTombol,
                        style: const TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}