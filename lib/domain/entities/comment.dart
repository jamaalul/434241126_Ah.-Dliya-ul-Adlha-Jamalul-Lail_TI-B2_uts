class Comment {
  final String id;
  final String ticketId;
  final String authorId;
  final String content;
  final DateTime createdAt;

  const Comment({
    required this.id,
    required this.ticketId,
    required this.authorId,
    required this.content,
    required this.createdAt,
  });
}
