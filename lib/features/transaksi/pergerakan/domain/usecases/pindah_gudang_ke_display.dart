import '../../../../../core/usecases/usecase.dart';
import '../entities/pindah_stok_params.dart';
import '../repositories/pergerakan_repository.dart';

class PindahGudangKeDisplay
    implements UseCase<PindahStokResult, PindahStokParams> {
  PindahGudangKeDisplay(this._repository);

  final PergerakanRepository _repository;

  @override
  Future<PindahStokResult> call(PindahStokParams params) {
    return _repository.pindahGudangKeDisplay(params);
  }
}
