import 'package:expirygo/features/activity/domain/entities/activity_entry.dart';

class ActivityModel {
  const ActivityModel({
    this.id,
    required this.type,
    required this.productName,
    required this.quantityChange,
    required this.createdAt,
  });

  final int? id;
  final ActivityType type;
  final String productName;
  final int quantityChange;
  final DateTime createdAt;

  factory ActivityModel.fromRow(Map<String, Object?> row) {
    final typeName = row['type'] as String;
    return ActivityModel(
      id: row['id'] as int?,
      type: ActivityType.values.firstWhere(
        (value) => value.name == typeName,
        orElse: () => ActivityType.added,
      ),
      productName: row['product_name'] as String,
      quantityChange: (row['quantity_change'] as int?) ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
    );
  }

  ActivityEntry toEntity() {
    return ActivityEntry(
      id: id,
      type: type,
      productName: productName,
      quantityChange: quantityChange,
      createdAt: createdAt,
    );
  }
}
