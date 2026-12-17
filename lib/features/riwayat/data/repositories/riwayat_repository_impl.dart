import '../../../../core/error/failures.dart';
import '../../domain/entities/riwayat_aktivitas.dart';
import '../../domain/repositories/riwayat_repository.dart';
import '../datasources/riwayat_remote_datasource.dart';

final class RiwayatRepositoryImpl implements RiwayatRepository {
  RiwayatRepositoryImpl(this._remoteDataSource);

  final RiwayatRemoteDataSource _remoteDataSource;

  @override
  Future<List<RiwayatAktivitas>> getRiwayatAktivitas({
    String? jenis,
    String? query,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 100,
  }) async {
    try {
      return await _remoteDataSource.getRiwayatAktivitas(
        jenis: jenis,
        query: query,
        startDate: startDate,
        endDate: endDate,
        limit: limit,
      );
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }
}
