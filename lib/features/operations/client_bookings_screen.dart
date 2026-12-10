import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/feshta_card.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/event_booking_model.dart';

class ClientBookingsScreen extends ConsumerStatefulWidget {
  const ClientBookingsScreen({super.key});

  @override
  ConsumerState<ClientBookingsScreen> createState() =>
      _ClientBookingsScreenState();
}

class _ClientBookingsScreenState extends ConsumerState<ClientBookingsScreen> {
  BookingStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(bookingsProvider);
    final filtered = _filter == null
        ? bookings
        : bookings.where((b) => b.status == _filter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Client Bookings')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null),
                ),
                const SizedBox(width: 8),
                ...BookingStatus.values.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(s.label),
                      selected: _filter == s,
                      onSelected: (_) => setState(() => _filter = s),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final b = filtered[index];
                return FeshtaCard(
                  onTap: () => context.push('/ops/bookings/${b.id}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(b.id, style: AppTypography.bodySmall()),
                          StatusBadge.fromBookingStatus(b.status),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(b.title, style: AppTypography.heading3()),
                      const SizedBox(height: 4),
                      Text(
                        'Client: ${b.customerName} • ${b.guestCount} Guests',
                        style: AppTypography.bodySmall(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        Formatters.currency(b.estimatedCost),
                        style: AppTypography.label(),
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
