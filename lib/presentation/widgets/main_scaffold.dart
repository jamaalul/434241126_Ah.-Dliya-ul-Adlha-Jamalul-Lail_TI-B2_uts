import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/enums/user_role.dart';
import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';

class MainScaffold extends ConsumerWidget {
  final Widget child;
  final String currentPath;

  const MainScaffold({
    super.key,
    required this.child,
    required this.currentPath,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final unreadCount = ref.watch(notificationProvider).where((n) => !n.isRead).length;
    if (user == null) return child;

    final isAdminOrHelpdesk =
        user.role == UserRole.admin || user.role == UserRole.helpdesk;

    final List<_NavItem> items = isAdminOrHelpdesk
        ? [
            _NavItem('/dashboard', Icons.dashboard_rounded, Icons.dashboard_outlined, 'Dashboard'),
            _NavItem('/tickets', Icons.confirmation_number_rounded, Icons.confirmation_number_outlined, 'Tiket'),
            _NavItem('/notifications', Icons.notifications_rounded, Icons.notifications_outlined, 'Notifikasi', badge: unreadCount),
            _NavItem('/history', Icons.history_rounded, Icons.history_outlined, 'Riwayat'),
            _NavItem('/tracking', Icons.track_changes_rounded, Icons.track_changes_outlined, 'Tracking'),
            _NavItem('/profile', Icons.person_rounded, Icons.person_outlined, 'Profil'),
          ]
        : [
            _NavItem('/dashboard', Icons.dashboard_rounded, Icons.dashboard_outlined, 'Dashboard'),
            _NavItem('/tickets', Icons.confirmation_number_rounded, Icons.confirmation_number_outlined, 'Tiket Saya'),
            _NavItem('/notifications', Icons.notifications_rounded, Icons.notifications_outlined, 'Notifikasi', badge: unreadCount),
            _NavItem('/profile', Icons.person_rounded, Icons.person_outlined, 'Profil'),
          ];

    final currentIndex = items.indexWhere((item) => currentPath.startsWith(item.path));

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex < 0 ? 0 : currentIndex,
        onDestinationSelected: (i) => context.go(items[i].path),
        destinations: items.map((item) {
          return NavigationDestination(
            icon: item.badge > 0
                ? Badge.count(count: item.badge, child: Icon(item.inactiveIcon))
                : Icon(item.inactiveIcon),
            selectedIcon: item.badge > 0
                ? Badge.count(count: item.badge, child: Icon(item.activeIcon))
                : Icon(item.activeIcon),
            label: item.label,
          );
        }).toList(),
      ),
    );
  }
}

class _NavItem {
  final String path;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;
  final int badge;

  const _NavItem(this.path, this.activeIcon, this.inactiveIcon, this.label,
      {this.badge = 0});
}
