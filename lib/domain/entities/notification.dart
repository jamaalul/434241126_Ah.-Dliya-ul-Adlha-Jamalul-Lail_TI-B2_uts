class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final bool isRead;
  final String ticketId;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.isRead,
    required this.ticketId,
    required this.createdAt,
  });

  AppNotification copyWith({
    String? id,
    String? userId,
    String? title,
    String? body,
    bool? isRead,
    String? ticketId,
    DateTime? createdAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      isRead: isRead ?? this.isRead,
      ticketId: ticketId ?? this.ticketId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
