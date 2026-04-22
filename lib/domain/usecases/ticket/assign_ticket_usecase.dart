import '../../repositories/ticket_repository.dart';

class AssignTicketUseCase {
  final TicketRepository repository;
  AssignTicketUseCase(this.repository);

  Future<void> call(String ticketId, String helpdeskUserId) =>
      repository.assignTicket(ticketId, helpdeskUserId);
}
