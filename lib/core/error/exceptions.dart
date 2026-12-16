/// Exception dasar aplikasi (Pure Dart — tidak bergantung pada Flutter/Supabase).
/// Digunakan di Data Layer (`datasources/`) sebelum dipetakan menjadi [Failure]
/// oleh `repositories/` (`*_repository_impl.dart`).
sealed class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() =>
      code != null ? '$runtimeType($code): $message' : '$runtimeType: $message';
}

final class ServerException extends AppException {
  const ServerException(super.message, {super.code});
}

final class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

final class ValidationException extends AppException {
  const ValidationException(super.message, {super.code});
}

final class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Koneksi internet bermasalah. Periksa jaringan Anda.',
  ]);
}
