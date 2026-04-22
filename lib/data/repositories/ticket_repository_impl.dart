import '../../domain/entities/ticket.dart';
import '../../domain/entities/comment.dart';
import '../../domain/enums/ticket_status.dart';
import '../../domain/repositories/ticket_repository.dart';
import '../mock/mock_tickets.dart';

class TicketRepositoryImpl implements TicketRepository {
  final List<Ticket> _tickets = List.from(mockTickets);

  @override
  Future<List<Ticket>> getAllTickets() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.from(_tickets)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<Ticket>> getTicketsByUser(String userId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _tickets
        .where((t) => t.createdByUserId == userId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<Ticket?> getTicketById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _tickets.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> createTicket(Ticket ticket) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _tickets.insert(0, ticket);
  }

  @override
  Future<void> updateTicketStatus(String ticketId, TicketStatus status) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = _tickets.indexWhere((t) => t.id == ticketId);
    if (index != -1) {
      _tickets[index] = _tickets[index].copyWith(
        status: status,
        updatedAt: DateTime.now(),
      );
    }
  }

  @override
  Future<void> assignTicket(String ticketId, String helpdeskUserId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = _tickets.indexWhere((t) => t.id == ticketId);
    if (index != -1) {
      _tickets[index] = _tickets[index].copyWith(
        assignedToUserId: helpdeskUserId,
        updatedAt: DateTime.now(),
      );
    }
  }

  @override
  Future<void> addComment(Comment comment) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = _tickets.indexWhere((t) => t.id == comment.ticketId);
    if (index != -1) {
      final updatedComments = List<Comment>.from(_tickets[index].comments)
        ..add(comment);
      _tickets[index] = _tickets[index].copyWith(
        comments: updatedComments,
        updatedAt: DateTime.now(),
      );
    }
  }
}
