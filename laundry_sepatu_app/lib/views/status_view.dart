import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/supabase_service.dart';

class StatusView extends StatefulWidget {
  const StatusView({super.key});

  @override
  State<StatusView> createState() => _StatusViewState();
}

class _StatusViewState extends State<StatusView> {
  final SupabaseService _supabaseService = SupabaseService();
  int _statusTab = 0; // 0: Masuk, 1: Dicuci, 2: Selesai
  List _pengerjaanList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPengerjaan();
  }

  Future<void> _loadPengerjaan() async {
    setState(() => _isLoading = true);
    try {
      final data = await _supabaseService.getPengerjaan();
      setState(() {
        _pengerjaanList = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _ubahStatus(String id, String statusBaru) async {
    try {
      await _supabaseService.updateStatusPengerjaan(id, statusBaru);
      _loadPengerjaan(); // Refresh data otomatis setelah diubah
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status berhasil diubah ke $statusBaru!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter data berdasarkan tab aktif
    String targetStatus = _statusTab == 0 ? 'Masuk' : (_statusTab == 1 ? 'Dicuci' : 'Selesai');
    List filteredList = _pengerjaanList.where((item) {
      return (item['status'] ?? 'Masuk') == targetStatus;
    }).toList();

    int countMasuk = _pengerjaanList.where((e) => (e['status'] ?? 'Masuk') == 'Masuk').length;
    int countDicuci = _pengerjaanList.where((e) => e['status'] == 'Dicuci').length;
    int countSelesai = _pengerjaanList.where((e) => e['status'] == 'Selesai').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Status sepatu', style: TextStyle(color: AppColors.darkText, fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Status Tabs Dinamis dengan Jumlah
            Row(
              children: [
                _buildStatusTabButton('Masuk $countMasuk', 0),
                const SizedBox(width: 8),
                _buildStatusTabButton('Dicuci $countDicuci', 1),
                const SizedBox(width: 8),
                _buildStatusTabButton('Selesai $countSelesai', 2),
              ],
            ),
            const SizedBox(height: 20),
            
            // List Data dari Supabase
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredList.isEmpty
                      ? const Center(child: Text('Tidak ada data sepatu pada status ini.', style: TextStyle(color: AppColors.grayText)))
                      : ListView.builder(
                          itemCount: filteredList.length,
                          itemBuilder: (context, index) {
                            final item = filteredList[index];
                            final id = item['id'].toString();
                            final nama = item['nama_pelanggan'] ?? 'Pelanggan';
                            final jenisSepatu = item['jenis_sepatu'] ?? 'Sepatu';
                            final layanan = item['layanan'] ?? 'Deep Clean';
                            final status = item['status'] ?? 'Masuk';

                            Color badgeBg = Colors.orange[50]!;
                            Color badgeColor = Colors.orange;
                            String btnText = 'Proses Cuci';
                            String nextStatus = 'Dicuci';

                            if (status == 'Dicuci') {
                              badgeBg = Colors.blue[50]!;
                              badgeColor = AppColors.primaryBlue;
                              btnText = 'Tandai selesai';
                              nextStatus = 'Selesai';
                            } else if (status == 'Selesai') {
                              badgeBg = Colors.green[50]!;
                              badgeColor = AppColors.successGreen;
                              btnText = 'Selesai Cuci';
                              nextStatus = 'Selesai';
                            }

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.cardBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey[200]!),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('$jenisSepatu - $nama', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.darkText)),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(4)),
                                        child: Text(status == 'Masuk' ? 'Belum Dicuci' : (status == 'Dicuci' ? 'Sedang dicuci' : 'Selesai Cuci'), 
                                          style: TextStyle(color: badgeColor, fontSize: 11, fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text('Layanan • $layanan', style: const TextStyle(color: AppColors.grayText, fontSize: 12)),
                                  const SizedBox(height: 12),
                                  if (status != 'Selesai')
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton(
                                        onPressed: () => _ubahStatus(id, nextStatus),
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(color: badgeColor),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                        ),
                                        child: Text(btnText, style: TextStyle(color: badgeColor, fontWeight: FontWeight.bold, fontSize: 13)),
                                      ),
                                    )
                                ],
                              ),
                            );
                          },
                        ),
            ),

            // Tombol Reset Riwayat di Tab Selesai
            if (_statusTab == 2) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Aksi reset riwayat bisa dikosongkan atau dihapus dari database
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Fitur reset riwayat status ditekan')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.dangerRed,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Reset Riwayat Status', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusTabButton(String title, int index) {
    bool isSelected = _statusTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _statusTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.lightBlueBg : Colors.grey[200],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? AppColors.primaryBlue : Colors.transparent),
          ),
          alignment: Alignment.center,
          child: Text(title, style: TextStyle(color: isSelected ? AppColors.primaryBlue : AppColors.grayText, fontWeight: FontWeight.bold, fontSize: 13)),
        ),
      ),
    );
  }
}