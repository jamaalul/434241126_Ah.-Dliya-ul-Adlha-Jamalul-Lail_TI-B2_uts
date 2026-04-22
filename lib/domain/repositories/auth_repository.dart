import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> login(String username, String password);
  Future<void> logout();
  Future<bool> register(
      String name, String username, String email, String password);
  Future<bool> resetPassword(String email);
}
