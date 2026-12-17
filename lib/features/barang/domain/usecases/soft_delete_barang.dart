import '../../../../core/usecases/usecase.dart';
import '../repositories/barang_repository.dart';

class SoftDeleteBarang implements UseCase<void, int> {
  SoftDeleteBarang(this._repository);

  final BarangRepository _repository;

  @override
  Future<void> call(int id) {
    return _repository.softDeleteBarang(id);
  }
}
