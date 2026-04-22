import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../../domain/entities/ticket.dart';
import '../../../domain/enums/ticket_status.dart';
import '../../../domain/enums/ticket_priority.dart';

class CreateTicketScreen extends ConsumerStatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  ConsumerState<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends ConsumerState<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _category = 'Hardware';
  TicketPriority _priority = TicketPriority.medium;
  XFile? _pickedFile;
  bool _isLoading = false;

  final List<String> _categories = ['Hardware', 'Software', 'Network', 'Other'];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final picker = ImagePicker();
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: const Text('Kamera'),
              onTap: () async {
                Navigator.pop(ctx);
                final file = await picker.pickImage(source: ImageSource.camera);
                if (file != null) setState(() => _pickedFile = file);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Galeri'),
              onTap: () async {
                Navigator.pop(ctx);
                final file = await picker.pickImage(source: ImageSource.gallery);
                if (file != null) setState(() => _pickedFile = file);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(authProvider);
    if (user == null) return;

    setState(() => _isLoading = true);
    final ticket = Ticket(
      id: const Uuid().v4(),
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category,
      status: TicketStatus.open,
      priority: _priority,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      createdByUserId: user.id,
      attachmentUrl: _pickedFile?.path,
      comments: const [],
    );

    await ref.read(ticketProvider.notifier).createTicket(ticket);
    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Tiket berhasil dibuat!'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    context.go('/tickets');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text('Buat Tiket Baru',
            style: AppTextStyles.titleLarge.copyWith(color: theme.colorScheme.onSurface)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.add_box_rounded, color: Colors.white, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Tiket Baru',
                                style: AppTextStyles.titleMedium
                                    .copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                            Text('Isi detail tiket bantuan Anda',
                                style: AppTextStyles.bodySmall
                                    .copyWith(color: Colors.white.withOpacity(0.8))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _SectionLabel(label: 'Judul Tiket'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Laptop tidak bisa menyala',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Judul wajib diisi' : null,
                ),
                const SizedBox(height: 20),
                _SectionLabel(label: 'Kategori'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: theme.colorScheme.outline),
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _category,
                      items: _categories
                          .map((c) => DropdownMenuItem(
                                value: c,
                                child: Row(children: [
                                  Icon(_categoryIcon(c),
                                      size: 20, color: AppColors.primary),
                                  const SizedBox(width: 10),
                                  Text(c),
                                ]),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _SectionLabel(label: 'Prioritas'),
                const SizedBox(height: 8),
                Row(
                  children: TicketPriority.values
                      .map((p) => Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: _PrioritySelector(
                                priority: p,
                                isSelected: _priority == p,
                                onTap: () => setState(() => _priority = p),
                              ),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 20),
                _SectionLabel(label: 'Deskripsi'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descCtrl,
                  minLines: 4,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    hintText: 'Deskripsikan masalah Anda secara detail...',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 64),
                      child: Icon(Icons.description_outlined),
                    ),
                    alignLabelWithHint: true,
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Deskripsi wajib diisi' : null,
                ),
                const SizedBox(height: 20),
                _SectionLabel(label: 'Lampiran (Opsional)'),
                const SizedBox(height: 8),
                if (_pickedFile != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      File(_pickedFile!.path),
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.success, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _pickedFile!.name,
                          style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.success, fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _pickedFile = null),
                        child: const Text('Hapus'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                OutlinedButton.icon(
                  onPressed: _pickFile,
                  icon: const Icon(Icons.attach_file_rounded),
                  label: Text(_pickedFile != null ? 'Ganti File' : 'Pilih File / Kamera'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5))
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.send_rounded, size: 20),
                            SizedBox(width: 8),
                            Text('Kirim Tiket'),
                          ],
                        ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(String cat) {
    switch (cat) {
      case 'Hardware':
        return Icons.computer_rounded;
      case 'Software':
        return Icons.code_rounded;
      case 'Network':
        return Icons.wifi_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(label,
        style: AppTextStyles.titleMedium.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w700));
  }
}

class _PrioritySelector extends StatelessWidget {
  final TicketPriority priority;
  final bool isSelected;
  final VoidCallback onTap;

  const _PrioritySelector({
    required this.priority,
    required this.isSelected,
    required this.onTap,
  });

  Color get _color {
    switch (priority) {
      case TicketPriority.low:
        return AppColors.priorityLow;
      case TicketPriority.medium:
        return AppColors.priorityMedium;
      case TicketPriority.high:
        return AppColors.priorityHigh;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? _color : _color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? _color : _color.withOpacity(0.3)),
        ),
        child: Center(
          child: Text(
            priority.label,
            style: AppTextStyles.labelMedium.copyWith(
              color: isSelected ? Colors.white : _color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
