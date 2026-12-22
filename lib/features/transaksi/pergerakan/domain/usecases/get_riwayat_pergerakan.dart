import '../../../../../core/usecases/usecase.dart';
import '../entities/pergerakan_log.dart';
import '../repositories/pergerakan_repository.dart';

class GetRiwayatPergerakan implements UseCase<List<PergerakanLog>, int> {
  GetRiwayatPergerakan(this._repository);

  final PergerakanRepository _repository;

  @override
  Future<List<PergerakanLog>> call(int limit) {
    return _repository.getRiwayatPergerakan(limit: limit);
  }
}
