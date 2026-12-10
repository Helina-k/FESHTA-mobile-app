enum BookingStatus {
  pending('Pending Review'),
  confirmed('Confirmed'),
  inProgress('In Progress'),
  completed('Completed'),
  cancelled('Cancelled');

  const BookingStatus(this.label);
  final String label;
}

class EventBooking {
  const EventBooking({
    required this.id,
    required this.title,
    required this.eventType,
    required this.customerId,
    required this.customerName,
    required this.eventDate,
    required this.guestCount,
    required this.venueName,
    required this.selectedServices,
    required this.totalBudget,
    required this.estimatedCost,
    required this.status,
    this.notes = '',
  });

  final String id;
  final String title;
  final String eventType;
  final String customerId;
  final String customerName;
  final DateTime eventDate;
  final int guestCount;
  final String venueName;
  final List<String> selectedServices;
  final double totalBudget;
  final double estimatedCost;
  final BookingStatus status;
  final String notes;

  EventBooking copyWith({
    BookingStatus? status,
    String? notes,
  }) {
    return EventBooking(
      id: id,
      title: title,
      eventType: eventType,
      customerId: customerId,
      customerName: customerName,
      eventDate: eventDate,
      guestCount: guestCount,
      venueName: venueName,
      selectedServices: selectedServices,
      totalBudget: totalBudget,
      estimatedCost: estimatedCost,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }
}

class EventDraft {
  const EventDraft({
    this.eventType = 'Wedding',
    this.title = '',
    this.eventDate,
    this.startTime = '10:00 AM',
    this.notes = '',
    this.guestCount = 120,
    this.selectedFoodIds = const [],
    this.selectedDrinkIds = const [],
    this.selectedDecorationIds = const [],
    this.selectedEntertainmentIds = const [],
    this.selectedVenueId,
    this.targetBudget = 250000,
  });

  final String eventType;
  final String title;
  final DateTime? eventDate;
  final String startTime;
  final String notes;
  final int guestCount;
  final List<String> selectedFoodIds;
  final List<String> selectedDrinkIds;
  final List<String> selectedDecorationIds;
  final List<String> selectedEntertainmentIds;
  final String? selectedVenueId;
  final double targetBudget;

  EventDraft copyWith({
    String? eventType,
    String? title,
    DateTime? eventDate,
    String? startTime,
    String? notes,
    int? guestCount,
    List<String>? selectedFoodIds,
    List<String>? selectedDrinkIds,
    List<String>? selectedDecorationIds,
    List<String>? selectedEntertainmentIds,
    String? selectedVenueId,
    double? targetBudget,
  }) {
    return EventDraft(
      eventType: eventType ?? this.eventType,
      title: title ?? this.title,
      eventDate: eventDate ?? this.eventDate,
      startTime: startTime ?? this.startTime,
      notes: notes ?? this.notes,
      guestCount: guestCount ?? this.guestCount,
      selectedFoodIds: selectedFoodIds ?? this.selectedFoodIds,
      selectedDrinkIds: selectedDrinkIds ?? this.selectedDrinkIds,
      selectedDecorationIds:
          selectedDecorationIds ?? this.selectedDecorationIds,
      selectedEntertainmentIds:
          selectedEntertainmentIds ?? this.selectedEntertainmentIds,
      selectedVenueId: selectedVenueId ?? this.selectedVenueId,
      targetBudget: targetBudget ?? this.targetBudget,
    );
  }
}
