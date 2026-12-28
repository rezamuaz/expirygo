import 'package:expirygo/features/shopping/domain/entities/shopping_item.dart';

class ShoppingItemModel {
  const ShoppingItemModel({
    this.id,
    required this.name,
    this.quantity,
    this.unit,
    this.productId,
    this.isRestock = false,
    required this.isChecked,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final int? quantity;
  final String? unit;
  final int? productId;
  final bool isRestock;
  final bool isChecked;
  final DateTime createdAt;

  factory ShoppingItemModel.fromRow(Map<String, Object?> row) {
    final marked =
        (row['mark'] as int?) ?? (row['is_checked'] as int? ?? 0);
    return ShoppingItemModel(
      id: row['id'] as int?,
      name: row['name'] as String,
      quantity: row['quantity'] as int?,
      unit: row['unit'] as String?,
      productId: row['product_id'] as int?,
      isRestock: (row['is_restock'] as int? ?? 0) == 1,
      isChecked: marked == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
    );
  }

  ShoppingItem toEntity() {
    return ShoppingItem(
      id: id,
      name: name,
      quantity: quantity,
      unit: unit,
      productId: productId,
      isRestock: isRestock,
      isChecked: isChecked,
      createdAt: createdAt,
    );
  }
}
