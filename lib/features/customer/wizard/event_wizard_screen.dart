import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/feshta_card.dart';
import '../../../data/models/catalog_item_model.dart';
import '../../../data/models/event_booking_model.dart';

class EventWizardScreen extends ConsumerStatefulWidget {
  const EventWizardScreen({super.key});

  @override
  ConsumerState<EventWizardScreen> createState() => _EventWizardScreenState();
}

class _EventWizardScreenState extends ConsumerState<EventWizardScreen> {
  final _pageController = PageController();
  int _step = 0;
  static const int _totalSteps = 10;

  final _titleController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _pageController.dispose();
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    setState(() => _step = step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  double _calculateEstimate(EventDraft draft, List<CatalogItem> catalog) {
    double total = 0;
    for (final item in catalog) {
      final selected = draft.selectedFoodIds.contains(item.id) ||
          draft.selectedDrinkIds.contains(item.id) ||
          draft.selectedDecorationIds.contains(item.id) ||
          draft.selectedEntertainmentIds.contains(item.id) ||
          draft.selectedVenueId == item.id;
      if (selected) {
        total += item.unit == 'per guest'
            ? item.price * draft.guestCount
            : item.price;
      }
    }
    return total;
  }

  void _submitBooking(EventDraft draft, List<CatalogItem> catalog) {
    final user = ref.read(currentUserProvider);
    final venue = catalog
        .where((c) => c.id == draft.selectedVenueId)
        .map((c) => c.name)
        .firstOrNull ?? 'FESHTA Partner Venue';

    final selectedNames = catalog
        .where((c) =>
            draft.selectedFoodIds.contains(c.id) ||
            draft.selectedDrinkIds.contains(c.id) ||
            draft.selectedDecorationIds.contains(c.id) ||
            draft.selectedEntertainmentIds.contains(c.id))
        .map((c) => c.name)
        .toList();

    final booking = EventBooking(
      id: 'BK-2026-${DateTime.now().millisecond.toString().padLeft(3, '0')}',
      title: draft.title.trim().isEmpty
          ? '${draft.eventType} Celebration'
          : draft.title.trim(),
      eventType: draft.eventType,
      customerId: user?.id ?? 'cust-1',
      customerName: user?.fullName ?? 'FESHTA Customer',
      eventDate: draft.eventDate ?? DateTime.now().add(const Duration(days: 30)),
      guestCount: draft.guestCount,
      venueName: venue,
      selectedServices: selectedNames,
      totalBudget: draft.targetBudget,
      estimatedCost: _calculateEstimate(draft, catalog),
      status: BookingStatus.pending,
      notes: draft.notes,
    );

    ref.read(bookingsProvider.notifier).addBooking(booking);
    ref.read(eventDraftProvider.notifier).reset();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Event booking submitted for review!')),
    );
    context.go('/customer/events');
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(eventDraftProvider);
    final catalog =
        ref.watch(catalogProvider).where((c) => c.isActive).toList();
    final estimate = _calculateEstimate(draft, catalog);

    return Scaffold(
      appBar: AppBar(
        title: Text('Step ${_step + 1} of $_totalSteps'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_step + 1) / _totalSteps,
            backgroundColor: AppColors.softBeige,
            color: AppColors.champagneGold,
            minHeight: 4,
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStep1EventType(draft),
                _buildStep2Details(draft),
                _buildStep3Guests(draft),
                _buildCatalogStep(
                  title: 'Food & Catering',
                  subtitle: 'Select one or more culinary experiences.',
                  items: catalog
                      .where((c) => c.category == CatalogCategory.food)
                      .toList(),
                  selectedIds: draft.selectedFoodIds,
                  onToggle: (id) =>
                      ref.read(eventDraftProvider.notifier).toggleSelection(
                            draft.selectedFoodIds,
                            id,
                            (next) => draft.copyWith(selectedFoodIds: next),
                          ),
                ),
                _buildCatalogStep(
                  title: 'Beverages & Bar',
                  subtitle: 'Choose drink packages for your guests.',
                  items: catalog
                      .where((c) => c.category == CatalogCategory.drinks)
                      .toList(),
                  selectedIds: draft.selectedDrinkIds,
                  onToggle: (id) =>
                      ref.read(eventDraftProvider.notifier).toggleSelection(
                            draft.selectedDrinkIds,
                            id,
                            (next) => draft.copyWith(selectedDrinkIds: next),
                          ),
                ),
                _buildCatalogStep(
                  title: 'Decoration & Floral',
                  subtitle: 'Set the visual mood and styling.',
                  items: catalog
                      .where((c) => c.category == CatalogCategory.decoration)
                      .toList(),
                  selectedIds: draft.selectedDecorationIds,
                  onToggle: (id) =>
                      ref.read(eventDraftProvider.notifier).toggleSelection(
                            draft.selectedDecorationIds,
                            id,
                            (next) =>
                                draft.copyWith(selectedDecorationIds: next),
                          ),
                ),
                _buildCatalogStep(
                  title: 'Entertainment',
                  subtitle: 'Select live music, DJs, or MCs.',
                  items: catalog
                      .where((c) => c.category == CatalogCategory.entertainment)
                      .toList(),
                  selectedIds: draft.selectedEntertainmentIds,
                  onToggle: (id) =>
                      ref.read(eventDraftProvider.notifier).toggleSelection(
                            draft.selectedEntertainmentIds,
                            id,
                            (next) =>
                                draft.copyWith(selectedEntertainmentIds: next),
                          ),
                ),
                _buildVenueStep(
                  draft,
                  catalog
                      .where((c) => c.category == CatalogCategory.venue)
                      .toList(),
                ),
                _buildStep9Budget(draft, estimate),
                _buildStep10Summary(draft, catalog, estimate),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.softBeige)),
            ),
            child: Row(
              children: [
                if (_step > 0)
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () => _goTo(_step - 1),
                      child: const Text('Back'),
                    ),
                  ),
                if (_step > 0) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: const StadiumBorder(),
                    ),
                    onPressed: _step < _totalSteps - 1
                        ? () => _goTo(_step + 1)
                        : () => _submitBooking(draft, catalog),
                    child: Text(
                      _step < _totalSteps - 1
                          ? 'Continue'
                          : 'Submit Event Booking',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1EventType(EventDraft draft) {
    const types = [
      ('Wedding', Icons.favorite_outline),
      ('Corporate', Icons.business_center_outlined),
      ('Birthday', Icons.cake_outlined),
      ('Graduation', Icons.school_outlined),
      ('Gala Dinner', Icons.wine_bar_outlined),
      ('Engagement', Icons.diamond_outlined),
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('What are we celebrating?', style: AppTypography.heading1()),
        const SizedBox(height: 8),
        Text(
          'Select your event type to tailor recommendations.',
          style: AppTypography.bodyMedium(color: AppColors.warmGray),
        ),
        const SizedBox(height: 20),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.35,
          children: types.map((t) {
            final selected = draft.eventType == t.$1;
            return FeshtaCard(
              color: selected ? AppColors.deepCharcoal : AppColors.white,
              borderColor:
                  selected ? AppColors.champagneGold : AppColors.softBeige,
              onTap: () => ref
                  .read(eventDraftProvider.notifier)
                  .update((d) => d.copyWith(eventType: t.$1)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    t.$2,
                    size: 30,
                    color: selected
                        ? AppColors.champagneGold
                        : AppColors.deepCharcoal,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    t.$1,
                    style: AppTypography.label(
                      color:
                          selected ? AppColors.white : AppColors.deepCharcoal,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStep2Details(EventDraft draft) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Event Details', style: AppTypography.heading1()),
        const SizedBox(height: 16),
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(
            labelText: 'Event Title',
            hintText: 'e.g. Selam & Brook Wedding',
          ),
          onChanged: (v) => ref
              .read(eventDraftProvider.notifier)
              .update((d) => d.copyWith(title: v)),
        ),
        const SizedBox(height: 16),
        FeshtaCard(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate:
                  draft.eventDate ?? DateTime.now().add(const Duration(days: 30)),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 730)),
            );
            if (picked != null) {
              ref
                  .read(eventDraftProvider.notifier)
                  .update((d) => d.copyWith(eventDate: picked));
            }
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                draft.eventDate == null
                    ? 'Select Event Date'
                    : Formatters.shortDate(draft.eventDate!),
                style: AppTypography.bodyLarge(),
              ),
              const Icon(Icons.calendar_today_outlined),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _notesController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Special Notes & Preferences',
            hintText: 'Theme colors, dietary needs, or schedule requests...',
          ),
          onChanged: (v) => ref
              .read(eventDraftProvider.notifier)
              .update((d) => d.copyWith(notes: v)),
        ),
      ],
    );
  }

  Widget _buildStep3Guests(EventDraft draft) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Guest Count', style: AppTypography.heading1()),
          const SizedBox(height: 8),
          Text(
            'Slide to estimate your total guests.',
            style: AppTypography.bodyMedium(color: AppColors.warmGray),
          ),
          const SizedBox(height: 32),
          FeshtaCard(
            color: AppColors.cream,
            child: Column(
              children: [
                Text(
                  '${draft.guestCount} Guests',
                  style: AppTypography.heading1(),
                ),
                Slider(
                  value: draft.guestCount.toDouble(),
                  min: 20,
                  max: 500,
                  divisions: 48,
                  activeColor: AppColors.champagneGold,
                  onChanged: (v) => ref
                      .read(eventDraftProvider.notifier)
                      .update((d) => d.copyWith(guestCount: v.round())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogStep({
    required String title,
    required String subtitle,
    required List<CatalogItem> items,
    required List<String> selectedIds,
    required void Function(String id) onToggle,
  }) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(title, style: AppTypography.heading1()),
        const SizedBox(height: 6),
        Text(subtitle, style: AppTypography.bodyMedium(color: AppColors.warmGray)),
        const SizedBox(height: 16),
        ...items.map((item) {
          final selected = selectedIds.contains(item.id);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: FeshtaCard(
              borderColor:
                  selected ? AppColors.champagneGold : AppColors.softBeige,
              color: selected ? AppColors.cream : AppColors.white,
              onTap: () => onToggle(item.id),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: AppTypography.heading3()),
                        const SizedBox(height: 4),
                        Text(item.description, style: AppTypography.bodySmall()),
                        const SizedBox(height: 8),
                        Text(
                          '${Formatters.currency(item.price)} / ${item.unit}',
                          style: AppTypography.label(
                            color: AppColors.champagneGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Checkbox(
                    value: selected,
                    activeColor: AppColors.deepCharcoal,
                    onChanged: (_) => onToggle(item.id),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildVenueStep(EventDraft draft, List<CatalogItem> venues) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Select Venue', style: AppTypography.heading1()),
        const SizedBox(height: 6),
        Text(
          'Choose one of FESHTA\'s partnered venues.',
          style: AppTypography.bodyMedium(color: AppColors.warmGray),
        ),
        const SizedBox(height: 16),
        ...venues.map((v) {
          final selected = draft.selectedVenueId == v.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: FeshtaCard(
              borderColor:
                  selected ? AppColors.champagneGold : AppColors.softBeige,
              color: selected ? AppColors.cream : AppColors.white,
              onTap: () => ref
                  .read(eventDraftProvider.notifier)
                  .update((d) => d.copyWith(selectedVenueId: v.id)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v.name, style: AppTypography.heading3()),
                        const SizedBox(height: 4),
                        Text(v.description, style: AppTypography.bodySmall()),
                        const SizedBox(height: 8),
                        Text(
                          '${Formatters.currency(v.price)} • Up to ${v.capacity ?? 200} guests',
                          style: AppTypography.label(
                            color: AppColors.champagneGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Radio<String>(
                    value: v.id,
                    groupValue: draft.selectedVenueId,
                    activeColor: AppColors.deepCharcoal,
                    onChanged: (val) => ref
                        .read(eventDraftProvider.notifier)
                        .update((d) => d.copyWith(selectedVenueId: val)),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStep9Budget(EventDraft draft, double estimate) {
    final overBudget = estimate > draft.targetBudget;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Budget Management', style: AppTypography.heading1()),
          const SizedBox(height: 16),
          FeshtaCard(
            color: AppColors.cream,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Target Budget', style: AppTypography.label()),
                const SizedBox(height: 4),
                Text(
                  Formatters.currency(draft.targetBudget),
                  style: AppTypography.heading1(),
                ),
                Slider(
                  value: draft.targetBudget.clamp(50000, 1000000),
                  min: 50000,
                  max: 1000000,
                  divisions: 19,
                  activeColor: AppColors.champagneGold,
                  onChanged: (v) => ref
                      .read(eventDraftProvider.notifier)
                      .update((d) => d.copyWith(targetBudget: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FeshtaCard(
            borderColor: overBudget ? AppColors.error : AppColors.success,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Estimated Total', style: AppTypography.label()),
                Text(
                  Formatters.currency(estimate),
                  style: AppTypography.heading2(
                    color: overBudget ? AppColors.error : AppColors.success,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep10Summary(
      EventDraft draft, List<CatalogItem> catalog, double estimate) {
    final venueName = catalog
        .where((c) => c.id == draft.selectedVenueId)
        .map((c) => c.name)
        .firstOrNull ?? 'Not selected';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Event Summary', style: AppTypography.heading1()),
        const SizedBox(height: 16),
        FeshtaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                draft.title.isEmpty
                    ? '${draft.eventType} Celebration'
                    : draft.title,
                style: AppTypography.heading2(),
              ),
              const SizedBox(height: 8),
              Text('Type: ${draft.eventType}', style: AppTypography.bodyMedium()),
              Text('Guests: ${draft.guestCount}',
                  style: AppTypography.bodyMedium()),
              Text('Venue: $venueName', style: AppTypography.bodyMedium()),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Estimated Cost', style: AppTypography.label()),
                  Text(
                    Formatters.currency(estimate),
                    style: AppTypography.heading2(color: AppColors.champagneGold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
