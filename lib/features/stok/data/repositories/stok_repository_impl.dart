import '../../../../core/error/failures.dart';
import '../../domain/entities/kloter_stok.dart';
import '../../domain/entities/stok_produk.dart';
import '../../domain/repositories/stok_repository.dart';
import '../datasources/stok_remote_datasource.dart';

final class StokRepositoryImpl implements StokRepository {
  StokRepositoryImpl(this._remoteDataSource);

  final StokRemoteDataSource _remoteDataSource;

  @override
  Future<List<StokProduk>> getStokProdukList({
    String? query,
    String? statusStok,
  }) async {
    try {
      return await _remoteDataSource.getStokProdukList(
        query: query,
        statusStok: statusStok,
      );
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<List<KloterStok>> getKloterByBarang(int idBarang) async {
    try {
      return await _remoteDataSource.getKloterByBarang(idBarang);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }
}
