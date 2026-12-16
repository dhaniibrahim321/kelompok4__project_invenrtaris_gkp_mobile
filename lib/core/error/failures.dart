import 'exceptions.dart';

/// Objek kegagalan terstandar untuk Domain & Presentation Layer (Pure Dart).
sealed class Failure {
  const Failure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}

final class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code});
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Tidak dapat terhubung ke server. Periksa koneksi Anda.',
  ]);
}

/// Memetakan exception dari Data Layer menjadi [Failure] yang ramah pengguna.
Failure mapExceptionToFailure(Object error) {
  if (error is Failure) return error;
  if (error is AuthException) {
    return AuthFailure(error.message, code: error.code);
  }
  if (error is ValidationException) {
    return ValidationFailure(error.message, code: error.code);
  }
  if (error is NetworkException) {
    return NetworkFailure(error.message);
  }
  if (error is ServerException) {
    return ServerFailure(error.message, code: error.code);
  }
  return ServerFailure(error.toString());
}
