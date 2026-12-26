class ShoppingItem {
  const ShoppingItem({
    this.id,
    required this.name,
    this.quantity,
    this.productId,
    required this.isChecked,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final int? quantity;
  final int? productId;
  final bool isChecked;
  final DateTime createdAt;
}
