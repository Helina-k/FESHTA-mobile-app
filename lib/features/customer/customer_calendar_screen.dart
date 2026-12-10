import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/feshta_card.dart';
import '../../core/widgets/status_badge.dart';

class CustomerCalendarScreen extends ConsumerWidget {
  const CustomerCalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = [...ref.watch(bookingsProvider)]
      ..sort((a, b) => a.eventDate.compareTo(b.eventDate));

    return Scaffold(
      appBar: AppBar(title: const Text('Event Calendar')),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: bookings.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final b = bookings[index];
          return FeshtaCard(
            onTap: () => context.push('/customer/events/${b.id}'),
            child: Row(
              children: [
                Container(
                  width: 60,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        Formatters.monthDay(b.eventDate).split(' ').first,
                        style: AppTypography.bodySmall(
                          color: AppColors.champagneGold,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        b.eventDate.day.toString(),
                        style: AppTypography.heading2(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.title, style: AppTypography.heading3()),
                      const SizedBox(height: 4),
                      Text(
                        b.venueName,
                        style: AppTypography.bodySmall(),
                      ),
                      const SizedBox(height: 6),
                      StatusBadge.fromBookingStatus(b.status),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
