class CustomerNotifications {
  final int unreadCount;
  final String? readThrough;
  final List<NotificationItem> items;

  const CustomerNotifications({
    required this.unreadCount,
    this.readThrough,
    required this.items,
  });
}

class NotificationItem {
  final String id;
  final String type;
  final String title;
  final String body;
  final String createdAt;
  final bool isRead;

  const NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
  });
}