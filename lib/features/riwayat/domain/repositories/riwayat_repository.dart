import '../entities/riwayat_aktivitas.dart';

abstract interface class RiwayatRepository {
  Future<List<RiwayatAktivitas>> getRiwayatAktivitas({
    String? jenis,
    String? query,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 100,
  });
}
