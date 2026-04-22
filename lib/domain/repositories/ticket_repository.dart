import '../entities/ticket.dart';
import '../entities/comment.dart';
import '../enums/ticket_status.dart';

abstract class TicketRepository {
  Future<List<Ticket>> getAllTickets();
  Future<List<Ticket>> getTicketsByUser(String userId);
  Future<Ticket?> getTicketById(String id);
  Future<void> createTicket(Ticket ticket);
  Future<void> updateTicketStatus(String ticketId, TicketStatus status);
  Future<void> assignTicket(String ticketId, String helpdeskUserId);
  Future<void> addComment(Comment comment);
}
