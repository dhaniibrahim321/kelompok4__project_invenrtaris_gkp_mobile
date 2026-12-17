import '../entities/kloter_gudang.dart';
import '../entities/pergerakan_log.dart';
import '../entities/pergerakan_produk.dart';
import '../entities/pindah_stok_params.dart';

abstract interface class PergerakanRepository {
  Future<List<PergerakanProduk>> getBarangOptions({String? query});

  Future<List<KloterGudang>> getKloterGudangFefo(int idBarang);

  Future<PindahStokResult> pindahGudangKeDisplay(PindahStokParams params);

  Future<List<PergerakanLog>> getRiwayatPergerakan({int limit = 50});
}
