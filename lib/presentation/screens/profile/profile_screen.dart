import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/main_scaffold.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../domain/enums/user_role.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final theme = Theme.of(context);

    if (user == null) return const SizedBox.shrink();

    return MainScaffold(
      currentPath: '/profile',
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 200,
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
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: Colors.white.withOpacity(0.25),
                          child: Text(
                            user.avatarInitials,
                            style: AppTextStyles.headlineLarge.copyWith(
                                color: Colors.white, fontWeight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(user.name,
                            style: AppTextStyles.titleLarge
                                .copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(user.role.label,
                              style: AppTextStyles.labelMedium
                                  .copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              backgroundColor: AppColors.primary,
              title: const Text(AppStrings.profile,
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    // Info card
                    _InfoCard(
                      children: [
                        _InfoTile(icon: Icons.person_outline, label: 'Nama', value: user.name),
                        const Divider(height: 1),
                        _InfoTile(
                            icon: Icons.alternate_email_rounded,
                            label: 'Username',
                            value: '@${user.username}'),
                        const Divider(height: 1),
                        _InfoTile(
                            icon: Icons.email_outlined, label: 'Email', value: user.email),
                        const Divider(height: 1),
                        _InfoTile(
                            icon: Icons.shield_outlined,
                            label: 'Role',
                            value: user.role.label),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Settings card
                    _InfoCard(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Text(isDark ? 'Mode Gelap' : 'Mode Terang',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                      color: theme.colorScheme.onSurface,
                                      fontWeight: FontWeight.w600)),
                              const Spacer(),
                              Switch.adaptive(
                                value: isDark,
                                activeColor: AppColors.primary,
                                onChanged: (_) =>
                                    ref.read(themeProvider.notifier).toggle(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // App info card
                    _InfoCard(
                      children: [
                        _InfoTile(
                            icon: Icons.info_outline_rounded,
                            label: 'Versi Aplikasi',
                            value: '1.0.0'),
                        const Divider(height: 1),
                        _InfoTile(
                            icon: Icons.code_rounded, label: 'Framework', value: 'Flutter'),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Logout button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await ref.read(authProvider.notifier).logout();
                          if (!context.mounted) return;
                          context.go('/login');
                        },
                        icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                        label: const Text('Keluar',
                            style: TextStyle(color: AppColors.error)),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 52),
                          side: const BorderSide(color: AppColors.error),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: AppTextStyles.bodySmall.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.5))),
              const SizedBox(height: 2),
              Text(value,
                  style: AppTextStyles.bodyMedium.copyWith(
                      color: theme.colorScheme.onSurface, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
