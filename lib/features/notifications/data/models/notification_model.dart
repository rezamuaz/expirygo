import 'package:expirygo/features/notifications/domain/entities/notification_item.dart';

class NotificationModel {
  const NotificationModel({
    this.id,
    required this.productId,
    required this.type,
    required this.productName,
    required this.productBatch,
    required this.expiryDate,
    required this.isRead,
    required this.createdAt,
  });

  final int? id;
  final int productId;
  final NotificationType type;
  final String productName;
  final String productBatch;
  final DateTime expiryDate;
  final bool isRead;
  final DateTime createdAt;

  factory NotificationModel.fromRow(Map<String, Object?> row) {
    final typeName = row['notification_type'] as String;
    final type = NotificationType.values.firstWhere(
      (value) => value.name == typeName,
      orElse: () => NotificationType.expiringSoon,
    );
    return NotificationModel(
      id: row['id'] as int?,
      productId: row['product_id'] as int,
      type: type,
      productName: row['product_name'] as String,
      productBatch: row['product_batch'] as String,
      expiryDate: DateTime.fromMillisecondsSinceEpoch(row['expiry_date'] as int),
      isRead: (row['is_read'] as int? ?? 0) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
    );
  }

  NotificationItem toEntity() {
    return NotificationItem(
      id: id,
      productId: productId,
      type: type,
      productName: productName,
      productBatch: productBatch,
      expiryDate: expiryDate,
      isRead: isRead,
      createdAt: createdAt,
    );
  }
}
