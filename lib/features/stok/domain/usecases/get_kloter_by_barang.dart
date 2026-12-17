import '../../../../core/usecases/usecase.dart';
import '../entities/kloter_stok.dart';
import '../repositories/stok_repository.dart';

class GetKloterByBarang implements UseCase<List<KloterStok>, int> {
  GetKloterByBarang(this._repository);

  final StokRepository _repository;

  @override
  Future<List<KloterStok>> call(int idBarang) {
    return _repository.getKloterByBarang(idBarang);
  }
}
