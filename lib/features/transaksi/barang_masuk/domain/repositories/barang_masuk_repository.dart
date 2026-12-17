import '../entities/barang_masuk_kloter.dart';
import '../entities/barang_masuk_log.dart';
import '../entities/barang_masuk_params.dart';
import '../entities/barang_masuk_produk.dart';

abstract interface class BarangMasukRepository {
  Future<List<BarangMasukProduk>> getBarangOptions({String? query});

  Future<List<BarangMasukKloter>> getKloterByBarang(int idBarang);

  Future<BarangMasukResult> catatBarangMasuk(BarangMasukParams params);

  Future<List<BarangMasukLog>> getRiwayatBarangMasuk({int limit = 50});
}
