import '../../entities/ticket.dart';
import '../../repositories/ticket_repository.dart';

class GetTicketsByUserUseCase {
  final TicketRepository repository;
  GetTicketsByUserUseCase(this.repository);

  Future<List<Ticket>> call(String userId) =>
      repository.getTicketsByUser(userId);
}
