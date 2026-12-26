import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/features/notifications/data/datasources/notification_local_datasource.dart';
import 'package:expirygo/features/notifications/domain/entities/notification_item.dart';
import 'package:expirygo/features/notifications/domain/repositories/notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => SqliteNotificationRepository(
    ref.watch(notificationLocalDatasourceProvider),
  ),
);

class SqliteNotificationRepository implements NotificationRepository {
  const SqliteNotificationRepository(this._datasource);

  final NotificationLocalDatasource _datasource;

  @override
  Future<List<NotificationItem>> getAll() async {
    final models = await _datasource.getAll();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> syncNotifications(List<NotificationItem> items) {
    return _datasource.syncNotifications(items);
  }

  @override
  Future<void> markAllAsRead() {
    return _datasource.markAllAsRead();
  }
}
