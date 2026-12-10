import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/event_booking_model.dart';

class MyEventsScreen extends ConsumerStatefulWidget {
  const MyEventsScreen({super.key});

  @override
  ConsumerState<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends ConsumerState<MyEventsScreen> {
  int _tabIndex = 0; // 0: Upcoming, 1: Completed, 2: Drafts

  @override
  Widget build(BuildContext context) {
    final allBookings = ref.watch(bookingsProvider);
    final filtered = allBookings.where((b) {
      if (_tabIndex == 0) {
        return b.status == BookingStatus.confirmed ||
            b.status == BookingStatus.inProgress ||
            b.status == BookingStatus.pending;
      }
      if (_tabIndex == 1) {
        return b.status == BookingStatus.completed;
      }
      return b.status == BookingStatus.cancelled;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Stitch Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('My Events', style: AppTypography.heading1()),
                        const SizedBox(height: 2),
                        Text(
                          'Manage your upcoming and past celebrations',
                          style: AppTypography.bodySmall(),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    onPressed: () {
                      ref.read(eventDraftProvider.notifier).reset();
                      context.push('/customer/wizard');
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('New Event'),
                  ),
                ],
              ),
            ),
            // Stitch 3-tab Pill Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    _TabPill(
                      label: 'Upcoming',
                      selected: _tabIndex == 0,
                      onTap: () => setState(() => _tabIndex = 0),
                    ),
                    _TabPill(
                      label: 'Completed',
                      selected: _tabIndex == 1,
                      onTap: () => setState(() => _tabIndex = 1),
                    ),
                    _TabPill(
                      label: 'Drafts',
                      selected: _tabIndex == 2,
                      onTap: () => setState(() => _tabIndex = 2),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'No events in this tab.',
                        style: AppTypography.bodyMedium(
                          color: AppColors.warmGray,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final b = filtered[index];
                        final progress =
                            b.status == BookingStatus.completed ? 1.0 : 0.75;
                        return Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.softBeige),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              // Stitch Hero Card Top
                              Container(
                                height: 155,
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFF4A473E),
                                      AppColors.deepCharcoal,
                                    ],
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF3F3D2),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            b.eventType,
                                            style: AppTypography.bodySmall(
                                              color: const Color(0xFF474830),
                                            ).copyWith(
                                                fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.white,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            b.status.label,
                                            style: AppTypography.bodySmall(
                                              color: const Color(0xFF474830),
                                            ).copyWith(
                                                fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          b.title,
                                          style: AppTypography.heading3(
                                            color: AppColors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${Formatters.shortDate(b.eventDate)} • ${b.venueName}',
                                          style: AppTypography.bodySmall(
                                            color: AppColors.warmIvory,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Stitch Card Body
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Planning Progress',
                                          style: AppTypography.bodySmall(),
                                        ),
                                        Text(
                                          '${(progress * 100).round()}%',
                                          style: AppTypography.label(
                                            color: const Color(0xFF474830),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 6,
                                        backgroundColor: AppColors.cream,
                                        color: AppColors.mutedOlive,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${b.guestCount} guests • ${Formatters.currency(b.estimatedCost)}',
                                          style: AppTypography.bodySmall(),
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            shape: const StadiumBorder(),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 8,
                                            ),
                                          ),
                                          onPressed: () => context.push(
                                            '/customer/events/${b.id}',
                                          ),
                                          child: const Text('View Details'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Center(
            child: Text(
              label,
              style: AppTypography.label(
                color: selected ? AppColors.charcoal : AppColors.warmGray,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
