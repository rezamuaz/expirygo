import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/core/database/app_database.dart';
import 'package:expirygo/features/auth/data/models/user_model.dart';

final userLocalDatasourceProvider = Provider<UserLocalDatasource>(
  (ref) => UserLocalDatasource(ref.watch(appDatabaseProvider)),
);

class UserLocalDatasource {
  UserLocalDatasource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<UserModel?> findByEmail(String email) async {
    final database = await _appDatabase.open();
    final row = await database.getOptional(
      'SELECT * FROM users WHERE email = ? LIMIT 1',
      [email],
    );
    if (row == null) return null;
    return UserModel.fromRow(Map<String, Object?>.from(row));
  }

  Future<UserModel> createUser({
    required String email,
    required String passwordHash,
    required String passwordSalt,
    required DateTime createdAt,
  }) async {
    final database = await _appDatabase.open();
    return database.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO users (email, password_hash, password_salt, created_at) '
        'VALUES (?, ?, ?, ?)',
        [
          email,
          passwordHash,
          passwordSalt,
          createdAt.millisecondsSinceEpoch,
        ],
      );
      final row = await tx.get('SELECT last_insert_rowid() AS id');
      return UserModel(
        id: (row['id'] as int?) ?? 0,
        email: email,
        passwordHash: passwordHash,
        passwordSalt: passwordSalt,
        createdAt: createdAt,
      );
    });
  }
}
