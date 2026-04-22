import '../../entities/ticket.dart';
import '../../repositories/ticket_repository.dart';

class GetTicketByIdUseCase {
  final TicketRepository repository;
  GetTicketByIdUseCase(this.repository);

  Future<Ticket?> call(String id) => repository.getTicketById(id);
}
