class Product {
  const Product({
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
}
