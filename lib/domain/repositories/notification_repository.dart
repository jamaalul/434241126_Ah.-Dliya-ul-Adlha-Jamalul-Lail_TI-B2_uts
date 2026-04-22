import '../entities/notification.dart';

abstract class NotificationRepository {
  Future<List<AppNotification>> getNotificationsByUser(String userId);
  Future<void> markAsRead(String notificationId);
}
