import '../enums/user_role.dart';

class User {
  final String id;
  final String name;
  final String email;
  final String username;
  final String password;
  final UserRole role;
  final String avatarInitials;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.username,
    required this.password,
    required this.role,
    required this.avatarInitials,
  });
}
