import '../../domain/entities/notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../mock/mock_notifications.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final List<AppNotification> _notifications = List.from(mockNotifications);

  @override
  Future<List<AppNotification>> getNotificationsByUser(String userId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _notifications.where((n) => n.userId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
  }
}
