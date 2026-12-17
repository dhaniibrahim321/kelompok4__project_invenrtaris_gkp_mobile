import '../../../../../core/usecases/usecase.dart';
import '../entities/kloter_gudang.dart';
import '../repositories/pergerakan_repository.dart';

class GetKloterGudangFefo implements UseCase<List<KloterGudang>, int> {
  GetKloterGudangFefo(this._repository);

  final PergerakanRepository _repository;

  @override
  Future<List<KloterGudang>> call(int idBarang) {
    return _repository.getKloterGudangFefo(idBarang);
  }
}
