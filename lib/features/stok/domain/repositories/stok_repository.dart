import '../entities/kloter_stok.dart';
import '../entities/stok_produk.dart';

abstract interface class StokRepository {
  Future<List<StokProduk>> getStokProdukList({
    String? query,
    String? statusStok,
  });

  Future<List<KloterStok>> getKloterByBarang(int idBarang);
}
