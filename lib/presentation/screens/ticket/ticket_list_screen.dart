import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../widgets/ticket_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/main_scaffold.dart';
import '../../../domain/enums/user_role.dart';
import '../../../domain/enums/ticket_status.dart';
import '../../../domain/entities/ticket.dart';

class TicketListScreen extends ConsumerStatefulWidget {
  const TicketListScreen({super.key});

  @override
  ConsumerState<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends ConsumerState<TicketListScreen> {
  TicketStatus? _selectedFilter;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final allTickets = ref.watch(ticketProvider);
    final theme = Theme.of(context);

    if (user == null) return const SizedBox.shrink();

    final isAdminOrHelpdesk =
        user.role == UserRole.admin || user.role == UserRole.helpdesk;

    // Role filter
    List<Ticket> roleFiltered = isAdminOrHelpdesk
        ? allTickets
        : allTickets.where((t) => t.createdByUserId == user.id).toList();

    // Status filter
    final displayed = _selectedFilter == null
        ? roleFiltered
        : roleFiltered.where((t) => t.status == _selectedFilter).toList();

    return MainScaffold(
      currentPath: '/tickets',
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(isAdminOrHelpdesk ? AppStrings.allTickets : AppStrings.myTickets,
              style: AppTextStyles.titleLarge.copyWith(color: theme.colorScheme.onSurface)),
          actions: [
            if (user.role == UserRole.user)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilledButton.icon(
                  onPressed: () => context.push('/tickets/create'),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Buat'),
                  style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
                ),
              ),
          ],
        ),
        body: Column(
          children: [
            // Filter chips
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  _FilterChip(
                    label: 'Semua',
                    isSelected: _selectedFilter == null,
                    onTap: () => setState(() => _selectedFilter = null),
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  ...TicketStatus.values.map((s) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _FilterChip(
                          label: s.label,
                          isSelected: _selectedFilter == s,
                          onTap: () => setState(() => _selectedFilter = s),
                          color: _statusColor(s),
                        ),
                      )),
                ],
              ),
            ),
            // Ticket count summary
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text(
                    '${displayed.length} tiket',
                    style: AppTextStyles.bodySmall.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.5)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: displayed.isEmpty
                  ? EmptyState(
                      icon: Icons.inbox_rounded,
                      title: AppStrings.noTickets,
                      subtitle: _selectedFilter == null
                          ? 'Belum ada tiket yang dibuat.'
                          : 'Tidak ada tiket dengan status ${_selectedFilter!.label}.',
                    )
                  : RefreshIndicator(
                      onRefresh: () async {
                        if (isAdminOrHelpdesk) {
                          await ref.read(ticketProvider.notifier).loadAllTickets();
                        } else {
                          await ref.read(ticketProvider.notifier).loadUserTickets(user.id);
                        }
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 80),
                        itemCount: displayed.length,
                        itemBuilder: (context, index) =>
                            TicketCard(ticket: displayed[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(TicketStatus s) {
    switch (s) {
      case TicketStatus.open:
        return AppColors.statusOpen;
      case TicketStatus.inProgress:
        return AppColors.statusInProgress;
      case TicketStatus.resolved:
        return AppColors.statusResolved;
      case TicketStatus.closed:
        return AppColors.statusClosed;
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : color.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            color: isSelected ? Colors.white : color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
