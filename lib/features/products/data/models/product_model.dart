import 'package:expirygo/features/products/domain/entities/product.dart';

class ProductModel {
  const ProductModel({
    this.id,
    required this.name,
    required this.batch,
    this.categoryId,
    required this.expiryDate,
    this.purchaseDate,
    this.quantity,
    this.notes,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String batch;
  final String? categoryId;
  final DateTime expiryDate;
  final DateTime? purchaseDate;
  final int? quantity;
  final String? notes;
  final DateTime createdAt;

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      name: product.name,
      batch: product.batch,
      categoryId: product.categoryId,
      expiryDate: product.expiryDate,
      purchaseDate: product.purchaseDate,
      quantity: product.quantity,
      notes: product.notes,
      createdAt: product.createdAt,
    );
  }

  factory ProductModel.fromRow(Map<String, Object?> row) {
    final purchaseDate = row['purchase_date'] as int?;
    return ProductModel(
      id: row['id'] as int?,
      name: row['name'] as String,
      batch: (row['batch'] as String?) ?? '',
      categoryId: row['category_id'] as String?,
      expiryDate: DateTime.fromMillisecondsSinceEpoch(row['expiry_date'] as int),
      purchaseDate: purchaseDate == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(purchaseDate),
      quantity: row['quantity'] as int?,
      notes: row['notes'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
    );
  }

  Product toEntity() {
    return Product(
      id: id,
      name: name,
      batch: batch,
      categoryId: categoryId,
      expiryDate: expiryDate,
      purchaseDate: purchaseDate,
      quantity: quantity,
      notes: notes,
      createdAt: createdAt,
    );
  }
}
