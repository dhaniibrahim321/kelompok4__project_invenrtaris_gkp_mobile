import '../../../../core/usecases/usecase.dart';
import '../entities/barang.dart';
import '../entities/barang_params.dart';
import '../repositories/barang_repository.dart';

class CreateBarang implements UseCase<Barang, CreateBarangParams> {
  CreateBarang(this._repository);

  final BarangRepository _repository;

  @override
  Future<Barang> call(CreateBarangParams params) {
    return _repository.createBarang(params);
  }
}
