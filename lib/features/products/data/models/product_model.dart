import 'package:expirygo/features/products/domain/entities/product.dart';

class ProductModel {
  const ProductModel({
    this.id,
    this.productId,
    required this.name,
    required this.batch,
    this.categoryId,
    required this.expiryDate,
    this.manufactureDate,
    this.quantity,
    this.location,
    this.barcode,
    this.photoPath,
    this.notes,
    this.notificationsEnabled = true,
    required this.createdAt,
  });

  final int? id;
  final int? productId;
  final String name;
  final String batch;
  final String? categoryId;
  final DateTime expiryDate;
  final DateTime? manufactureDate;
  final int? quantity;
  final String? location;
  final String? barcode;
  final String? photoPath;
  final String? notes;
  final bool notificationsEnabled;
  final DateTime createdAt;

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      productId: product.productId,
      name: product.name,
      batch: product.batch,
      categoryId: product.categoryId,
      expiryDate: product.expiryDate,
      manufactureDate: product.manufactureDate,
      quantity: product.quantity,
      location: product.location,
      barcode: product.barcode,
      photoPath: product.photoPath,
      notes: product.notes,
      notificationsEnabled: product.notificationsEnabled,
      createdAt: product.createdAt,
    );
  }

  factory ProductModel.fromRow(Map<String, Object?> row) {
    final manufactureDate =
        (row['manufacture_date'] as int?) ?? (row['purchase_date'] as int?);
    return ProductModel(
      id: row['id'] as int?,
      productId: row['product_id'] as int?,
      name: row['name'] as String,
      batch: (row['batch'] as String?) ?? '',
      categoryId: row['category_id'] as String?,
      expiryDate: DateTime.fromMillisecondsSinceEpoch(row['expiry_date'] as int),
      manufactureDate: manufactureDate == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(manufactureDate),
      quantity: row['quantity'] as int?,
      location: row['location'] as String?,
      barcode: row['barcode'] as String?,
      photoPath: row['photo_path'] as String?,
      notes: row['notes'] as String?,
      notificationsEnabled:
          (row['notifications_enabled'] as int? ?? 1) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
    );
  }

  Product toEntity() {
    return Product(
      id: id,
      productId: productId,
      name: name,
      batch: batch,
      categoryId: categoryId,
      expiryDate: expiryDate,
      manufactureDate: manufactureDate,
      quantity: quantity,
      location: location,
      barcode: barcode,
      photoPath: photoPath,
      notes: notes,
      notificationsEnabled: notificationsEnabled,
      createdAt: createdAt,
    );
  }
}
