import '../../../../core/usecases/usecase.dart';
import '../entities/opname_kloter_option.dart';
import '../repositories/opname_repository.dart';

class GetKloterOpnameOptions
    implements UseCase<List<OpnameKloterOption>, String?> {
  const GetKloterOpnameOptions(this._repository);

  final OpnameRepository _repository;

  @override
  Future<List<OpnameKloterOption>> call(String? query) {
    return _repository.getKloterOptions(query: query);
  }
}
