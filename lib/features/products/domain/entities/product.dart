class Product {
  const Product({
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
}
