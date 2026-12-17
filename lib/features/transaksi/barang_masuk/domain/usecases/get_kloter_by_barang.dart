import '../../../../../core/usecases/usecase.dart';
import '../entities/barang_masuk_kloter.dart';
import '../repositories/barang_masuk_repository.dart';

final class GetKloterByBarang implements UseCase<List<BarangMasukKloter>, int> {
  GetKloterByBarang(this._repository);

  final BarangMasukRepository _repository;

  @override
  Future<List<BarangMasukKloter>> call(int idBarang) {
    return _repository.getKloterByBarang(idBarang);
  }
}
