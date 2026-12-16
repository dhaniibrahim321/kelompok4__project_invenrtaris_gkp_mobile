/// Kontrak dasar untuk seluruh UseCase di Domain Layer (Pure Dart).
/// Setiap aksi bisnis wajib memiliki 1 class UseCase yang mengimplementasikan
/// interface ini agar Presentation Layer (Provider) tetap terpisah dari Data Layer.
abstract interface class UseCase<T, Params> {
  Future<T> call(Params params);
}

/// Parameter kosong untuk UseCase yang tidak membutuhkan argumen.
final class NoParams {
  const NoParams();
}
