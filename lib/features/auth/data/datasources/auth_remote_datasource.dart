import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../../core/config/supabase_config.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_profile_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<UserProfileModel> signIn({
    required String username,
    required String password,
  });

  Future<void> signOut();

  Future<UserProfileModel?> getCurrentProfile();

  Stream<bool> watchAuthState();
}

final class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl([this._client]);

  static const String internalEmailDomain = 'sigkp.local';

  final sb.SupabaseClient? _client;

  sb.SupabaseClient get _supabase => _client ?? SupabaseConfig.client;

  String _resolveLoginEmail(String rawUsername) {
    final normalized = rawUsername.trim().toLowerCase();
    if (normalized.isEmpty) {
      throw ValidationException('Username wajib diisi.');
    }
    if (normalized.contains(' ')) {
      throw ValidationException('Username tidak boleh mengandung spasi.');
    }
    if (normalized.contains('@')) {
      return normalized;
    }
    return '$normalized@$internalEmailDomain';
  }

  Future<UserProfileModel> _fetchProfileById(String userId) async {
    final row = await _supabase
        .from('profiles')
        .select('id, username, nama, role, created_at')
        .eq('id', userId)
        .maybeSingle();

    if (row == null) {
      throw AuthException(
        'Profil akun tidak ditemukan di database. Hubungi admin.',
      );
    }

    return UserProfileModel.fromJson(row);
  }

  @override
  Future<UserProfileModel> signIn({
    required String username,
    required String password,
  }) async {
    if (!SupabaseConfig.isConfigured) {
      throw AuthException(
        SupabaseConfig.configError ?? 'Konfigurasi Supabase belum siap.',
      );
    }

    final email = _resolveLoginEmail(username);
    if (password.isEmpty) {
      throw ValidationException('Password wajib diisi.');
    }

    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw AuthException('Login gagal. Silakan coba kembali.');
      }

      return await _fetchProfileById(user.id);
    } on AppException {
      rethrow;
    } on sb.AuthException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        throw AuthException('Username atau password salah.');
      }
      if (msg.contains('email not confirmed')) {
        throw AuthException('Akun belum dikonfirmasi. Hubungi admin.');
      }
      throw AuthException(e.message, code: e.statusCode);
    } on sb.PostgrestException catch (e) {
      throw ServerException(e.message, code: e.code);
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Failed host lookup')) {
        throw NetworkException();
      }
      throw ServerException('Gagal masuk: $e');
    }
  }

  @override
  Future<void> signOut() async {
    if (!SupabaseConfig.isConfigured) return;
    try {
      await _supabase.auth.signOut();
    } on sb.AuthException catch (e) {
      throw AuthException(e.message, code: e.statusCode);
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Failed host lookup')) {
        throw NetworkException();
      }
      throw ServerException('Gagal keluar dari sesi: $e');
    }
  }

  @override
  Future<UserProfileModel?> getCurrentProfile() async {
    if (!SupabaseConfig.isConfigured) return null;
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;
      return await _fetchProfileById(user.id);
    } on AppException {
      rethrow;
    } on sb.PostgrestException catch (e) {
      throw ServerException(e.message, code: e.code);
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Failed host lookup')) {
        throw NetworkException();
      }
      throw ServerException('Gagal memuat profil: $e');
    }
  }

  @override
  Stream<bool> watchAuthState() {
    if (!SupabaseConfig.isConfigured) {
      return Stream.value(false);
    }
    return _supabase.auth.onAuthStateChange.map(
      (state) => state.session != null,
    );
  }
}
