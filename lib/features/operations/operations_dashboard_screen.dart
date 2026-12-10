import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/feshta_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/event_booking_model.dart';

class OperationsDashboardScreen extends ConsumerWidget {
  const OperationsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);
    final pending =
        bookings.where((b) => b.status == BookingStatus.pending).toList();
    final confirmedRevenue = bookings
        .where((b) => b.status != BookingStatus.cancelled)
        .fold<double>(0, (sum, b) => sum + b.estimatedCost);

    return Scaffold(
      appBar: AppBar(
        title: const Text('FESHTA Operations'),
        actions: [
          IconButton(
            onPressed: () => context.push('/ops/chat'),
            icon: const Icon(Icons.chat_bubble_outline),
            tooltip: 'Client Chat',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: FeshtaCard(
                  color: AppColors.cream,
                  onTap: () => context.push('/ops/analytics'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Revenue', style: AppTypography.bodySmall()),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          Formatters.currency(confirmedRevenue),
                          style: AppTypography.heading2(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FeshtaCard(
                  color: AppColors.cream,
                  onTap: () => context.go('/ops/bookings'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pending Requests', style: AppTypography.bodySmall()),
                      const SizedBox(height: 6),
                      Text(
                        '${pending.length}',
                        style: AppTypography.heading2(color: AppColors.warning),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Action Required',
            actionLabel: 'All Bookings',
            onAction: () => context.go('/ops/bookings'),
          ),
          const SizedBox(height: 12),
          if (pending.isEmpty)
            const FeshtaCard(child: Text('All booking requests are reviewed.'))
          else
            ...pending.map(
              (b) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FeshtaCard(
                  onTap: () => context.push('/ops/bookings/${b.id}'),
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
          const SizedBox(height: 16),
          FeshtaCard(
            onTap: () => context.push('/ops/analytics'),
            child: const Row(
              children: [
                Icon(Icons.bar_chart_outlined, color: AppColors.champagneGold),
                SizedBox(width: 12),
                Expanded(child: Text('View Revenue Analytics')),
                Icon(Icons.chevron_right),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
