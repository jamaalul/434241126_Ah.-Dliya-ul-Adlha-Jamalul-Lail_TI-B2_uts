import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../domain/entities/notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../domain/usecases/notification/get_notifications_usecase.dart';
import '../../domain/usecases/notification/mark_notification_read_usecase.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepositoryImpl(),
);

final getNotificationsUseCaseProvider = Provider(
  (ref) => GetNotificationsUseCase(ref.read(notificationRepositoryProvider)),
);
final markNotificationReadUseCaseProvider = Provider(
  (ref) =>
      MarkNotificationReadUseCase(ref.read(notificationRepositoryProvider)),
);

class NotificationNotifier extends StateNotifier<List<AppNotification>> {
  final GetNotificationsUseCase _getNotifications;
  final MarkNotificationReadUseCase _markRead;

  NotificationNotifier({
    required GetNotificationsUseCase getNotifications,
    required MarkNotificationReadUseCase markRead,
  })  : _getNotifications = getNotifications,
        _markRead = markRead,
        super([]);

  Future<void> loadNotifications(String userId) async {
    final notifications = await _getNotifications(userId);
    state = notifications;
  }

  Future<void> markAsRead(String notificationId) async {
    await _markRead(notificationId);
    state = state.map((n) {
      if (n.id == notificationId) return n.copyWith(isRead: true);
      return n;
    }).toList();
  }

  Future<void> markAllAsRead() async {
    for (final n in state.where((n) => !n.isRead)) {
      await _markRead(n.id);
    }
    state = state.map((n) => n.copyWith(isRead: true)).toList();
  }

  int get unreadCount => state.where((n) => !n.isRead).length;
}

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, List<AppNotification>>(
  (ref) => NotificationNotifier(
    getNotifications: ref.read(getNotificationsUseCaseProvider),
    markRead: ref.read(markNotificationReadUseCaseProvider),
  ),
);

final unreadCountProvider = Provider<int>((ref) {
  return ref.watch(notificationProvider.notifier).unreadCount;
});
