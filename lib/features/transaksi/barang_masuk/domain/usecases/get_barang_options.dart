import '../../../../../core/usecases/usecase.dart';
import '../entities/barang_masuk_produk.dart';
import '../repositories/barang_masuk_repository.dart';

final class GetBarangOptions
    implements UseCase<List<BarangMasukProduk>, String?> {
  GetBarangOptions(this._repository);

  final BarangMasukRepository _repository;

  @override
  Future<List<BarangMasukProduk>> call(String? query) {
    return _repository.getBarangOptions(query: query);
  }
}
