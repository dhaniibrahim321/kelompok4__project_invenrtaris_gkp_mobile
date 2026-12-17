import '../../../../../core/error/failures.dart';
import '../../domain/entities/kurangi_stok_params.dart';
import '../../domain/entities/pengurangan_kloter.dart';
import '../../domain/entities/pengurangan_log.dart';
import '../../domain/entities/pengurangan_produk.dart';
import '../../domain/repositories/pengurangan_repository.dart';
import '../datasources/pengurangan_remote_datasource.dart';

final class PenguranganRepositoryImpl implements PenguranganRepository {
  PenguranganRepositoryImpl(this._remoteDataSource);

  final PenguranganRemoteDataSource _remoteDataSource;

  @override
  Future<List<PenguranganProduk>> getBarangOptions({String? query}) async {
    try {
      return await _remoteDataSource.getBarangOptions(query: query);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<List<PenguranganKloter>> getKloterByBarang(int idBarang) async {
    try {
      return await _remoteDataSource.getKloterByBarang(idBarang);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<KurangiStokResult> kurangiStok(KurangiStokParams params) async {
    try {
      return await _remoteDataSource.kurangiStok(params);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<List<PenguranganLog>> getRiwayatPengurangan({
    String? alasan,
    int limit = 50,
  }) async {
    try {
      return await _remoteDataSource.getRiwayatPengurangan(
        alasan: alasan,
        limit: limit,
      );
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }
}
