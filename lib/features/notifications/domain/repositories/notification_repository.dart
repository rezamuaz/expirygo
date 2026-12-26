import 'package:expirygo/features/notifications/domain/entities/notification_item.dart';

abstract class NotificationRepository {
  Future<List<NotificationItem>> getAll();
  Future<void> syncNotifications(List<NotificationItem> items);
  Future<void> markAllAsRead();
}
