import '../../../../../core/error/failures.dart';
import '../../domain/entities/barang_masuk_kloter.dart';
import '../../domain/entities/barang_masuk_log.dart';
import '../../domain/entities/barang_masuk_params.dart';
import '../../domain/entities/barang_masuk_produk.dart';
import '../../domain/repositories/barang_masuk_repository.dart';
import '../datasources/barang_masuk_remote_datasource.dart';

final class BarangMasukRepositoryImpl implements BarangMasukRepository {
  BarangMasukRepositoryImpl(this._remoteDataSource);

  final BarangMasukRemoteDataSource _remoteDataSource;

  @override
  Future<List<BarangMasukProduk>> getBarangOptions({String? query}) async {
    try {
      return await _remoteDataSource.getBarangOptions(query: query);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<List<BarangMasukKloter>> getKloterByBarang(int idBarang) async {
    try {
      return await _remoteDataSource.getKloterByBarang(idBarang);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<BarangMasukResult> catatBarangMasuk(BarangMasukParams params) async {
    try {
      return await _remoteDataSource.catatBarangMasuk(params);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<List<BarangMasukLog>> getRiwayatBarangMasuk({int limit = 50}) async {
    try {
      return await _remoteDataSource.getRiwayatBarangMasuk(limit: limit);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }
}
