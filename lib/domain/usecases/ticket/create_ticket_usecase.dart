import '../../entities/ticket.dart';
import '../../repositories/ticket_repository.dart';

class CreateTicketUseCase {
  final TicketRepository repository;
  CreateTicketUseCase(this.repository);

  Future<void> call(Ticket ticket) => repository.createTicket(ticket);
}
