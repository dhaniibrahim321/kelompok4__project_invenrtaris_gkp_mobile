import '../entities/kurangi_stok_params.dart';
import '../entities/pengurangan_kloter.dart';
import '../entities/pengurangan_log.dart';
import '../entities/pengurangan_produk.dart';

abstract interface class PenguranganRepository {
  Future<List<PenguranganProduk>> getBarangOptions({String? query});

  Future<List<PenguranganKloter>> getKloterByBarang(int idBarang);

  Future<KurangiStokResult> kurangiStok(KurangiStokParams params);

  Future<List<PenguranganLog>> getRiwayatPengurangan({
    String? alasan,
    int limit = 50,
  });
}
