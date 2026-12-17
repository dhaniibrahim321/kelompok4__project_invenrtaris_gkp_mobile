import '../../../../../core/usecases/usecase.dart';
import '../entities/barang_masuk_log.dart';
import '../repositories/barang_masuk_repository.dart';

final class GetRiwayatBarangMasuk implements UseCase<List<BarangMasukLog>, int> {
  GetRiwayatBarangMasuk(this._repository);

  final BarangMasukRepository _repository;

  @override
  Future<List<BarangMasukLog>> call(int limit) {
    return _repository.getRiwayatBarangMasuk(limit: limit);
  }
}
