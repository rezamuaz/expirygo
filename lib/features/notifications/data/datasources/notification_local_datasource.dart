import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqlite_async/sqlite_async.dart';

import 'package:expirygo/core/database/app_database.dart';
import 'package:expirygo/features/notifications/data/models/notification_model.dart';
import 'package:expirygo/features/notifications/domain/entities/notification_item.dart';

final notificationLocalDatasourceProvider =
    Provider<NotificationLocalDatasource>(
  (ref) => NotificationLocalDatasource(ref.watch(appDatabaseProvider)),
);

class NotificationLocalDatasource {
  NotificationLocalDatasource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<SqliteDatabase> _open() => _appDatabase.open();

  Future<List<NotificationModel>> getAll() async {
    final database = await _open();
    final rows = await database.getAll(
      'SELECT * FROM notifications ORDER BY created_at DESC',
    );
    return rows
        .map((row) => NotificationModel.fromRow(Map<String, Object?>.from(row)))
        .toList();
  }

  Future<void> syncNotifications(List<NotificationItem> items) async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      for (final item in items) {
        final existing = await tx.getOptional(
          'SELECT id, product_name, product_batch, expiry_date '
          'FROM notifications WHERE product_id = ? AND notification_type = ?',
          [item.productId, item.type.name],
        );

        if (existing == null) {
          await tx.execute(
            'INSERT INTO notifications '
            '(product_id, notification_type, product_name, product_batch, '
            'expiry_date, is_read, created_at) '
            'VALUES (?, ?, ?, ?, ?, 0, ?)',
            [
              item.productId,
              item.type.name,
              item.productName,
              item.productBatch,
              item.expiryDate.millisecondsSinceEpoch,
              item.createdAt.millisecondsSinceEpoch,
            ],
          );
        } else {
          final changed =
              existing['product_name'] != item.productName ||
                  existing['product_batch'] != item.productBatch ||
                  existing['expiry_date'] !=
                      item.expiryDate.millisecondsSinceEpoch;
          if (changed) {
            await tx.execute(
              'UPDATE notifications SET product_name = ?, product_batch = ?, '
              'expiry_date = ?, is_read = 0 WHERE id = ?',
              [
                item.productName,
                item.productBatch,
                item.expiryDate.millisecondsSinceEpoch,
                existing['id'] as int,
              ],
            );
          }
        }
      }

      final expectedKeys = items
          .map((item) => '${item.productId}:${item.type.name}')
          .toSet();
      final existingRows = await tx.getAll(
        'SELECT id, product_id, notification_type FROM notifications',
      );
      for (final row in existingRows) {
        final key = '${row['product_id']}:${row['notification_type']}';
        if (!expectedKeys.contains(key)) {
          await tx.execute(
            'DELETE FROM notifications WHERE id = ?',
            [row['id']],
          );
        }
      }
    });
  }

  Future<void> markAllAsRead() async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute('UPDATE notifications SET is_read = 1');
    });
  }
}
