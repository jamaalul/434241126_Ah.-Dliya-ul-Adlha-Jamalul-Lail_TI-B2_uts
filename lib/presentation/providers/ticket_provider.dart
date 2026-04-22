import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/ticket_repository_impl.dart';
import '../../domain/entities/ticket.dart';
import '../../domain/entities/comment.dart';
import '../../domain/enums/ticket_status.dart';
import '../../domain/repositories/ticket_repository.dart';
import '../../domain/usecases/ticket/get_tickets_usecase.dart';
import '../../domain/usecases/ticket/get_tickets_by_user_usecase.dart';
import '../../domain/usecases/ticket/get_ticket_by_id_usecase.dart';
import '../../domain/usecases/ticket/create_ticket_usecase.dart';
import '../../domain/usecases/ticket/update_ticket_status_usecase.dart';
import '../../domain/usecases/ticket/assign_ticket_usecase.dart';
import '../../domain/usecases/ticket/add_comment_usecase.dart';

final ticketRepositoryProvider = Provider<TicketRepository>(
  (ref) => TicketRepositoryImpl(),
);

final getTicketsUseCaseProvider = Provider(
  (ref) => GetTicketsUseCase(ref.read(ticketRepositoryProvider)),
);
final getTicketsByUserUseCaseProvider = Provider(
  (ref) => GetTicketsByUserUseCase(ref.read(ticketRepositoryProvider)),
);
final getTicketByIdUseCaseProvider = Provider(
  (ref) => GetTicketByIdUseCase(ref.read(ticketRepositoryProvider)),
);
final createTicketUseCaseProvider = Provider(
  (ref) => CreateTicketUseCase(ref.read(ticketRepositoryProvider)),
);
final updateTicketStatusUseCaseProvider = Provider(
  (ref) => UpdateTicketStatusUseCase(ref.read(ticketRepositoryProvider)),
);
final assignTicketUseCaseProvider = Provider(
  (ref) => AssignTicketUseCase(ref.read(ticketRepositoryProvider)),
);
final addCommentUseCaseProvider = Provider(
  (ref) => AddCommentUseCase(ref.read(ticketRepositoryProvider)),
);

class TicketNotifier extends StateNotifier<List<Ticket>> {
  final GetTicketsUseCase _getTickets;
  final GetTicketsByUserUseCase _getTicketsByUser;
  final CreateTicketUseCase _createTicket;
  final UpdateTicketStatusUseCase _updateStatus;
  final AssignTicketUseCase _assignTicket;
  final AddCommentUseCase _addComment;

  bool isLoading = false;

  TicketNotifier({
    required GetTicketsUseCase getTickets,
    required GetTicketsByUserUseCase getTicketsByUser,
    required CreateTicketUseCase createTicket,
    required UpdateTicketStatusUseCase updateStatus,
    required AssignTicketUseCase assignTicket,
    required AddCommentUseCase addComment,
  })  : _getTickets = getTickets,
        _getTicketsByUser = getTicketsByUser,
        _createTicket = createTicket,
        _updateStatus = updateStatus,
        _assignTicket = assignTicket,
        _addComment = addComment,
        super([]) {
    loadAllTickets();
  }

  Future<void> loadAllTickets() async {
    isLoading = true;
    state = state;
    final tickets = await _getTickets();
    isLoading = false;
    state = tickets;
  }

  Future<void> loadUserTickets(String userId) async {
    isLoading = true;
    state = state;
    final tickets = await _getTicketsByUser(userId);
    isLoading = false;
    state = tickets;
  }

  Future<void> createTicket(Ticket ticket) async {
    await _createTicket(ticket);
    await loadAllTickets();
  }

  Future<void> updateStatus(String ticketId, TicketStatus status) async {
    await _updateStatus(ticketId, status);
    final updated = state.map((t) {
      if (t.id == ticketId) {
        return t.copyWith(status: status, updatedAt: DateTime.now());
      }
      return t;
    }).toList();
    state = updated;
  }

  Future<void> assignTicket(String ticketId, String helpdeskUserId) async {
    await _assignTicket(ticketId, helpdeskUserId);
    final updated = state.map((t) {
      if (t.id == ticketId) {
        return t.copyWith(
            assignedToUserId: helpdeskUserId, updatedAt: DateTime.now());
      }
      return t;
    }).toList();
    state = updated;
  }

  Future<void> addComment(Comment comment) async {
    await _addComment(comment);
    final updated = state.map((t) {
      if (t.id == comment.ticketId) {
        final updatedComments = List<Comment>.from(t.comments)..add(comment);
        return t.copyWith(comments: updatedComments, updatedAt: DateTime.now());
      }
      return t;
    }).toList();
    state = updated;
  }

  Ticket? getTicketById(String id) {
    try {
      return state.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}

final ticketProvider = StateNotifierProvider<TicketNotifier, List<Ticket>>(
  (ref) => TicketNotifier(
    getTickets: ref.read(getTicketsUseCaseProvider),
    getTicketsByUser: ref.read(getTicketsByUserUseCaseProvider),
    createTicket: ref.read(createTicketUseCaseProvider),
    updateStatus: ref.read(updateTicketStatusUseCaseProvider),
    assignTicket: ref.read(assignTicketUseCaseProvider),
    addComment: ref.read(addCommentUseCaseProvider),
  ),
);
