import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/theme/theme_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc bloc) => bloc.state.user);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: theme.colorScheme.primary.withOpacity(0.15),
                child: Text(
                  user != null && user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                  style: TextStyle(fontSize: 30, color: theme.colorScheme.primary, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 16),
              Text(user?.name ?? '', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(user?.email ?? '', style: theme.textTheme.bodyMedium),
              if (user != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Joined ${DateFormat('MMM d, y').format(user.createdAt)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 32),
              _ProfileTile(
                icon: Icons.dark_mode_outlined,
                title: 'Dark mode',
                trailing: BlocBuilder<ThemeCubit, ThemeMode>(
                  builder: (context, mode) {
                    return Switch(
                      value: mode == ThemeMode.dark,
                      onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              _ProfileTile(
                icon: Icons.logout_rounded,
                title: 'Sign out',
                titleColor: AppColors.danger,
                onTap: () => context.read<AuthBloc>().add(const SignOutRequested()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color? titleColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _ProfileTile({
    required this.icon,
    required this.title,
    this.titleColor,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            children: [
              Icon(icon, color: titleColor ?? theme.iconTheme.color, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(color: titleColor),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
