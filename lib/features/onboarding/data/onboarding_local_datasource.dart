import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqlite_async/sqlite_async.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/database/app_database.dart';

final onboardingLocalDatasourceProvider =
    Provider<OnboardingLocalDatasource>(
  (ref) => OnboardingLocalDatasource(ref.watch(appDatabaseProvider)),
);

class OnboardingLocalDatasource {
  OnboardingLocalDatasource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<SqliteDatabase> _open() => _appDatabase.open();

  Future<bool> hasSeenOnboarding() async {
    final database = await _open();
    final row = await database.getOptional(
      'SELECT value FROM app_settings WHERE key = ?',
      [ConstantKeys.onboardingSeenKey],
    );
    return row != null;
  }

  Future<void> markSeen() async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute(
        'INSERT OR REPLACE INTO app_settings (key, value) VALUES (?, ?)',
        [ConstantKeys.onboardingSeenKey, '1'],
      );
    });
  }
}
