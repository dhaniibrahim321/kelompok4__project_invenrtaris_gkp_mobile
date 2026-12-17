import '../../../../../core/usecases/usecase.dart';
import '../entities/kurangi_stok_params.dart';
import '../repositories/pengurangan_repository.dart';

class KurangiStok implements UseCase<KurangiStokResult, KurangiStokParams> {
  KurangiStok(this._repository);

  final PenguranganRepository _repository;

  @override
  Future<KurangiStokResult> call(KurangiStokParams params) {
    return _repository.kurangiStok(params);
  }
}
