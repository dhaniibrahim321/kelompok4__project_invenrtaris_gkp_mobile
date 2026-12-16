import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/get_current_profile.dart';
import '../../domain/usecases/sign_in.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/watch_auth_state.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required SignIn signInUseCase,
    required SignOut signOutUseCase,
    required GetCurrentProfile getCurrentProfileUseCase,
    required WatchAuthState watchAuthStateUseCase,
  })  : _signIn = signInUseCase,
        _signOut = signOutUseCase,
        _getCurrentProfile = getCurrentProfileUseCase,
        _watchAuthState = watchAuthStateUseCase;

  final SignIn _signIn;
  final SignOut _signOut;
  final GetCurrentProfile _getCurrentProfile;
  final WatchAuthState _watchAuthState;

  StreamSubscription<bool>? _authSub;
  bool _disposed = false;

  UserProfile? _user;
  bool _isInitializing = true;
  bool _isLoading = false;
  String? _errorMessage;

  UserProfile? get user => _user;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isStaf => _user?.isStaf ?? false;
  String get role => _user?.role ?? '';

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> initialize() async {
    _isInitializing = true;
    _errorMessage = null;
    _safeNotify();

    try {
      _user = await _getCurrentProfile(NoParams());
    } on Failure catch (e) {
      _user = null;
      _errorMessage = e.message;
    } catch (_) {
      _user = null;
    } finally {
      _isInitializing = false;
      _safeNotify();
    }

    await _authSub?.cancel();
    _authSub = _watchAuthState().listen((signedIn) async {
      if (!signedIn) {
        if (_user != null) {
          _user = null;
          _safeNotify();
        }
        return;
      }

      if (_user == null && !_isLoading) {
        await refreshProfile();
      }
    });
  }

  Future<void> refreshProfile() async {
    try {
      _user = await _getCurrentProfile(NoParams());
      _safeNotify();
    } on Failure catch (e) {
      _errorMessage = e.message;
      _safeNotify();
    }
  }

  Future<bool> signIn({
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    try {
      _user = await _signIn(
        SignInParams(username: username, password: password),
      );
      return true;
    } on Failure catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    try {
      await _signOut(NoParams());
      _user = null;
    } on Failure catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _safeNotify();
  }

  @override
  void dispose() {
    _disposed = true;
    _authSub?.cancel();
    super.dispose();
  }
}
