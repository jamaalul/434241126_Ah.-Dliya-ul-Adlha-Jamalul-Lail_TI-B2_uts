import '../../repositories/ticket_repository.dart';
import '../../enums/ticket_status.dart';

class UpdateTicketStatusUseCase {
  final TicketRepository repository;
  UpdateTicketStatusUseCase(this.repository);

  Future<void> call(String ticketId, TicketStatus status) =>
      repository.updateTicketStatus(ticketId, status);
}
