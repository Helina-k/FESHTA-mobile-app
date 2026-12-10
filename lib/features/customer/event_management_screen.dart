import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/feshta_card.dart';
import '../../core/widgets/status_badge.dart';

class EventManagementScreen extends ConsumerWidget {
  const EventManagementScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);
    final booking = bookings.firstWhere(
      (b) => b.id == bookingId,
      orElse: () => bookings.first,
    );

    return Scaffold(
      appBar: AppBar(title: Text(booking.id)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(booking.title, style: AppTypography.heading1()),
                ),
                StatusBadge.fromBookingStatus(booking.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${booking.eventType} • ${Formatters.shortDate(booking.eventDate)}',
              style: AppTypography.bodyMedium(color: AppColors.warmGray),
            ),
            const SizedBox(height: 20),
            FeshtaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Venue & Guests', style: AppTypography.heading3()),
                  const SizedBox(height: 10),
                  _InfoRow(label: 'Venue', value: booking.venueName),
                  _InfoRow(
                      label: 'Guest Count', value: '${booking.guestCount}'),
                  _InfoRow(
                    label: 'Target Budget',
                    value: Formatters.currency(booking.totalBudget),
                  ),
                  _InfoRow(
                    label: 'Estimated Cost',
                    value: Formatters.currency(booking.estimatedCost),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FeshtaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Selected Services', style: AppTypography.heading3()),
                  const SizedBox(height: 10),
                  ...booking.selectedServices.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                            color: AppColors.champagneGold,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(s, style: AppTypography.bodyMedium()),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (booking.notes.isNotEmpty) ...[
              const SizedBox(height: 16),
              FeshtaCard(
                color: AppColors.cream,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Notes', style: AppTypography.label()),
                    const SizedBox(height: 6),
                    Text(booking.notes, style: AppTypography.bodyMedium()),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.push('/customer/chat'),
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('Message FESHTA Concierge'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodyMedium(color: AppColors.warmGray)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.label(),
            ),
          ),
        ],
      ),
    );
  }
}
