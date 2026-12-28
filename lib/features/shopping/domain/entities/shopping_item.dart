class ShoppingItem {
  const ShoppingItem({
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
}
