import '../../../../../core/usecases/usecase.dart';
import '../entities/pengurangan_produk.dart';
import '../repositories/pengurangan_repository.dart';

class GetPenguranganBarangOptions
    implements UseCase<List<PenguranganProduk>, String?> {
  GetPenguranganBarangOptions(this._repository);

  final PenguranganRepository _repository;

  @override
  Future<List<PenguranganProduk>> call(String? query) {
    return _repository.getBarangOptions(query: query);
  }
}
