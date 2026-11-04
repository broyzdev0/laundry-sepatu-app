import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // --- TABEL TRANSAKSI ---
Future<List<dynamic>> getTransaksi() async {
  try {
    final response = await Supabase.instance.client
        .from('transaksi')
        .select()
        .order('id', ascending: false); // <-- MEMAKSA URUTAN ID TERBESAR (TERBARU) DI ATAS
    return response;
  } catch (e) {
    print('Gagal ambil data transaksi: $e');
    return [];
  }
}

  Future<void> tambahTransaksi({
  required String jenis,
  required String kategori,
  required double jumlah,
  required String metodeBayar,
  required String keterangan,
  required DateTime tanggal,
}) async {
  try {
    await Supabase.instance.client.from('transaksi').insert({
      'jenis': jenis,
      'kategori': kategori,
      'jumlah': jumlah,
      'metode_bayar': metodeBayar,
      'keterangan': keterangan,
      // Mengirim format ISO lengkap beserta jamnya (misal: 2026-11-05T01:42:00.000)
      'tanggal': tanggal.toIso8601String(), 
    });
  } catch (e) {
    print('Gagal tambah transaksi: $e');
    rethrow;
  }
}

  // --- TABEL STOK (ALAT & BAHAN) ---
  Future<List> getStok() async {
    final response = await _client.from('stok').select();
    return List.from(response);
  }

  Future<void> tambahStok({
    required String namaBarang,
    required String kategori,
    required double jumlah,
    required String satuan,
  }) async {
    await _client.from('stok').insert({
      'nama_barang': namaBarang,
      'kategori': kategori,
      'jumlah': jumlah,
      'satuan': satuan,
    });
  }

  // --- TABEL PENGERJAAN (STATUS SEPATU) ---
  Future<List> getPengerjaan() async {
    final response = await _client.from('pengerjaan').select();
    return List.from(response);
  }

  Future<void> updateStatusPengerjaan(String id, String statusBaru) async {
    await _client.from('pengerjaan').update({'status': statusBaru}).eq('id', id);
  }

  Future<void> kurangiStokAlat(String namaAlat, int jumlahKurang) async {
  try {
    // 1. Cari data alat berdasarkan nama (pencocokan fleksibel menggunakan ilike)
    final response = await Supabase.instance.client
        .from('stok')
        .select()
        .ilike('nama', '%$namaAlat%')
        .maybeSingle();

    if (response != null) {
      int stokSekarang = (response['jumlah'] as num).toInt();
      int stokBaru = stokSekarang - jumlahKurang;

      if (stokBaru < 0) stokBaru = 0; // Mencegah nilai minus

      // 2. Update jumlah stok baru ke tabel 'stok' di Supabase
      await Supabase.instance.client
          .from('stok')
          .update({'jumlah': stokBaru})
          .eq('id', response['id']);
    }
  } catch (e) {
    print('Gagal update stok otomatis: $e');
  }
}

Future<void> tambahStokAlat(String keterangan, int jumlahTambah) async {
  try {
    // Ambil seluruh data dari tabel stok
    final response = await Supabase.instance.client.from('stok').select();
    
    for (var item in response) {
      // Sesuaikan dengan nama kolom di database Anda ('nama_barang' atau 'nama')
      String namaBarang = (item['nama_barang'] ?? item['nama'] ?? '').toString().toLowerCase();
      String ket = keterangan.toLowerCase();

      // Jika keterangan mengandung nama barang, atau nama barang mengandung kata dari keterangan
      if (namaBarang.isNotEmpty && (ket.contains(namaBarang) || namaBarang.contains(ket))) {
        int stokSekarang = ((item['jumlah'] as num?)?.toInt() ?? 0);
        int stokBaru = stokSekarang + jumlahTambah;

        // Update jumlah stok baru berdasarkan id item tersebut
        await Supabase.instance.client
            .from('stok')
            .update({'jumlah': stokBaru})
            .eq('id', item['id']);
            
        break; // Berhenti setelah data yang cocok ditemukan dan di-update
      }
    }
  } catch (e) {
    print('Gagal update stok otomatis: $e');
  }
}

// 1. Update stok manual (id menggunakan String)
Future<void> updateStokManual(String idStok, int stokBaru) async {
  try {
    await Supabase.instance.client
        .from('stok')
        .update({'jumlah': stokBaru})
        .eq('id', idStok);
  } catch (e) {
    print('Gagal update stok: $e');
  }
}

// 2. Hapus barang dari daftar stok
Future<void> hapusStok(String idStok) async {
  try {
    await Supabase.instance.client
        .from('stok')
        .delete()
        .eq('id', idStok);
  } catch (e) {
    print('Gagal hapus stok: $e');
  }
}


}


