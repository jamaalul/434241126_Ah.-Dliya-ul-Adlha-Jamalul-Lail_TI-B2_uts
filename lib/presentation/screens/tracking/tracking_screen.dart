import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/main_scaffold.dart';
import '../../../domain/entities/ticket.dart';
import '../../../domain/enums/user_role.dart';
import '../../../domain/enums/ticket_status.dart';

class TrackingScreen extends ConsumerWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final tickets = ref.watch(ticketProvider);
    final theme = Theme.of(context);

    if (user == null) return const SizedBox.shrink();

    final isAdminOrHelpdesk =
        user.role == UserRole.admin || user.role == UserRole.helpdesk;

    return MainScaffold(
      currentPath: '/tracking',
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(AppStrings.tracking,
              style: AppTextStyles.titleLarge
                  .copyWith(color: theme.colorScheme.onSurface)),
        ),
        body: isAdminOrHelpdesk
            ? _AdminTrackingView(
                tickets: tickets
                    .where((t) => t.status != TicketStatus.closed)
                    .toList())
            : _UserTrackingView(
                tickets: tickets
                    .where((t) =>
                        t.createdByUserId == user.id &&
                        (t.status == TicketStatus.open ||
                            t.status == TicketStatus.inProgress))
                    .toList()),
      ),
    );
  }
}

class _UserTrackingView extends StatelessWidget {
  final List<Ticket> tickets;
  const _UserTrackingView({required this.tickets});

  static const List<String> _steps = ['Open', 'In Progress', 'Resolved', 'Closed'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (tickets.isEmpty) {
      return const EmptyState(
        icon: Icons.track_changes_rounded,
        title: 'Tidak ada tiket aktif',
        subtitle: 'Tiket open atau in progress akan tampil di sini.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tickets.length,
      itemBuilder: (context, index) {
        final ticket = tickets[index];
        final currentStep = ticket.status.stepIndex;

        return GestureDetector(
          onTap: () => context.push('/tickets/${ticket.id}'),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: theme.cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: theme.colorScheme.outline.withOpacity(0.5)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ticket.title,
                          style: AppTextStyles.titleMedium
                              .copyWith(color: theme.colorScheme.onSurface)),
                      const SizedBox(height: 4),
                      Text(ticket.category,
                          style: AppTextStyles.bodySmall.copyWith(
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.5))),
                      const SizedBox(height: 20),
                      // Stepper row
                      SizedBox(
                        height: 60,
                        child: Row(
                          children: List.generate(_steps.length, (i) {
                            final isActive = i <= currentStep;
                            final isCurrent = i == currentStep;
                            final isLast = i == _steps.length - 1;
                            return Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        AnimatedContainer(
                                          duration: const Duration(
                                              milliseconds: 300),
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: isActive
                                                ? AppColors.primary
                                                : theme.colorScheme.outline
                                                    .withOpacity(0.3),
                                            shape: BoxShape.circle,
                                            border: isCurrent
                                                ? Border.all(
                                                    color: AppColors.primary,
                                                    width: 3)
                                                : null,
                                          ),
                                          child: Center(
                                            child: isActive
                                                ? const Icon(Icons.check_rounded,
                                                    color: Colors.white,
                                                    size: 14)
                                                : Text('${i + 1}',
                                                    style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 11)),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _steps[i],
                                          style: TextStyle(
                                            color: isActive
                                                ? AppColors.primary
                                                : theme.colorScheme.onSurface
                                                    .withOpacity(0.4),
                                            fontSize: 9,
                                            fontWeight: isCurrent
                                                ? FontWeight.w800
                                                : FontWeight.w500,
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!isLast)
                                    Expanded(
                                      child: Container(
                                        height: 3,
                                        margin:
                                            const EdgeInsets.only(bottom: 20),
                                        color: i < currentStep
                                            ? AppColors.primary
                                            : theme.colorScheme.outline
                                                .withOpacity(0.3),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AdminTrackingView extends StatelessWidget {
  final List<Ticket> tickets;
  const _AdminTrackingView({required this.tickets});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (tickets.isEmpty) {
      return const EmptyState(
        icon: Icons.track_changes_rounded,
        title: 'Tidak ada tiket aktif',
        subtitle: 'Semua tiket sudah ditutup.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tickets.length,
      itemBuilder: (context, index) {
        final ticket = tickets[index];
        return GestureDetector(
          onTap: () => context.push('/tickets/${ticket.id}'),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.cardTheme.color,
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ticket.title,
                          style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text(ticket.category,
                          style: AppTextStyles.bodySmall.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withOpacity(0.5))),
                    ],
                  ),
                ),
                StatusBadge(status: ticket.status),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded,
                    color: theme.colorScheme.onSurface.withOpacity(0.3)),
              ],
            ),
          ),
        );
      },
    );
  }
}
