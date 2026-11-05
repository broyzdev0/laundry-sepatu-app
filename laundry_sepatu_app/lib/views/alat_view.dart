import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/supabase_service.dart';

class AlatView extends StatefulWidget {
  const AlatView({super.key});

  @override
  State<AlatView> createState() => _AlatViewState();
}

class _AlatViewState extends State<AlatView> {
  final SupabaseService _supabaseService = SupabaseService();
  List _stokList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStok();
  }

  Future<void> _loadStok() async {
    try {
      final data = await _supabaseService.getStok();
      if (!mounted) return;
      setState(() {
        _stokList = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _showTambahModal() {
    final namaController = TextEditingController();
    final jumlahController = TextEditingController();
    String kategoriPilih = 'Alat';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Alat / Bahan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: namaController, decoration: const InputDecoration(labelText: 'Nama Barang')),
            TextField(controller: jumlahController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Jumlah Stok (contoh: 5)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (namaController.text.isNotEmpty && jumlahController.text.isNotEmpty) {
                await _supabaseService.tambahStok(
                  namaBarang: namaController.text,
                  kategori: kategoriPilih,
                  jumlah: double.tryParse(jumlahController.text) ?? 1,
                  satuan: 'unit',
                );
                if (!mounted) return;
                // ignore: use_build_context_synchronously
                Navigator.pop(context);
                _loadStok();
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }


  void _showEditStokDialog(Map<String, dynamic> item) {
    final TextEditingController jumlahController = TextEditingController(
  text: ((item['jumlah'] as num?)?.toInt() ?? 0).toString(),
);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit / Hapus: ${item['nama_barang']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: jumlahController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Jumlah Stok Baru'),
            ),
          ],
        ),
        actions: [
          // Tombol Hapus Barang
          TextButton(
            onPressed: () async {
              await _supabaseService.hapusStok(item['id'].toString());
              if (!mounted) return;
              // ignore: use_build_context_synchronously
              Navigator.pop(context);
              _loadStok();
              // ignore: use_build_context_synchronously
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Barang berhasil dihapus')),
              );
            },
            child: const Text('Hapus Barang', style: TextStyle(color: AppColors.dangerRed)),
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              int? stokBaru = int.tryParse(jumlahController.text);
              if (stokBaru != null) {
                await _supabaseService.updateStokManual(item['id'].toString(), stokBaru);
                if (!mounted) return;
                // ignore: use_build_context_synchronously
                Navigator.pop(context);
                _loadStok();
                // ignore: use_build_context_synchronously
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Stok berhasil diperbarui!')),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alat & bahan', style: TextStyle(color: AppColors.darkText, fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _stokList.isEmpty
                      ? const Center(child: Text('Belum ada data alat/bahan.'))
                      : ListView.builder(
                          itemCount: _stokList.length,
                          itemBuilder: (context, index) {
                            final item = _stokList[index];
                            int jumlahStok = (item['jumlah'] as num?)?.toInt() ?? 0;
                            bool isHabis = jumlahStok <= 0;

                            return InkWell(
                              onTap: () => _showEditStokDialog(item),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.cardBg,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey[200]!),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item['nama_barang'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.darkText)),
                                        const SizedBox(height: 2),
                                        Text('$jumlahStok ${item['satuan'] ?? 'unit'}', style: const TextStyle(color: AppColors.grayText, fontSize: 12)),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isHabis ? Colors.red[50] : Colors.green[50],
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        isHabis ? 'Habis' : 'Baik',
                                        style: TextStyle(
                                          color: isHabis ? AppColors.dangerRed : AppColors.successGreen,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _showTambahModal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('+ Tambah alat', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}