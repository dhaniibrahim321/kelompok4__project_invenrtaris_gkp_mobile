import '../../../../core/error/failures.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

final class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<UserProfile> signIn({
    required String username,
    required String password,
  }) async {
    try {
      return await _remoteDataSource.signIn(
        username: username,
        password: password,
      );
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _remoteDataSource.signOut();
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<UserProfile?> getCurrentProfile() async {
    try {
      return await _remoteDataSource.getCurrentProfile();
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Stream<bool> watchAuthState() {
    return _remoteDataSource.watchAuthState();
  }
}
