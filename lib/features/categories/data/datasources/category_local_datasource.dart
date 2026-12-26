import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqlite_async/sqlite_async.dart';
import 'package:uuid/uuid.dart';

import 'package:expirygo/core/database/app_database.dart';
import 'package:expirygo/features/categories/data/models/category_model.dart';
import 'package:expirygo/features/categories/domain/constants/default_categories.dart';

final categoryLocalDatasourceProvider = Provider<CategoryLocalDatasource>(
  (ref) => CategoryLocalDatasource(ref.watch(appDatabaseProvider)),
);

class CategoryLocalDatasource {
  CategoryLocalDatasource(this._appDatabase);

  final AppDatabase _appDatabase;
  bool _defaultsEnsured = false;

  Future<SqliteDatabase> _open() async {
    final database = await _appDatabase.open();
    await _ensureDefaults(database);
    return database;
  }

  Future<void> _ensureDefaults(SqliteDatabase database) async {
    if (_defaultsEnsured) return;

    await database.writeTransaction((tx) async {
      final seeded = await tx.getOptional(
        "SELECT value FROM app_settings WHERE key = 'categories_seeded'",
      );
      if (seeded == null) {
        for (final category in DefaultCategories.values) {
          await tx.execute(
            'INSERT OR IGNORE INTO categories '
            '(id, name, icon_key, color_value, reminder_days, created_at) '
            'VALUES (?, ?, ?, ?, ?, ?)',
            [
              category.id,
              category.name,
              category.iconKey,
              category.colorValue,
              category.reminderDays,
              0,
            ],
          );
        }
        await tx.execute(
          "INSERT OR REPLACE INTO app_settings (key, value) "
          "VALUES ('categories_seeded', '1')",
        );
      }

      final reminderSeeded = await tx.getOptional(
        "SELECT value FROM app_settings WHERE key = "
        "'category_default_reminders_v2_seeded'",
      );
      if (reminderSeeded == null) {
        for (final category in DefaultCategories.values) {
          await tx.execute(
            'UPDATE categories SET reminder_days = ? WHERE id = ?',
            [category.reminderDays, category.id],
          );
        }
        await tx.execute(
          "INSERT OR REPLACE INTO app_settings (key, value) "
          "VALUES ('category_default_reminders_v2_seeded', '1')",
        );
      }
    });
    _defaultsEnsured = true;
  }

  Future<List<CategoryModel>> getAll() async {
    final database = await _open();
    final rows = await database.getAll(
      'SELECT * FROM categories ORDER BY created_at ASC, name ASC',
    );
    return rows
        .map((row) => CategoryModel.fromRow(Map<String, Object?>.from(row)))
        .toList();
  }

  Future<void> updateReminderDays(
    String id,
    int reminderDays,
    int? secondaryReminderDays,
  ) async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute(
        'UPDATE categories SET reminder_days = ?, '
        'reminder_days_secondary = ? WHERE id = ?',
        [reminderDays, secondaryReminderDays, id],
      );
    });
  }

  Future<void> updateCategory({
    required String id,
    required String name,
    required String iconKey,
    required int colorValue,
    required int reminderDays,
    int? secondaryReminderDays,
  }) async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute(
        'UPDATE categories SET name = ?, icon_key = ?, color_value = ?, '
        'reminder_days = ?, reminder_days_secondary = ? WHERE id = ?',
        [
          name,
          iconKey,
          colorValue,
          reminderDays,
          secondaryReminderDays,
          id,
        ],
      );
    });
  }

  Future<void> deleteAndReassign(String id, String reassignId) async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute(
        'UPDATE products SET category_id = ? WHERE category_id = ?',
        [reassignId, id],
      );
      await tx.execute('DELETE FROM categories WHERE id = ?', [id]);
    });
  }

  Future<CategoryModel> create({
    required String name,
    required String iconKey,
    required int colorValue,
    required int reminderDays,
    int? secondaryReminderDays,
  }) async {
    final database = await _open();
    final id = 'custom_${const Uuid().v4()}';
    await database.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO categories '
        '(id, name, icon_key, color_value, reminder_days, '
        'reminder_days_secondary, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?)',
        [
          id,
          name,
          iconKey,
          colorValue,
          reminderDays,
          secondaryReminderDays,
          DateTime.now().millisecondsSinceEpoch,
        ],
      );
    });
    return CategoryModel(
      id: id,
      name: name,
      iconKey: iconKey,
      colorValue: colorValue,
      reminderDays: reminderDays,
      secondaryReminderDays: secondaryReminderDays,
    );
  }
}
