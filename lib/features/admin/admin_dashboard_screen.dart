import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/feshta_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/user_model.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(usersProvider);
    final bookings = ref.watch(bookingsProvider);
    final customers = users.where((u) => u.role == UserRole.customer).length;
    final opsStaff = users.where((u) => u.role == UserRole.operations).length;
    final totalValue = bookings.fold<double>(0, (sum, b) => sum + b.estimatedCost);

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Overview')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('System Statistics', style: AppTypography.heading2()),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              _StatCard(label: 'Customers', value: '$customers'),
              _StatCard(label: 'Operations Staff', value: '$opsStaff'),
              _StatCard(label: 'Total Bookings', value: '${bookings.length}'),
              _StatCard(
                label: 'Pipeline Value',
                value: Formatters.currency(totalValue),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Recent Bookings'),
          const SizedBox(height: 12),
          ...bookings.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FeshtaCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.title, style: AppTypography.heading3()),
                          const SizedBox(height: 4),
                          Text(
                            '${b.customerName} • ${Formatters.shortDate(b.eventDate)}',
                            style: AppTypography.bodySmall(),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge.fromBookingStatus(b.status),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return FeshtaCard(
      color: AppColors.cream,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: AppTypography.bodySmall()),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: AppTypography.heading2()),
          ),
        ],
      ),
    );
  }
}
