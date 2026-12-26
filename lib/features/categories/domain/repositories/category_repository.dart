import 'package:expirygo/features/categories/domain/entities/category.dart';

abstract class CategoryRepository {
  Future<List<Category>> getAll();
  Future<void> updateReminderDays(
    String id,
    int reminderDays,
    int? secondaryReminderDays,
  );
  Future<void> updateCategory(Category category);
  Future<void> deleteAndReassign(String id, String reassignId);
  Future<Category> create({
    required String name,
    required String iconKey,
    required int colorValue,
    required int reminderDays,
    int? secondaryReminderDays,
  });
}
