import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/features/categories/data/datasources/category_local_datasource.dart';
import 'package:expirygo/features/categories/domain/entities/category.dart';
import 'package:expirygo/features/categories/domain/repositories/category_repository.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => SqliteCategoryRepository(ref.watch(categoryLocalDatasourceProvider)),
);

class SqliteCategoryRepository implements CategoryRepository {
  const SqliteCategoryRepository(this._datasource);

  final CategoryLocalDatasource _datasource;

  @override
  Future<List<Category>> getAll() async {
    final models = await _datasource.getAll();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> updateReminderDays(
    String id,
    int reminderDays,
    int? secondaryReminderDays,
  ) {
    return _datasource.updateReminderDays(
      id,
      reminderDays,
      secondaryReminderDays,
    );
  }

  @override
  Future<void> updateCategory(Category category) {
    return _datasource.updateCategory(
      id: category.id,
      name: category.name,
      iconKey: category.iconKey,
      colorValue: category.colorValue,
      reminderDays: category.reminderDays,
      secondaryReminderDays: category.secondaryReminderDays,
    );
  }

  @override
  Future<void> deleteAndReassign(String id, String reassignId) {
    return _datasource.deleteAndReassign(id, reassignId);
  }

  @override
  Future<Category> create({
    required String name,
    required String iconKey,
    required int colorValue,
    required int reminderDays,
    int? secondaryReminderDays,
  }) async {
    final model = await _datasource.create(
      name: name,
      iconKey: iconKey,
      colorValue: colorValue,
      reminderDays: reminderDays,
      secondaryReminderDays: secondaryReminderDays,
    );
    return model.toEntity();
  }
}
