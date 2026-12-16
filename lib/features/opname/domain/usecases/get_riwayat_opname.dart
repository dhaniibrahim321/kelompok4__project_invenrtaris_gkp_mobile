import '../../../../core/usecases/usecase.dart';
import '../entities/opname_record.dart';
import '../repositories/opname_repository.dart';

class GetRiwayatOpname implements UseCase<List<OpnameRecord>, String?> {
  const GetRiwayatOpname(this._repository);

  final OpnameRepository _repository;

  @override
  Future<List<OpnameRecord>> call(String? status) {
    return _repository.getRiwayatOpname(status: status);
  }
}
