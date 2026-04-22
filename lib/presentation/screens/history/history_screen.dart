import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/main_scaffold.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/enums/user_role.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final tickets = ref.watch(ticketProvider);
    final theme = Theme.of(context);

    if (user == null) return const SizedBox.shrink();

    final isAdminOrHelpdesk =
        user.role == UserRole.admin || user.role == UserRole.helpdesk;

    // Build timeline events: ticket creation + each comment
    final timelineEvents = <_HistoryEvent>[];
    for (final ticket in tickets) {
      if (!isAdminOrHelpdesk && ticket.createdByUserId != user.id) continue;
      // Ticket created event
      timelineEvents.add(_HistoryEvent(
        ticketId: ticket.id,
        ticketTitle: ticket.title,
        description: 'Tiket dibuat',
        actor: _actorName(ticket.createdByUserId),
        timestamp: ticket.createdAt,
        type: _EventType.created,
      ));
      // Comment events
      for (final comment in ticket.comments) {
        timelineEvents.add(_HistoryEvent(
          ticketId: ticket.id,
          ticketTitle: ticket.title,
          description: 'Komentar: "${comment.content.length > 60 ? comment.content.substring(0, 60) + "..." : comment.content}"',
          actor: _actorName(comment.authorId),
          timestamp: comment.createdAt,
          type: _EventType.comment,
        ));
      }
    }

    timelineEvents.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return MainScaffold(
      currentPath: '/history',
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(AppStrings.history,
              style: AppTextStyles.titleLarge.copyWith(color: theme.colorScheme.onSurface)),
        ),
        body: timelineEvents.isEmpty
            ? const EmptyState(
                icon: Icons.history_rounded,
                title: 'Belum ada riwayat',
                subtitle: 'Riwayat aktivitas tiket akan muncul di sini.',
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: timelineEvents.length,
                itemBuilder: (context, index) {
                  final event = timelineEvents[index];
                  final isLast = index == timelineEvents.length - 1;
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Timeline line
                        Column(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: event.type == _EventType.created
                                    ? AppColors.primary.withOpacity(0.15)
                                    : AppColors.secondary.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                event.type == _EventType.created
                                    ? Icons.add_circle_outline_rounded
                                    : Icons.chat_bubble_outline_rounded,
                                size: 18,
                                color: event.type == _EventType.created
                                    ? AppColors.primary
                                    : AppColors.secondary,
                              ),
                            ),
                            if (!isLast)
                              Expanded(
                                child: Container(
                                  width: 2,
                                  color: theme.colorScheme.outline.withOpacity(0.3),
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: theme.cardTheme.color,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: theme.colorScheme.outline.withOpacity(0.5)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          event.ticketTitle,
                                          style: AppTextStyles.bodyMedium.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: theme.colorScheme.onSurface),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    event.description,
                                    style: AppTextStyles.bodySmall.copyWith(
                                        color: theme.colorScheme.onSurface.withOpacity(0.7)),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(Icons.person_outline_rounded,
                                          size: 14,
                                          color:
                                              theme.colorScheme.onSurface.withOpacity(0.4)),
                                      const SizedBox(width: 4),
                                      Text(event.actor,
                                          style: AppTextStyles.labelSmall.copyWith(
                                              color:
                                                  theme.colorScheme.onSurface.withOpacity(0.5))),
                                      const Spacer(),
                                      Icon(Icons.access_time_rounded,
                                          size: 14,
                                          color:
                                              theme.colorScheme.onSurface.withOpacity(0.4)),
                                      const SizedBox(width: 4),
                                      Text(DateFormatter.formatRelative(event.timestamp),
                                          style: AppTextStyles.labelSmall.copyWith(
                                              color:
                                                  theme.colorScheme.onSurface.withOpacity(0.5))),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  String _actorName(String userId) {
    const names = {
      'u1': 'Andi Admin',
      'u2': 'Hesti Helpdesk',
      'u3': 'Budi User',
      'u4': 'Sari Helpdesk',
    };
    return names[userId] ?? 'Unknown';
  }
}

enum _EventType { created, comment }

class _HistoryEvent {
  final String ticketId;
  final String ticketTitle;
  final String description;
  final String actor;
  final DateTime timestamp;
  final _EventType type;

  const _HistoryEvent({
    required this.ticketId,
    required this.ticketTitle,
    required this.description,
    required this.actor,
    required this.timestamp,
    required this.type,
  });
}
