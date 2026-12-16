import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

final class SignOut implements UseCase<void, NoParams> {
  SignOut(this._repository);

  final AuthRepository _repository;

  @override
  Future<void> call(NoParams params) {
    return _repository.signOut();
  }
}
