import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/feshta_card.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/user_model.dart';

class UserControlScreen extends ConsumerStatefulWidget {
  const UserControlScreen({super.key});

  @override
  ConsumerState<UserControlScreen> createState() => _UserControlScreenState();
}

class _UserControlScreenState extends ConsumerState<UserControlScreen> {
  UserRole _roleFilter = UserRole.customer;

  Future<void> _confirmDelete(AppUser user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: Text(
          'Are you sure you want to permanently remove ${user.fullName} (${user.role.label})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      ref.read(usersProvider.notifier).deleteUser(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final users = ref
        .watch(usersProvider)
        .where((u) => u.role == _roleFilter)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: SegmentedButton<UserRole>(
              segments: const [
                ButtonSegment(
                  value: UserRole.customer,
                  label: Text('Customers'),
                ),
                ButtonSegment(
                  value: UserRole.operations,
                  label: Text('Operations Staff'),
                ),
              ],
              selected: {_roleFilter},
              onSelectionChanged: (s) =>
                  setState(() => _roleFilter = s.first),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: users.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final u = users[index];
                return FeshtaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.cream,
                            child: Text(
                              u.initials,
                              style: AppTypography.label(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(u.fullName, style: AppTypography.heading3()),
                                Text(u.email, style: AppTypography.bodySmall()),
                                if (u.department != null)
                                  Text(
                                    u.department!,
                                    style: AppTypography.bodySmall(
                                      color: AppColors.champagneGold,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          StatusBadge(
                            label: u.isActive ? 'Active' : 'Inactive',
                            color: u.isActive
                                ? AppColors.success
                                : AppColors.warmGray,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => ref
                                .read(usersProvider.notifier)
                                .toggleActive(u.id),
                            child: Text(
                              u.isActive ? 'Deactivate' : 'Activate',
                            ),
                          ),
                          TextButton(
                            onPressed: () => _confirmDelete(u),
                            child: Text(
                              'Delete',
                              style: AppTypography.label(color: AppColors.error),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
