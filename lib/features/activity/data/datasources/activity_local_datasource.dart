import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqlite_async/sqlite_async.dart';

import 'package:expirygo/core/database/app_database.dart';
import 'package:expirygo/features/activity/data/models/activity_model.dart';

final activityLocalDatasourceProvider = Provider<ActivityLocalDatasource>(
  (ref) => ActivityLocalDatasource(ref.watch(appDatabaseProvider)),
);

class ActivityLocalDatasource {
  ActivityLocalDatasource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<SqliteDatabase> _open() => _appDatabase.open();

  Future<List<ActivityModel>> getAll() async {
    final database = await _open();
    final rows = await database.getAll(
      'SELECT * FROM activity_log ORDER BY created_at DESC',
    );
    return rows
        .map((row) => ActivityModel.fromRow(Map<String, Object?>.from(row)))
        .toList();
  }

  Future<void> insert(ActivityModel entry) async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO activity_log (type, product_name, quantity_change, created_at) '
        'VALUES (?, ?, ?, ?)',
        [
          entry.type.name,
          entry.productName,
          entry.quantityChange,
          entry.createdAt.millisecondsSinceEpoch,
        ],
      );
    });
  }

  Future<void> clear() async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute('DELETE FROM activity_log');
    });
  }
}
