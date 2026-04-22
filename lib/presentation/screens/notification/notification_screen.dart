import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/main_scaffold.dart';
import '../../../core/utils/date_formatter.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authProvider);
      if (user != null) {
        ref.read(notificationProvider.notifier).loadNotifications(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(notificationProvider);
    final theme = Theme.of(context);
    final user = ref.watch(authProvider);

    final userNotifs = user != null
        ? notifications.where((n) => n.userId == user.id).toList()
        : notifications;

    return MainScaffold(
      currentPath: '/notifications',
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(AppStrings.notifications,
              style: AppTextStyles.titleLarge.copyWith(color: theme.colorScheme.onSurface)),
          actions: [
            if (userNotifs.any((n) => !n.isRead))
              TextButton.icon(
                onPressed: () => ref.read(notificationProvider.notifier).markAllAsRead(),
                icon: const Icon(Icons.done_all_rounded, size: 18),
                label: const Text('Tandai Semua'),
              ),
          ],
        ),
        body: userNotifs.isEmpty
            ? const EmptyState(
                icon: Icons.notifications_none_rounded,
                title: AppStrings.noNotifications,
                subtitle: 'Tidak ada notifikasi untuk saat ini.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: userNotifs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final notif = userNotifs[index];
                  return GestureDetector(
                    onTap: () async {
                      await ref
                          .read(notificationProvider.notifier)
                          .markAsRead(notif.id);
                      if (!mounted) return;
                      context.push('/tickets/${notif.ticketId}');
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: notif.isRead
                            ? theme.cardTheme.color
                            : AppColors.primary.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: notif.isRead
                              ? theme.colorScheme.outline.withOpacity(0.5)
                              : AppColors.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          // Left color indicator for unread
                          Container(
                            width: 4,
                            height: 80,
                            decoration: BoxDecoration(
                              color: notif.isRead
                                  ? Colors.transparent
                                  : AppColors.primary,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(14),
                                bottomLeft: Radius.circular(14),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              notif.isRead
                                  ? Icons.notifications_none_rounded
                                  : Icons.notifications_active_rounded,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          notif.title,
                                          style: AppTextStyles.bodyMedium.copyWith(
                                            fontWeight: notif.isRead
                                                ? FontWeight.w500
                                                : FontWeight.w700,
                                            color: theme.colorScheme.onSurface,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (!notif.isRead)
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: AppColors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    notif.body,
                                    style: AppTextStyles.bodySmall.copyWith(
                                        color: theme.colorScheme.onSurface.withOpacity(0.6)),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    DateFormatter.formatRelative(notif.createdAt),
                                    style: AppTextStyles.labelSmall.copyWith(
                                        color: theme.colorScheme.onSurface.withOpacity(0.4)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(Icons.chevron_right_rounded,
                              color: theme.colorScheme.onSurface.withOpacity(0.3)),
                          const SizedBox(width: 8),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
