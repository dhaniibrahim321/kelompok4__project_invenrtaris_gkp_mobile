import '../../../../core/usecases/usecase.dart';
import '../entities/stok_produk.dart';
import '../repositories/stok_repository.dart';

class GetStokProdukParams {
  const GetStokProdukParams({this.query, this.statusStok});

  final String? query;
  final String? statusStok;
}

class GetStokProdukList
    implements UseCase<List<StokProduk>, GetStokProdukParams> {
  GetStokProdukList(this._repository);

  final StokRepository _repository;

  @override
  Future<List<StokProduk>> call(GetStokProdukParams params) {
    return _repository.getStokProdukList(
      query: params.query,
      statusStok: params.statusStok,
    );
  }
}
