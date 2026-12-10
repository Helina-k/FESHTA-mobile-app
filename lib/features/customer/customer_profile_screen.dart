import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/feshta_card.dart';

class CustomerProfileScreen extends ConsumerWidget {
  const CustomerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FeshtaCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.champagneGold,
                  child: Text(
                    user?.initials ?? 'ST',
                    style: AppTypography.heading3(color: AppColors.deepCharcoal),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? 'Customer',
                        style: AppTypography.heading3(),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? '',
                        style: AppTypography.bodySmall(),
                      ),
                      Text(
                        user?.phone ?? '',
                        style: AppTypography.bodySmall(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FeshtaCard(
            onTap: () => context.push('/notifications'),
            child: const Row(
              children: [
                Icon(Icons.notifications_outlined),
                SizedBox(width: 12),
                Expanded(child: Text('Notifications')),
                Icon(Icons.chevron_right),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FeshtaCard(
            onTap: () => context.push('/customer/chat'),
            child: const Row(
              children: [
                Icon(Icons.support_agent_outlined),
                SizedBox(width: 12),
                Expanded(child: Text('FESHTA Concierge Chat')),
                Icon(Icons.chevron_right),
              ],
            ),
          ),
          const SizedBox(height: 28),
          OutlinedButton.icon(
            onPressed: () {
              ref.read(currentUserProvider.notifier).state = null;
              context.go('/login');
            },
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
