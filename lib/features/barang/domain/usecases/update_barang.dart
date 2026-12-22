import '../../../../core/usecases/usecase.dart';
import '../entities/barang.dart';
import '../entities/barang_params.dart';
import '../repositories/barang_repository.dart';

class UpdateBarang implements UseCase<Barang, UpdateBarangParams> {
  UpdateBarang(this._repository);

  final BarangRepository _repository;

  @override
  Future<Barang> call(UpdateBarangParams params) {
    return _repository.updateBarang(params);
  }
}
