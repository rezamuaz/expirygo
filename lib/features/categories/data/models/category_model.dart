import 'package:expirygo/features/categories/domain/entities/category.dart';

class CategoryModel {
  const CategoryModel({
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

  factory CategoryModel.fromRow(Map<String, Object?> row) {
    return CategoryModel(
      id: row['id'] as String,
      name: row['name'] as String,
      iconKey: row['icon_key'] as String,
      colorValue: row['color_value'] as int,
      reminderDays: (row['reminder_days'] as int?) ?? 7,
      secondaryReminderDays: row['reminder_days_secondary'] as int?,
    );
  }

  Category toEntity() {
    return Category(
      id: id,
      name: name,
      iconKey: iconKey,
      colorValue: colorValue,
      reminderDays: reminderDays,
      secondaryReminderDays: secondaryReminderDays,
    );
  }
}
