enum NotificationType { expiringSoon, expired }

class NotificationItem {
  const NotificationItem({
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
}
