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
        'product_id INTEGER, '
        'unit TEXT, '
        'mark INTEGER NOT NULL DEFAULT 0, '
        'is_restock INTEGER NOT NULL DEFAULT 0, '
        'created_at INTEGER NOT NULL)',
      );
      final shoppingColumns = await tx.getAll(
        'PRAGMA table_info(shopping_items)',
      );
      final shoppingColumnNames =
          shoppingColumns.map((row) => row['name'] as String).toSet();
      if (!shoppingColumnNames.contains('product_id')) {
        await tx.execute(
          'ALTER TABLE shopping_items ADD COLUMN product_id INTEGER',
        );
      }
      if (!shoppingColumnNames.contains('unit')) {
        await tx.execute(
          'ALTER TABLE shopping_items ADD COLUMN unit TEXT',
        );
      }
      if (!shoppingColumnNames.contains('is_restock')) {
        await tx.execute(
          'ALTER TABLE shopping_items '
          'ADD COLUMN is_restock INTEGER NOT NULL DEFAULT 0',
        );
      }
      if (!shoppingColumnNames.contains('mark')) {
        await tx.execute(
          'ALTER TABLE shopping_items '
          'ADD COLUMN mark INTEGER NOT NULL DEFAULT 0',
        );
        if (shoppingColumnNames.contains('is_checked')) {
          await tx.execute(
            'UPDATE shopping_items SET mark = is_checked WHERE mark = 0',
          );
        }
      }

      await tx.execute(
        'CREATE TABLE IF NOT EXISTS users ('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'email TEXT NOT NULL UNIQUE, '
        'password_hash TEXT NOT NULL, '
        'password_salt TEXT NOT NULL, '
        'created_at INTEGER NOT NULL)',
      );

      await _migrateProducts(tx);
    });
  }

  Future<void> _migrateProducts(SqliteWriteContext tx) async {
    final tableRows = await tx.getAll(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN "
      "('products', 'product_batches', 'products_legacy')",
    );
    final tableNames =
        tableRows.map((row) => row['name'] as String).toSet();
    final hasProducts = tableNames.contains('products');
    final hasBatches = tableNames.contains('product_batches');

    var needsLegacyMigration = false;
    if (hasProducts && !hasBatches) {
      final legacyColumns = await tx.getAll('PRAGMA table_info(products)');
      final legacyColumnNames =
          legacyColumns.map((row) => row['name'] as String).toSet();
      if (legacyColumnNames.contains('expiry_date') ||
          legacyColumnNames.contains('batch')) {
        needsLegacyMigration = true;
      }
    }

    if (needsLegacyMigration) {
      await tx.execute('DROP TABLE IF EXISTS products_legacy');
      await tx.execute('ALTER TABLE products RENAME TO products_legacy');
    }

    await tx.execute(
      'CREATE TABLE IF NOT EXISTS products ('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'name TEXT NOT NULL, '
      'category_id TEXT, '
      'barcode TEXT, '
      'photo_path TEXT, '
      'created_at INTEGER NOT NULL)',
    );
    final productColumns = await tx.getAll('PRAGMA table_info(products)');
    final productColumnNames =
        productColumns.map((row) => row['name'] as String).toSet();
    if (!productColumnNames.contains('category_id')) {
      await tx.execute('ALTER TABLE products ADD COLUMN category_id TEXT');
    }
    if (!productColumnNames.contains('barcode')) {
      await tx.execute('ALTER TABLE products ADD COLUMN barcode TEXT');
    }
    if (!productColumnNames.contains('photo_path')) {
      await tx.execute('ALTER TABLE products ADD COLUMN photo_path TEXT');
    }

    await tx.execute(
      'CREATE TABLE IF NOT EXISTS product_batches ('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'product_id INTEGER NOT NULL, '
      'batch TEXT NOT NULL DEFAULT \'\', '
      'quantity INTEGER, '
      'expiry_date INTEGER NOT NULL, '
      'manufacture_date INTEGER, '
      'location TEXT, '
      'notifications_enabled INTEGER NOT NULL DEFAULT 1, '
      'notes TEXT, '
      'created_at INTEGER NOT NULL)',
    );
    final batchColumns = await tx.getAll('PRAGMA table_info(product_batches)');
    final batchColumnNames =
        batchColumns.map((row) => row['name'] as String).toSet();
    if (!batchColumnNames.contains('manufacture_date')) {
      await tx.execute(
        'ALTER TABLE product_batches ADD COLUMN manufacture_date INTEGER',
      );
    }
    if (!batchColumnNames.contains('location')) {
      await tx.execute(
        'ALTER TABLE product_batches ADD COLUMN location TEXT',
      );
    }
    if (!batchColumnNames.contains('notifications_enabled')) {
      await tx.execute(
        'ALTER TABLE product_batches '
        'ADD COLUMN notifications_enabled INTEGER NOT NULL DEFAULT 1',
      );
    }
    if (!batchColumnNames.contains('notes')) {
      await tx.execute(
        'ALTER TABLE product_batches ADD COLUMN notes TEXT',
      );
    }

    await tx.execute(
      'CREATE INDEX IF NOT EXISTS idx_product_batches_product_id '
      'ON product_batches(product_id)',
    );
    await tx.execute(
      'CREATE INDEX IF NOT EXISTS idx_product_batches_expiry_date '
      'ON product_batches(expiry_date)',
    );

    if (needsLegacyMigration) {
      final legacyRows = await tx.getAll(
        'SELECT * FROM products_legacy ORDER BY id ASC',
      );
      final masterProductIds = <String, int>{};
      final oldProductToBatch = <int, int>{};

      for (final row in legacyRows) {
        final oldId = row['id'] as int;
        final name = (row['name'] as String).trim();
        final categoryId = row['category_id'] as String?;
        final barcode = row['barcode'] as String?;
        final photoPath = row['photo_path'] as String?;
        final createdAt =
            (row['created_at'] as int?) ??
            DateTime.now().millisecondsSinceEpoch;
        final key =
            '${name.toLowerCase()}|${categoryId ?? ''}|${barcode ?? ''}';

        int? productId = masterProductIds[key];
        if (productId == null) {
          await tx.execute(
            'INSERT INTO products '
            '(name, category_id, barcode, photo_path, created_at) '
            'VALUES (?, ?, ?, ?, ?)',
            [name, categoryId, barcode, photoPath, createdAt],
          );
          final inserted = await tx.get('SELECT last_insert_rowid() AS id');
          productId = inserted['id'] as int;
          masterProductIds[key] = productId;
        } else if (photoPath != null && photoPath.isNotEmpty) {
          await tx.execute(
            'UPDATE products SET photo_path = COALESCE(photo_path, ?) '
            'WHERE id = ?',
            [photoPath, productId],
          );
        }

        await tx.execute(
          'INSERT INTO product_batches '
          '(product_id, batch, quantity, expiry_date, manufacture_date, '
          'location, notifications_enabled, notes, created_at) '
          'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [
            productId,
            (row['batch'] as String?) ?? '',
            row['quantity'] as int?,
            row['expiry_date'] as int,
            row['manufacture_date'] as int?,
            row['location'] as String?,
            (row['notifications_enabled'] as int?) ?? 1,
            row['notes'] as String?,
            createdAt,
          ],
        );
        final insertedBatch = await tx.get(
          'SELECT last_insert_rowid() AS id',
        );
        final batchId = insertedBatch['id'] as int;
        oldProductToBatch[oldId] = batchId;
      }

      for (final entry in oldProductToBatch.entries) {
        await tx.execute(
          'UPDATE notifications SET product_id = ? WHERE product_id = ?',
          [entry.value, entry.key],
        );
        await tx.execute(
          'UPDATE shopping_items SET product_id = ? WHERE product_id = ?',
          [entry.value, entry.key],
        );
      }
    }
  }

  Future<void> close() async {
    final database = _database;
    if (database == null) return;
    await database.close();
    _database = null;
  }
}
