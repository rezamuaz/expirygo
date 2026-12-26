class Category {
  const Category({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.reminderDays,
    this.secondaryReminderDays,
  });

  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final int reminderDays;
  final int? secondaryReminderDays;
}
