import '../../domain/entities/user.dart';
import '../../domain/enums/user_role.dart';
import '../../domain/repositories/auth_repository.dart';
import '../mock/mock_users.dart';

class AuthRepositoryImpl implements AuthRepository {
  final List<User> _users = List.from(mockUsers);

  @override
  Future<User?> login(String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 400));
    try {
      return _users.firstWhere(
        (u) => u.username == username && u.password == password,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<bool> register(
      String name, String username, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final exists = _users.any((u) => u.username == username || u.email == email);
    if (exists) return false;
    final initials = name.trim().split(' ').map((w) => w[0].toUpperCase()).take(2).join();
    _users.add(User(
      id: 'u${_users.length + 1}',
      name: name,
      email: email,
      username: username,
      password: password,
      role: UserRole.user,
      avatarInitials: initials,
    ));
    return true;
  }

  @override
  Future<bool> resetPassword(String email) async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }
}
