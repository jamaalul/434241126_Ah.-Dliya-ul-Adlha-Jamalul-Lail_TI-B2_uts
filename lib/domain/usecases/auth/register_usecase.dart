import '../../repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository repository;
  RegisterUseCase(this.repository);

  Future<bool> call(
          String name, String username, String email, String password) =>
      repository.register(name, username, email, password);
}
