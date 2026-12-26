import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqlite_async/sqlite_async.dart';

import 'package:expirygo/core/database/app_database.dart';

final authSessionLocalDatasourceProvider =
    Provider<AuthSessionLocalDatasource>(
  (ref) => AuthSessionLocalDatasource(ref.watch(appDatabaseProvider)),
);

class AuthSessionLocalDatasource {
  AuthSessionLocalDatasource(this._appDatabase);

  final AppDatabase _appDatabase;

  static const _emailKey = 'auth_email';
  static const _lastActiveKey = 'auth_last_active';

  Future<SqliteDatabase> _open() => _appDatabase.open();

  Future<void> saveSession(String email) async {
    final database = await _open();
    final now = DateTime.now().millisecondsSinceEpoch.toString();
    await database.writeTransaction((tx) async {
      await tx.execute(
        'INSERT OR REPLACE INTO app_settings (key, value) VALUES (?, ?)',
        [_emailKey, email],
      );
      await tx.execute(
        'INSERT OR REPLACE INTO app_settings (key, value) VALUES (?, ?)',
        [_lastActiveKey, now],
      );
    });
  }

  Future<String?> restoreSession({Duration? maxInactivity}) async {
    final database = await _open();
    final emailRow = await database.getOptional(
      'SELECT value FROM app_settings WHERE key = ?',
      [_emailKey],
    );
    final email = emailRow?['value'] as String?;
    if (email == null || email.isEmpty) return null;

    final lastActiveRow = await database.getOptional(
      'SELECT value FROM app_settings WHERE key = ?',
      [_lastActiveKey],
    );
    final lastActiveMs = int.tryParse((lastActiveRow?['value'] as String?) ?? '');
    if (lastActiveMs != null && maxInactivity != null) {
      final lastActive = DateTime.fromMillisecondsSinceEpoch(lastActiveMs);
      if (DateTime.now().difference(lastActive) > maxInactivity) {
        await clearSession();
        return null;
      }
    }

    await touchSession();
    return email;
  }

  Future<void> touchSession() async {
    final database = await _open();
    final now = DateTime.now().millisecondsSinceEpoch.toString();
    await database.writeTransaction((tx) async {
      await tx.execute(
        'INSERT OR REPLACE INTO app_settings (key, value) VALUES (?, ?)',
        [_lastActiveKey, now],
      );
    });
  }

  Future<void> clearSession() async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute(
        'DELETE FROM app_settings WHERE key IN (?, ?)',
        [_emailKey, _lastActiveKey],
      );
    });
  }
}
