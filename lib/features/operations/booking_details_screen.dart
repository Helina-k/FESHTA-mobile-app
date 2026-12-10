import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/feshta_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/event_booking_model.dart';

class BookingDetailsScreen extends ConsumerWidget {
  const BookingDetailsScreen({super.key, required this.bookingId});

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
      body: ListView(
        padding: const EdgeInsets.all(20),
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
            'Client: ${booking.customerName} • ${Formatters.shortDate(booking.eventDate)}',
            style: AppTypography.bodyMedium(color: AppColors.warmGray),
          ),
          const SizedBox(height: 20),
          FeshtaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Update Booking Status', style: AppTypography.heading3()),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: BookingStatus.values.map((s) {
                    final selected = booking.status == s;
                    return ChoiceChip(
                      label: Text(s.label),
                      selected: selected,
                      onSelected: (_) {
                        ref
                            .read(bookingsProvider.notifier)
                            .updateStatus(booking.id, s);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Status updated to ${s.label}'),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FeshtaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Services & Estimate', style: AppTypography.heading3()),
                const SizedBox(height: 8),
                Text('Venue: ${booking.venueName}'),
                Text('Guests: ${booking.guestCount}'),
                Text(
                  'Estimated Cost: ${Formatters.currency(booking.estimatedCost)}',
                  style: AppTypography.label(),
                ),
                const Divider(height: 20),
                ...booking.selectedServices.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $s', style: AppTypography.bodySmall()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => context.push('/ops/chat'),
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Message Client'),
          ),
        ],
      ),
    );
  }
}
