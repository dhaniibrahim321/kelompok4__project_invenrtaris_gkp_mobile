import '../../../../../core/usecases/usecase.dart';
import '../entities/pengurangan_kloter.dart';
import '../repositories/pengurangan_repository.dart';

class GetPenguranganKloterByBarang
    implements UseCase<List<PenguranganKloter>, int> {
  GetPenguranganKloterByBarang(this._repository);

  final PenguranganRepository _repository;

  @override
  Future<List<PenguranganKloter>> call(int idBarang) {
    return _repository.getKloterByBarang(idBarang);
  }
}
