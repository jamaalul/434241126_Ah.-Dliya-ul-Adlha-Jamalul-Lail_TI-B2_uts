import '../../domain/entities/user.dart';
import '../../domain/enums/user_role.dart';

final List<User> mockUsers = [
  const User(
    id: 'u1',
    name: 'Andi Admin',
    email: 'admin@helpdesk.com',
    username: 'admin',
    password: 'admin123',
    role: UserRole.admin,
    avatarInitials: 'AA',
  ),
  const User(
    id: 'u2',
    name: 'Hesti Helpdesk',
    email: 'helpdesk@helpdesk.com',
    username: 'helpdesk',
    password: 'help123',
    role: UserRole.helpdesk,
    avatarInitials: 'HH',
  ),
  const User(
    id: 'u3',
    name: 'Budi User',
    email: 'budi@user.com',
    username: 'user',
    password: 'user123',
    role: UserRole.user,
    avatarInitials: 'BU',
  ),
  const User(
    id: 'u4',
    name: 'Sari Helpdesk',
    email: 'sari@helpdesk.com',
    username: 'sari',
    password: 'sari123',
    role: UserRole.helpdesk,
    avatarInitials: 'SH',
  ),
];
