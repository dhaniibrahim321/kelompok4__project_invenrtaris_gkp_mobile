import '../../../../../core/usecases/usecase.dart';
import '../entities/barang_masuk_params.dart';
import '../repositories/barang_masuk_repository.dart';

final class CatatBarangMasuk
    implements UseCase<BarangMasukResult, BarangMasukParams> {
  CatatBarangMasuk(this._repository);

  final BarangMasukRepository _repository;

  @override
  Future<BarangMasukResult> call(BarangMasukParams params) {
    return _repository.catatBarangMasuk(params);
  }
}
