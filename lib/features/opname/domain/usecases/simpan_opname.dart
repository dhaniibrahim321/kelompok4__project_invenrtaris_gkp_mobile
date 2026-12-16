import '../../../../core/usecases/usecase.dart';
import '../entities/simpan_opname_params.dart';
import '../repositories/opname_repository.dart';

class SimpanOpname implements UseCase<void, SimpanOpnameParams> {
  const SimpanOpname(this._repository);

  final OpnameRepository _repository;

  @override
  Future<void> call(SimpanOpnameParams params) {
    return _repository.simpanOpname(params);
  }
}
