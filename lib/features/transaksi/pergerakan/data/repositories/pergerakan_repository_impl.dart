import '../../../../../core/error/failures.dart';
import '../../domain/entities/kloter_gudang.dart';
import '../../domain/entities/pergerakan_log.dart';
import '../../domain/entities/pergerakan_produk.dart';
import '../../domain/entities/pindah_stok_params.dart';
import '../../domain/repositories/pergerakan_repository.dart';
import '../datasources/pergerakan_remote_datasource.dart';

final class PergerakanRepositoryImpl implements PergerakanRepository {
  PergerakanRepositoryImpl(this._remoteDataSource);

  final PergerakanRemoteDataSource _remoteDataSource;

  @override
  Future<List<PergerakanProduk>> getBarangOptions({String? query}) async {
    try {
      return await _remoteDataSource.getBarangOptions(query: query);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<List<KloterGudang>> getKloterGudangFefo(int idBarang) async {
    try {
      return await _remoteDataSource.getKloterGudangFefo(idBarang);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<PindahStokResult> pindahGudangKeDisplay(
    PindahStokParams params,
  ) async {
    try {
      return await _remoteDataSource.pindahGudangKeDisplay(params);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<List<PergerakanLog>> getRiwayatPergerakan({int limit = 50}) async {
    try {
      return await _remoteDataSource.getRiwayatPergerakan(limit: limit);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }
}
