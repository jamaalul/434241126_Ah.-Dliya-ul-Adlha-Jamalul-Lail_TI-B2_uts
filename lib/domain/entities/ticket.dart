import '../enums/ticket_status.dart';
import '../enums/ticket_priority.dart';
import 'comment.dart';

class Ticket {
  final String id;
  final String title;
  final String description;
  final String category;
  final TicketStatus status;
  final TicketPriority priority;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdByUserId;
  final String? assignedToUserId;
  final String? attachmentUrl;
  final List<Comment> comments;

  const Ticket({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
    required this.createdByUserId,
    this.assignedToUserId,
    this.attachmentUrl,
    this.comments = const [],
  });

  Ticket copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    TicketStatus? status,
    TicketPriority? priority,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdByUserId,
    String? assignedToUserId,
    String? attachmentUrl,
    List<Comment>? comments,
  }) {
    return Ticket(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      assignedToUserId: assignedToUserId ?? this.assignedToUserId,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      comments: comments ?? this.comments,
    );
  }
}
