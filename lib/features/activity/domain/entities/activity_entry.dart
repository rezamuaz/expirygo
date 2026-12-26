enum ActivityType { added, updated, deleted, used, restocked, imported }

class ActivityEntry {
  const ActivityEntry({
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
}
