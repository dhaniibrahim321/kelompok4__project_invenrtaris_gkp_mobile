import '../../../../../core/usecases/usecase.dart';
import '../entities/pergerakan_produk.dart';
import '../repositories/pergerakan_repository.dart';

class GetPergerakanBarangOptions
    implements UseCase<List<PergerakanProduk>, String?> {
  GetPergerakanBarangOptions(this._repository);

  final PergerakanRepository _repository;

  @override
  Future<List<PergerakanProduk>> call(String? query) {
    return _repository.getBarangOptions(query: query);
  }
}
