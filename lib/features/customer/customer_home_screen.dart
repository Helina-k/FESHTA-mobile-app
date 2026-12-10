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

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  String _selectedOccasion = 'All';

  static const _occasions = [
    'All',
    'Wedding',
    'Birthday',
    'Graduation',
    'Engagement',
  ];

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final bookings = ref.watch(bookingsProvider);
    final packages = ref
        .watch(packagesProvider)
        .where((p) =>
            p.isActive &&
            (_selectedOccasion == 'All' || p.eventType == _selectedOccasion))
        .toList();
    final unreadCount =
        ref.watch(notificationsProvider).where((n) => !n.isRead).length;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stitch Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.cream,
                          child: Text(
                            user?.initials ?? 'ST',
                            style: AppTypography.label(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back',
                              style: AppTypography.bodySmall(),
                            ),
                            Text(
                              'Good morning, ${user?.fullName.split(' ').first ?? 'Selam'}.',
                              style: AppTypography.label(),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _CircleIconButton(
                          icon: Icons.chat_bubble_outline,
                          onTap: () => context.push('/customer/chat'),
                        ),
                        const SizedBox(width: 8),
                        Stack(
                          children: [
                            _CircleIconButton(
                              icon: Icons.notifications_none,
                              onTap: () => context.push('/notifications'),
                            ),
                            if (unreadCount > 0)
                              Positioned(
                                right: 9,
                                top: 9,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.champagneGold,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Stitch Hero Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Let\'s Make Your Next Event Unforgettable.',
                      style: AppTypography.heading1().copyWith(fontSize: 28),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Everything you need to create a perfect celebration, all in one place.',
                      style: AppTypography.bodyMedium(color: AppColors.warmGray),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () {
                          ref.read(eventDraftProvider.notifier).reset();
                          context.push('/customer/wizard');
                        },
                        icon: const Text('Start Planning'),
                        label: const Icon(Icons.arrow_forward, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              // Stitch Occasions Chips
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text('Occasions', style: AppTypography.heading3()),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _occasions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final occ = _occasions[index];
                    final selected = _selectedOccasion == occ;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedOccasion = occ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.deepCharcoal
                              : AppColors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: selected
                                ? AppColors.deepCharcoal
                                : AppColors.softBeige,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            occ,
                            style: AppTypography.label(
                              color: selected
                                  ? AppColors.white
                                  : AppColors.charcoal,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SectionHeader(
                  title: 'Upcoming Events',
                  actionLabel: 'View All',
                  onAction: () => context.go('/customer/events'),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: bookings.take(2).map((b) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: FeshtaCard(
                        onTap: () => context.push('/customer/events/${b.id}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    b.title,
                                    style: AppTypography.heading3(),
                                  ),
                                ),
                                StatusBadge.fromBookingStatus(b.status),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${Formatters.shortDate(b.eventDate)} • ${b.guestCount} Guests',
                              style: AppTypography.bodySmall(),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              b.venueName,
                              style: AppTypography.bodyMedium(
                                color: AppColors.warmGray,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SectionHeader(
                  title: 'Curated Packages',
                  actionLabel: 'Explore',
                  onAction: () => context.go('/customer/packages'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 165,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: packages.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final pkg = packages[index];
                    return SizedBox(
                      width: 245,
                      child: FeshtaCard(
                        color: AppColors.cream,
                        onTap: () => context.go('/customer/packages'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pkg.eventType.toUpperCase(),
                                  style: AppTypography.bodySmall(
                                    color: AppColors.champagneGold,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  pkg.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.heading3(),
                                ),
                              ],
                            ),
                            Text(
                              'From ${Formatters.currency(pkg.basePrice)}',
                              style: AppTypography.label(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.softBeige),
        ),
        child: Icon(icon, size: 20, color: AppColors.charcoal),
      ),
    );
  }
}
