import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/feshta_card.dart';
import '../../data/models/event_booking_model.dart';

class RevenueAnalyticsScreen extends ConsumerWidget {
  const RevenueAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);
    final total = bookings
        .where((b) => b.status != BookingStatus.cancelled)
        .fold<double>(0, (sum, b) => sum + b.estimatedCost);

    return Scaffold(
      appBar: AppBar(title: const Text('Revenue Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FeshtaCard(
            color: AppColors.deepCharcoal,
            borderColor: AppColors.deepCharcoal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Active Pipeline (ETB)',
                  style: AppTypography.bodySmall(color: AppColors.softBeige),
                ),
                const SizedBox(height: 8),
                Text(
                  Formatters.currency(total),
                  style: AppTypography.heading1(color: AppColors.champagneGold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('By Booking Status', style: AppTypography.heading3()),
          const SizedBox(height: 12),
          ...BookingStatus.values.map((status) {
            final matching = bookings.where((b) => b.status == status).toList();
            final sum =
                matching.fold<double>(0, (acc, b) => acc + b.estimatedCost);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FeshtaCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${status.label} (${matching.length})',
                        style: AppTypography.label()),
                    Text(Formatters.currency(sum),
                        style: AppTypography.bodyMedium()),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
