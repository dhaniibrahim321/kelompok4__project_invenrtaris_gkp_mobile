import '../entities/user_profile.dart';

abstract interface class AuthRepository {
  Future<UserProfile> signIn({
    required String username,
    required String password,
  });

  Future<void> signOut();

  Future<UserProfile?> getCurrentProfile();

  Stream<bool> watchAuthState();
}
