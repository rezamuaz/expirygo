class ShoppingItem {
  const ShoppingItem({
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
}
