import '../../entities/ticket.dart';
import '../../repositories/ticket_repository.dart';

class GetTicketsUseCase {
  final TicketRepository repository;
  GetTicketsUseCase(this.repository);

  Future<List<Ticket>> call() => repository.getAllTickets();
}
