import '../repositories/auth_repository.dart';

final class WatchAuthState {
  WatchAuthState(this._repository);

  final AuthRepository _repository;

  Stream<bool> call() => _repository.watchAuthState();
}
