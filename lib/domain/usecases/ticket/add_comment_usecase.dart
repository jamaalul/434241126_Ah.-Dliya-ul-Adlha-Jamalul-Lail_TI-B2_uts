import '../../entities/comment.dart';
import '../../repositories/ticket_repository.dart';

class AddCommentUseCase {
  final TicketRepository repository;
  AddCommentUseCase(this.repository);

  Future<void> call(Comment comment) => repository.addComment(comment);
}
