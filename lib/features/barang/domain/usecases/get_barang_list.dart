import '../../../../core/usecases/usecase.dart';
import '../entities/barang.dart';
import '../repositories/barang_repository.dart';

class GetBarangList implements UseCase<List<Barang>, String?> {
  GetBarangList(this._repository);

  final BarangRepository _repository;

  @override
  Future<List<Barang>> call(String? query) {
    return _repository.getBarangList(query: query);
  }
}
