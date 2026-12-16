import '../../../../core/usecases/usecase.dart';
import '../entities/user_profile.dart';
import '../repositories/auth_repository.dart';

final class GetCurrentProfile implements UseCase<UserProfile?, NoParams> {
  GetCurrentProfile(this._repository);

  final AuthRepository _repository;

  @override
  Future<UserProfile?> call(NoParams params) {
    return _repository.getCurrentProfile();
  }
}
