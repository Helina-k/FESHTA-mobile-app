class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderName,
    required this.isFromCustomer,
    required this.text,
    required this.timestamp,
  });

  final String id;
  final String senderName;
  final bool isFromCustomer;
  final String text;
  final DateTime timestamp;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}
