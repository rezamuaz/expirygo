import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite_async/sqlite_async.dart';

final appDatabaseProvider = Provider<AppDatabase>((_) => AppDatabase());

class AppDatabase {
  AppDatabase({this.databasePath});

  final String? databasePath;
  SqliteDatabase? _database;

  Future<SqliteDatabase> open() async {
    final existing = _database;
    if (existing != null) return existing;

    final docsDirectory = await getApplicationDocumentsDirectory();
    final path = databasePath ?? p.join(docsDirectory.path, 'expirygo.db');
    if (databasePath == null) {
      final oldFile = File(p.join(docsDirectory.path, 'expire.db'));
      if (await oldFile.exists() && !await File(path).exists()) {
        await oldFile.rename(path);
      }
    }
    final database = SqliteDatabase(path: path);
    await database.initialize();
    await _migrate(database);
    _database = database;
    return database;
  }

  Future<void> _migrate(SqliteDatabase database) async {
    await database.writeTransaction((tx) async {
      await tx.execute(
        'CREATE TABLE IF NOT EXISTS products ('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'name TEXT NOT NULL, '
        'batch TEXT NOT NULL DEFAULT \'\', '
        'category_id TEXT, '
        'expiry_date INTEGER NOT NULL, '
        'purchase_date INTEGER, '
        'quantity INTEGER, '
        'notes TEXT, '
        'created_at INTEGER NOT NULL)',
      );

      final productColumns = await tx.getAll('PRAGMA table_info(products)');
      final columnNames =
          productColumns.map((row) => row['name'] as String).toSet();
      if (!columnNames.contains('batch')) {
        await tx.execute(
          'ALTER TABLE products ADD COLUMN batch TEXT NOT NULL DEFAULT \'\'',
        );
      }
      if (!columnNames.contains('category_id')) {
        await tx.execute(
          'ALTER TABLE products ADD COLUMN category_id TEXT',
        );
      }
      if (!columnNames.contains('purchase_date')) {
        await tx.execute(
          'ALTER TABLE products ADD COLUMN purchase_date INTEGER',
        );
      }

      await tx.execute(
        'CREATE TABLE IF NOT EXISTS categories ('
        'id TEXT PRIMARY KEY, '
        'name TEXT NOT NULL, '
        'icon_key TEXT NOT NULL, '
        'color_value INTEGER NOT NULL, '
        'reminder_days INTEGER NOT NULL DEFAULT 7, '
        'reminder_days_secondary INTEGER, '
        'created_at INTEGER NOT NULL)',
      );
      final categoryColumns = await tx.getAll('PRAGMA table_info(categories)');
      final categoryColumnNames =
          categoryColumns.map((row) => row['name'] as String).toSet();
      if (!categoryColumnNames.contains('reminder_days')) {
        await tx.execute(
          'ALTER TABLE categories '
          'ADD COLUMN reminder_days INTEGER NOT NULL DEFAULT 7',
        );
      }
      if (!categoryColumnNames.contains('reminder_days_secondary')) {
        await tx.execute(
          'ALTER TABLE categories '
          'ADD COLUMN reminder_days_secondary INTEGER',
        );
      }

      await tx.execute(
        'CREATE TABLE IF NOT EXISTS app_settings ('
        'key TEXT PRIMARY KEY, '
        'value TEXT NOT NULL)',
      );

      await tx.execute(
        'CREATE TABLE IF NOT EXISTS notifications ('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'product_id INTEGER NOT NULL, '
        'notification_type TEXT NOT NULL, '
        'product_name TEXT NOT NULL, '
        'product_batch TEXT NOT NULL, '
        'expiry_date INTEGER NOT NULL, '
        'is_read INTEGER NOT NULL DEFAULT 0, '
        'created_at INTEGER NOT NULL, '
        'UNIQUE(product_id, notification_type))',
      );

      await tx.execute(
        'CREATE TABLE IF NOT EXISTS activity_log ('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'type TEXT NOT NULL, '
        'product_name TEXT NOT NULL, '
        'quantity_change INTEGER NOT NULL DEFAULT 0, '
        'created_at INTEGER NOT NULL)',
      );

      await tx.execute(
        'CREATE TABLE IF NOT EXISTS shopping_items ('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'name TEXT NOT NULL, '
        'quantity INTEGER, '
        'is_checked INTEGER NOT NULL DEFAULT 0, '
        'created_at INTEGER NOT NULL)',
      );

      await tx.execute(
        'CREATE TABLE IF NOT EXISTS users ('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'email TEXT NOT NULL UNIQUE, '
        'password_hash TEXT NOT NULL, '
        'password_salt TEXT NOT NULL, '
        'created_at INTEGER NOT NULL)',
      );
    });
  }

  Future<void> close() async {
    final database = _database;
    if (database == null) return;
    await database.close();
    _database = null;
  }
}
