import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/feshta_card.dart';

class OperationsProfileScreen extends ConsumerWidget {
  const OperationsProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Operations Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FeshtaCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.mutedOlive,
                  child: Text(
                    user?.initials ?? 'OP',
                    style: AppTypography.heading3(color: AppColors.white),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? 'Operations Staff',
                        style: AppTypography.heading3(),
                      ),
                      Text(user?.email ?? '', style: AppTypography.bodySmall()),
                      Text(
                        user?.department ?? 'FESHTA Operations',
                        style: AppTypography.bodySmall(
                          color: AppColors.champagneGold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FeshtaCard(
            onTap: () => context.push('/ops/chat'),
            child: const Row(
              children: [
                Icon(Icons.chat_bubble_outline),
                SizedBox(width: 12),
                Expanded(child: Text('Client Concierge Chat')),
                Icon(Icons.chevron_right),
              ],
            ),
          ),
          const SizedBox(height: 24),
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
