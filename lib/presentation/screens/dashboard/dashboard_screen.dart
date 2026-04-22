import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/stats_card.dart';
import '../../widgets/ticket_card.dart';
import '../../widgets/main_scaffold.dart';
import '../../../domain/enums/user_role.dart';
import '../../../domain/enums/ticket_status.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authProvider);
      if (user != null) {
        ref.read(notificationProvider.notifier).loadNotifications(user.id);
        if (user.role == UserRole.user) {
          ref.read(ticketProvider.notifier).loadUserTickets(user.id);
        } else {
          ref.read(ticketProvider.notifier).loadAllTickets();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final tickets = ref.watch(ticketProvider);
    final theme = Theme.of(context);

    if (user == null) return const SizedBox.shrink();

    final totalTickets = tickets.length;
    final openTickets = tickets.where((t) => t.status == TicketStatus.open).length;
    final inProgressTickets = tickets.where((t) => t.status == TicketStatus.inProgress).length;
    final resolvedTickets = tickets.where((t) => t.status == TicketStatus.resolved).length;
    final closedTickets = tickets.where((t) => t.status == TicketStatus.closed).length;
    final recentTickets = tickets.take(3).toList();

    return MainScaffold(
      currentPath: '/dashboard',
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 160,
              floating: false,
              pinned: true,
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Halo, ${user.name.split(' ').first}! 👋',
                                      style: AppTextStyles.headlineMedium
                                          .copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Selamat datang di E-Helpdesk',
                                      style: AppTextStyles.bodySmall
                                          .copyWith(color: Colors.white.withOpacity(0.8)),
                                    ),
                                  ],
                                ),
                              ),
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: Colors.white.withOpacity(0.25),
                                child: Text(
                                  user.avatarInitials,
                                  style: AppTextStyles.titleMedium
                                      .copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              user.role.label,
                              style: AppTextStyles.labelSmall
                                  .copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              title: const Text('Dashboard',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              titleTextStyle:
                  const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ringkasan Tiket',
                        style: AppTextStyles.titleLarge
                            .copyWith(color: theme.colorScheme.onSurface)),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.2,
                      children: [
                        StatsCard(
                          label: 'Total',
                          count: totalTickets,
                          color: AppColors.primary,
                          icon: Icons.confirmation_number_rounded,
                        ),
                        StatsCard(
                          label: 'Open',
                          count: openTickets,
                          color: AppColors.statusOpen,
                          icon: Icons.radio_button_unchecked_rounded,
                        ),
                        StatsCard(
                          label: 'In Progress',
                          count: inProgressTickets,
                          color: AppColors.statusInProgress,
                          icon: Icons.sync_rounded,
                        ),
                        StatsCard(
                          label: 'Resolved',
                          count: resolvedTickets,
                          color: AppColors.statusResolved,
                          icon: Icons.check_circle_outline_rounded,
                        ),
                        StatsCard(
                          label: 'Closed',
                          count: closedTickets,
                          color: AppColors.statusClosed,
                          icon: Icons.archive_outlined,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tiket Terbaru',
                            style: AppTextStyles.titleLarge
                                .copyWith(color: theme.colorScheme.onSurface)),
                        TextButton(
                          onPressed: () => context.go('/tickets'),
                          child: const Text('Lihat Semua →'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (recentTickets.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'Belum ada tiket.',
                      style: AppTextStyles.bodyMedium.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.5)),
                    ),
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => TicketCard(ticket: recentTickets[index]),
                  childCount: recentTickets.length,
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
        floatingActionButton: user.role == UserRole.user
            ? FloatingActionButton.extended(
                onPressed: () => context.push('/tickets/create'),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Buat Tiket'),
              )
            : null,
      ),
    );
  }
}
