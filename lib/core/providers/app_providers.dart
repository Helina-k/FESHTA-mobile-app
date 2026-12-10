import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/catalog_item_model.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/models/event_booking_model.dart';
import '../../data/models/user_model.dart';

/// Currently authenticated user (null = logged out).
final currentUserProvider = StateProvider<AppUser?>((ref) => null);

/// All users (managed by Admin).
class UsersNotifier extends StateNotifier<List<AppUser>> {
  UsersNotifier() : super(MockData.users);

  void toggleActive(String userId) {
    state = [
      for (final u in state)
        if (u.id == userId) u.copyWith(isActive: !u.isActive) else u,
    ];
  }

  void deleteUser(String userId) {
    state = state.where((u) => u.id != userId).toList();
  }
}

final usersProvider =
    StateNotifierProvider<UsersNotifier, List<AppUser>>((ref) {
  return UsersNotifier();
});

/// Catalog items (managed by Operations Staff).
class CatalogNotifier extends StateNotifier<List<CatalogItem>> {
  CatalogNotifier() : super(MockData.catalogItems);

  void addItem(CatalogItem item) {
    state = [item, ...state];
  }

  void updateItem(CatalogItem updated) {
    state = [
      for (final item in state)
        if (item.id == updated.id) updated else item,
    ];
  }

  void toggleActive(String id) {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(isActive: !item.isActive) else item,
    ];
  }

  void deleteItem(String id) {
    state = state.where((i) => i.id != id).toList();
  }
}

final catalogProvider =
    StateNotifierProvider<CatalogNotifier, List<CatalogItem>>((ref) {
  return CatalogNotifier();
});

/// Event packages (managed by Operations Staff).
class PackagesNotifier extends StateNotifier<List<EventPackage>> {
  PackagesNotifier() : super(MockData.packages);

  void addPackage(EventPackage pkg) {
    state = [pkg, ...state];
  }

  void updatePackage(EventPackage updated) {
    state = [
      for (final p in state)
        if (p.id == updated.id) updated else p,
    ];
  }

  void toggleActive(String id) {
    state = [
      for (final p in state)
        if (p.id == id) p.copyWith(isActive: !p.isActive) else p,
    ];
  }
}

final packagesProvider =
    StateNotifierProvider<PackagesNotifier, List<EventPackage>>((ref) {
  return PackagesNotifier();
});

/// Bookings (shared between Customer, Operations, and Admin).
class BookingsNotifier extends StateNotifier<List<EventBooking>> {
  BookingsNotifier() : super(MockData.bookings);

  void addBooking(EventBooking booking) {
    state = [booking, ...state];
  }

  void updateStatus(String bookingId, BookingStatus status) {
    state = [
      for (final b in state)
        if (b.id == bookingId) b.copyWith(status: status) else b,
    ];
  }
}

final bookingsProvider =
    StateNotifierProvider<BookingsNotifier, List<EventBooking>>((ref) {
  return BookingsNotifier();
});

/// Event Creation Wizard Draft.
class EventDraftNotifier extends StateNotifier<EventDraft> {
  EventDraftNotifier() : super(const EventDraft());

  void update(EventDraft Function(EventDraft current) fn) {
    state = fn(state);
  }

  void toggleSelection(List<String> current, String id,
      EventDraft Function(List<String> next) apply) {
    final next = List<String>.from(current);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = apply(next);
  }

  void reset() {
    state = const EventDraft();
  }
}

final eventDraftProvider =
    StateNotifierProvider<EventDraftNotifier, EventDraft>((ref) {
  return EventDraftNotifier();
});

/// Concierge Chat Messages.
class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  ChatNotifier() : super(MockData.chatMessages);

  void sendMessage(String text, {required String senderName, required bool isFromCustomer}) {
    if (text.trim().isEmpty) return;
    state = [
      ...state,
      ChatMessage(
        id: 'm-${DateTime.now().millisecondsSinceEpoch}',
        senderName: senderName,
        isFromCustomer: isFromCustomer,
        text: text.trim(),
        timestamp: DateTime.now(),
      ),
    ];
  }
}

final chatProvider =
    StateNotifierProvider<ChatNotifier, List<ChatMessage>>((ref) {
  return ChatNotifier();
});

/// Notifications.
class NotificationsNotifier extends StateNotifier<List<AppNotification>> {
  NotificationsNotifier() : super(MockData.notifications);

  void markAllRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<AppNotification>>((ref) {
  return NotificationsNotifier();
});
