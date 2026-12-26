import 'package:expirygo/features/shopping/domain/entities/shopping_item.dart';

class ShoppingItemModel {
  const ShoppingItemModel({
    this.id,
    required this.name,
    this.quantity,
    required this.isChecked,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final int? quantity;
  final bool isChecked;
  final DateTime createdAt;

  factory ShoppingItemModel.fromRow(Map<String, Object?> row) {
    return ShoppingItemModel(
      id: row['id'] as int?,
      name: row['name'] as String,
      quantity: row['quantity'] as int?,
      isChecked: (row['is_checked'] as int? ?? 0) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
    );
  }

  ShoppingItem toEntity() {
    return ShoppingItem(
      id: id,
      name: name,
      quantity: quantity,
      isChecked: isChecked,
      createdAt: createdAt,
    );
  }
}
