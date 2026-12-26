import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqlite_async/sqlite_async.dart';

import 'package:expirygo/core/database/app_database.dart';

final appSettingsLocalDatasourceProvider =
    Provider<AppSettingsLocalDatasource>(
  (ref) => AppSettingsLocalDatasource(ref.watch(appDatabaseProvider)),
);

class AppSettingsLocalDatasource {
  AppSettingsLocalDatasource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<SqliteDatabase> _open() => _appDatabase.open();

  Future<String?> getValue(String key) async {
    final database = await _open();
    final row = await database.getOptional(
      'SELECT value FROM app_settings WHERE key = ?',
      [key],
    );
    return row?['value'] as String?;
  }

  Future<void> setValue(String key, String value) async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute(
        'INSERT OR REPLACE INTO app_settings (key, value) VALUES (?, ?)',
        [key, value],
      );
    });
  }

  Future<void> remove(String key) async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute('DELETE FROM app_settings WHERE key = ?', [key]);
    });
  }
}
