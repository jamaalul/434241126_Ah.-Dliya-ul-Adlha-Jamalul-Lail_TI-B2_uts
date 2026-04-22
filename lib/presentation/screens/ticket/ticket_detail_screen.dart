import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/priority_badge.dart';
import '../../widgets/comment_tile.dart';
import '../../../domain/entities/comment.dart';
import '../../../domain/entities/ticket.dart';
import '../../../domain/enums/user_role.dart';
import '../../../domain/enums/ticket_status.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/mock/mock_users.dart';

class TicketDetailScreen extends ConsumerStatefulWidget {
  final String ticketId;
  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  ConsumerState<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends ConsumerState<TicketDetailScreen> {
  final _commentCtrl = TextEditingController();
  bool _isSendingComment = false;
  bool _isUpdatingStatus = false;
  bool _isAssigning = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  String _getUserName(String userId) {
    try {
      return mockUsers.firstWhere((u) => u.id == userId).name;
    } catch (_) {
      return 'Unknown';
    }
  }

  String _getUserInitials(String userId) {
    try {
      return mockUsers.firstWhere((u) => u.id == userId).avatarInitials;
    } catch (_) {
      return 'UK';
    }
  }

  Future<void> _sendComment(Ticket ticket, String userId) async {
    final content = _commentCtrl.text.trim();
    if (content.isEmpty) return;
    setState(() => _isSendingComment = true);
    final comment = Comment(
      id: const Uuid().v4(),
      ticketId: ticket.id,
      authorId: userId,
      content: content,
      createdAt: DateTime.now(),
    );
    await ref.read(ticketProvider.notifier).addComment(comment);
    if (!mounted) return;
    _commentCtrl.clear();
    setState(() => _isSendingComment = false);
  }

  @override
  Widget build(BuildContext context) {
    final tickets = ref.watch(ticketProvider);
    final user = ref.watch(authProvider);
    final theme = Theme.of(context);

    if (user == null) return const SizedBox.shrink();

    Ticket? ticket;
    try {
      ticket = tickets.firstWhere((t) => t.id == widget.ticketId);
    } catch (_) {
      ticket = null;
    }

    if (ticket == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => context.pop(),
          ),
          title: const Text('Detail Tiket'),
        ),
        body: const Center(child: Text('Tiket tidak ditemukan')),
      );
    }

    final isAdminOrHelpdesk =
        user.role == UserRole.admin || user.role == UserRole.helpdesk;

    final helpdeskUsers = mockUsers
        .where((u) => u.role == UserRole.helpdesk)
        .toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text('#${ticket.id.toUpperCase()}',
            style: AppTextStyles.titleMedium.copyWith(color: theme.colorScheme.onSurface)),
        actions: [
          StatusBadge(status: ticket.status),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Badges
                  Text(ticket.title,
                      style: AppTextStyles.headlineMedium
                          .copyWith(color: theme.colorScheme.onSurface)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      StatusBadge(status: ticket.status),
                      PriorityBadge(priority: ticket.priority),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(ticket.category,
                            style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.primary, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Info card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
                    ),
                    child: Column(
                      children: [
                        _InfoRow(
                          label: 'Dibuat oleh',
                          value: _getUserName(ticket.createdByUserId),
                          icon: Icons.person_outline_rounded,
                        ),
                        const Divider(height: 20),
                        _InfoRow(
                          label: 'Ditugaskan ke',
                          value: ticket.assignedToUserId != null
                              ? _getUserName(ticket.assignedToUserId!)
                              : 'Belum ditugaskan',
                          icon: Icons.assignment_ind_outlined,
                        ),
                        const Divider(height: 20),
                        _InfoRow(
                          label: 'Dibuat pada',
                          value: DateFormatter.format(ticket.createdAt),
                          icon: Icons.calendar_today_outlined,
                        ),
                        const Divider(height: 20),
                        _InfoRow(
                          label: 'Terakhir diperbarui',
                          value: DateFormatter.format(ticket.updatedAt),
                          icon: Icons.update_rounded,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Description
                  Text('Deskripsi',
                      style: AppTextStyles.titleMedium
                          .copyWith(color: theme.colorScheme.onSurface)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
                    ),
                    child: Text(ticket.description,
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: theme.colorScheme.onSurface.withOpacity(0.85))),
                  ),

                  // Admin/Helpdesk controls
                  if (isAdminOrHelpdesk) ...[
                    const SizedBox(height: 20),
                    Text('Kelola Tiket',
                        style: AppTextStyles.titleMedium
                            .copyWith(color: theme.colorScheme.onSurface)),
                    const SizedBox(height: 12),
                    // Status dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: theme.colorScheme.outline),
                        color: theme.colorScheme.surface,
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<TicketStatus>(
                          isExpanded: true,
                          value: ticket.status,
                          hint: const Text('Ubah Status'),
                          items: TicketStatus.values
                              .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: StatusBadge(status: s),
                                  ))
                              .toList(),
                          onChanged: _isUpdatingStatus
                              ? null
                              : (newStatus) async {
                                  if (newStatus == null) return;
                                  setState(() => _isUpdatingStatus = true);
                                  await ref
                                      .read(ticketProvider.notifier)
                                      .updateStatus(ticket!.id, newStatus);
                                  if (!mounted) return;
                                  setState(() => _isUpdatingStatus = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Status diubah ke ${newStatus.label}'),
                                      backgroundColor: AppColors.success,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12)),
                                    ),
                                  );
                                },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Assign dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: theme.colorScheme.outline),
                        color: theme.colorScheme.surface,
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: ticket.assignedToUserId,
                          hint: const Text('Tugaskan ke Helpdesk'),
                          items: helpdeskUsers
                              .map((u) => DropdownMenuItem(
                                    value: u.id,
                                    child: Row(children: [
                                      CircleAvatar(
                                        radius: 14,
                                        backgroundColor: AppColors.primary.withOpacity(0.15),
                                        child: Text(u.avatarInitials,
                                            style: AppTextStyles.labelSmall
                                                .copyWith(color: AppColors.primary)),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(u.name),
                                    ]),
                                  ))
                              .toList(),
                          onChanged: _isAssigning
                              ? null
                              : (userId) async {
                                  if (userId == null) return;
                                  setState(() => _isAssigning = true);
                                  await ref
                                      .read(ticketProvider.notifier)
                                      .assignTicket(ticket!.id, userId);
                                  if (!mounted) return;
                                  setState(() => _isAssigning = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text('Tiket berhasil ditugaskan'),
                                      backgroundColor: AppColors.success,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12)),
                                    ),
                                  );
                                },
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),
                  // Comments
                  Row(
                    children: [
                      Text('Komentar',
                          style: AppTextStyles.titleMedium
                              .copyWith(color: theme.colorScheme.onSurface)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text('${ticket.comments.length}',
                            style: AppTextStyles.labelSmall
                                .copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (ticket.comments.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text('Belum ada komentar.',
                            style: AppTextStyles.bodyMedium.copyWith(
                                color: theme.colorScheme.onSurface.withOpacity(0.5))),
                      ),
                    )
                  else
                    ...ticket.comments.map((c) => CommentTile(
                          comment: c,
                          authorName: _getUserName(c.authorId),
                          authorInitials: _getUserInitials(c.authorId),
                        )),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
          // Comment input
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: MediaQuery.of(context).viewInsets.bottom + 12,
            ),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              border: Border(top: BorderSide(color: theme.colorScheme.outline.withOpacity(0.5))),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primary.withOpacity(0.15),
                  child: Text(user.avatarInitials,
                      style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primary, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _commentCtrl,
                    decoration: InputDecoration(
                      hintText: 'Ketik komentar...',
                      hintStyle: AppTextStyles.bodyMedium.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.4)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: theme.colorScheme.outline),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: theme.colorScheme.outline),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: AppColors.primary, width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerHighest,
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.newline,
                  ),
                ),
                const SizedBox(width: 8),
                _isSendingComment
                    ? const SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : IconButton.filled(
                        onPressed: () => _sendComment(ticket!, user.id),
                        icon: const Icon(Icons.send_rounded, size: 20),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: AppTextStyles.bodySmall.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.5))),
              Text(value,
                  style: AppTextStyles.bodyMedium.copyWith(
                      color: theme.colorScheme.onSurface, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}
