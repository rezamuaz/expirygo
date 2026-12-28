import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqlite_async/sqlite_async.dart';

import 'package:expirygo/core/database/app_database.dart';
import 'package:expirygo/features/products/data/models/product_model.dart';

final productLocalDatasourceProvider = Provider<ProductLocalDatasource>(
  (ref) => ProductLocalDatasource(ref.watch(appDatabaseProvider)),
);

class ProductLocalDatasource {
  ProductLocalDatasource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<SqliteDatabase> _open() => _appDatabase.open();

  Future<List<ProductModel>> getAll() async {
    final database = await _open();
    final rows = await database.getAll(
      'SELECT b.id AS id, b.product_id, p.name, p.category_id, p.barcode, '
      'p.photo_path, b.batch, b.expiry_date, b.manufacture_date, b.quantity, '
      'b.location, b.notes, b.notifications_enabled, b.created_at '
      'FROM product_batches b '
      'INNER JOIN products p ON p.id = b.product_id '
      'ORDER BY b.expiry_date ASC',
    );
    return rows
        .map((row) => ProductModel.fromRow(Map<String, Object?>.from(row)))
        .toList();
  }

  Future<int?> findMasterProductId({
    required String name,
    String? categoryId,
    String? barcode,
  }) async {
    final database = await _open();
    final code = barcode?.trim() ?? '';
    if (code.isNotEmpty) {
      final byBarcode = await database.getOptional(
        'SELECT id FROM products WHERE barcode = ? LIMIT 1',
        [code],
      );
      if (byBarcode != null) return byBarcode['id'] as int;
    }
    final byName = await database.getOptional(
      'SELECT id FROM products '
      'WHERE LOWER(TRIM(name)) = LOWER(TRIM(?)) '
      "AND COALESCE(category_id, '') = COALESCE(?, '') "
      'LIMIT 1',
      [name, categoryId],
    );
    return byName?['id'] as int?;
  }

  Future<int> createMasterProduct({
    required String name,
    String? categoryId,
    String? barcode,
    String? photoPath,
    required int createdAt,
  }) async {
    final database = await _open();
    return database.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO products '
        '(name, category_id, barcode, photo_path, created_at) '
        'VALUES (?, ?, ?, ?, ?)',
        [name, categoryId, barcode, photoPath, createdAt],
      );
      final row = await tx.get('SELECT last_insert_rowid() AS id');
      return (row['id'] as int?) ?? 0;
    });
  }

  Future<void> updateMasterProduct({
    required int id,
    required String name,
    String? categoryId,
    String? barcode,
    String? photoPath,
    bool preserveExistingNullable = false,
  }) async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      if (preserveExistingNullable) {
        await tx.execute(
          'UPDATE products SET name = ?, category_id = ?, '
          'barcode = COALESCE(?, barcode), '
          'photo_path = COALESCE(?, photo_path) WHERE id = ?',
          [name, categoryId, barcode, photoPath, id],
        );
      } else {
        await tx.execute(
          'UPDATE products SET name = ?, category_id = ?, barcode = ?, '
          'photo_path = ? WHERE id = ?',
          [name, categoryId, barcode, photoPath, id],
        );
      }
    });
  }

  Future<int> insertBatch(ProductModel product, int productId) async {
    final database = await _open();
    return database.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO product_batches '
        '(product_id, batch, quantity, expiry_date, manufacture_date, location, '
        'notifications_enabled, notes, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          productId,
          product.batch,
          product.quantity,
          product.expiryDate.millisecondsSinceEpoch,
          product.manufactureDate?.millisecondsSinceEpoch,
          product.location,
          product.notificationsEnabled ? 1 : 0,
          product.notes,
          product.createdAt.millisecondsSinceEpoch,
        ],
      );
      final row = await tx.get('SELECT last_insert_rowid() AS id');
      return (row['id'] as int?) ?? 0;
    });
  }

  Future<void> updateBatch(ProductModel product) async {
    final database = await _open();
    final id = product.id;
    if (id == null) return;
    await database.writeTransaction((tx) async {
      await tx.execute(
        'UPDATE product_batches SET batch = ?, quantity = ?, expiry_date = ?, '
        'manufacture_date = ?, location = ?, notifications_enabled = ?, '
        'notes = ? WHERE id = ?',
        [
          product.batch,
          product.quantity,
          product.expiryDate.millisecondsSinceEpoch,
          product.manufactureDate?.millisecondsSinceEpoch,
          product.location,
          product.notificationsEnabled ? 1 : 0,
          product.notes,
          id,
        ],
      );
    });
  }

  Future<void> deleteBatch(int id) async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      final row = await tx.getOptional(
        'SELECT product_id FROM product_batches WHERE id = ?',
        [id],
      );
      if (row == null) return;
      final productId = row['product_id'] as int;
      await tx.execute('DELETE FROM product_batches WHERE id = ?', [id]);
      final remaining = await tx.get(
        'SELECT COUNT(*) AS count FROM product_batches WHERE product_id = ?',
        [productId],
      );
      if (((remaining['count'] as int?) ?? 0) == 0) {
        await tx.execute('DELETE FROM products WHERE id = ?', [productId]);
      }
    });
  }
}
