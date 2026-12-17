import '../../../../../core/usecases/usecase.dart';
import '../entities/pengurangan_log.dart';
import '../repositories/pengurangan_repository.dart';

class GetRiwayatPenguranganParams {
  const GetRiwayatPenguranganParams({this.alasan, this.limit = 50});

  final String? alasan;
  final int limit;
}

class GetRiwayatPengurangan
    implements UseCase<List<PenguranganLog>, GetRiwayatPenguranganParams> {
  GetRiwayatPengurangan(this._repository);

  final PenguranganRepository _repository;

  @override
  Future<List<PenguranganLog>> call(GetRiwayatPenguranganParams params) {
    return _repository.getRiwayatPengurangan(
      alasan: params.alasan,
      limit: params.limit,
    );
  }
}
