import '../../domain/entity/customer_notification.dart';
import '../../domain/model/customer_model/customer_notification_model.dart';

extension NotificationDataMapper on NotificationData {
  CustomerNotifications toDomain() {
    return CustomerNotifications(
      unreadCount: unreadCount ?? 0,
      readThrough: readThrough,
      items: items?.map((item) => NotificationItem(
        id: item.id ?? '',
        type: item.type ?? 'general',
        title: item.title ?? '',
        body: item.body ?? '',
        createdAt: item.createdAt ?? '',
        isRead: item.read ?? false,
      )).toList() ?? [],
    );
  }
}