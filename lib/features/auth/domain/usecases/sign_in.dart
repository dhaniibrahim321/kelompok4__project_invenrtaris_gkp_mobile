import '../../../../core/usecases/usecase.dart';
import '../entities/user_profile.dart';
import '../repositories/auth_repository.dart';

final class SignInParams {
  SignInParams({
    required this.username,
    required this.password,
  });

  final String username;
  final String password;
}

final class SignIn implements UseCase<UserProfile, SignInParams> {
  SignIn(this._repository);

  final AuthRepository _repository;

  @override
  Future<UserProfile> call(SignInParams params) {
    return _repository.signIn(
      username: params.username,
      password: params.password,
    );
  }
}
