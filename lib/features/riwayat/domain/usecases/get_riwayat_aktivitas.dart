import '../../../../core/usecases/usecase.dart';
import '../entities/riwayat_aktivitas.dart';
import '../repositories/riwayat_repository.dart';

class GetRiwayatAktivitasParams {
  const GetRiwayatAktivitasParams({
    this.jenis,
    this.query,
    this.startDate,
    this.endDate,
    this.limit = 100,
  });

  final String? jenis;
  final String? query;
  final DateTime? startDate;
  final DateTime? endDate;
  final int limit;
}

class GetRiwayatAktivitas
    implements UseCase<List<RiwayatAktivitas>, GetRiwayatAktivitasParams> {
  GetRiwayatAktivitas(this._repository);

  final RiwayatRepository _repository;

  @override
  Future<List<RiwayatAktivitas>> call(GetRiwayatAktivitasParams params) {
    return _repository.getRiwayatAktivitas(
      jenis: params.jenis,
      query: params.query,
      startDate: params.startDate,
      endDate: params.endDate,
      limit: params.limit,
    );
  }
}
