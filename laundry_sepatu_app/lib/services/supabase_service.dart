import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

Future<List<dynamic>> getTransaksi() async {
  try {
    final response = await Supabase.instance.client
        .from('transaksi')
        .select()
        .order('id', ascending: false); 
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
      'tanggal': tanggal.toIso8601String(), 
    });
  } catch (e) {
    print('Gagal tambah transaksi: $e');
    rethrow;
  }
}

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

  Future<List> getPengerjaan() async {
    final response = await _client.from('pengerjaan').select();
    return List.from(response);
  }

  Future<void> updateStatusPengerjaan(String id, String statusBaru) async {
    await _client.from('pengerjaan').update({'status': statusBaru}).eq('id', id);
  }

  Future<void> kurangiStokAlat(String namaAlat, int jumlahKurang) async {
  try {
    final response = await Supabase.instance.client
        .from('stok')
        .select()
        .ilike('nama', '%$namaAlat%')
        .maybeSingle();

    if (response != null) {
      int stokSekarang = (response['jumlah'] as num).toInt();
      int stokBaru = stokSekarang - jumlahKurang;

      if (stokBaru < 0) stokBaru = 0; 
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
    final response = await Supabase.instance.client.from('stok').select();
    
    for (var item in response) {
      String namaBarang = (item['nama_barang'] ?? item['nama'] ?? '').toString().toLowerCase();
      String ket = keterangan.toLowerCase();
      if (namaBarang.isNotEmpty && (ket.contains(namaBarang) || namaBarang.contains(ket))) {
        int stokSekarang = ((item['jumlah'] as num?)?.toInt() ?? 0);
        int stokBaru = stokSekarang + jumlahTambah;
        await Supabase.instance.client
            .from('stok')
            .update({'jumlah': stokBaru})
            .eq('id', item['id']);
            
        break;
      }
    }
  } catch (e) {
    print('Gagal update stok otomatis: $e');
  }
}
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


