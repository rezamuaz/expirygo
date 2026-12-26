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
      'SELECT * FROM products ORDER BY expiry_date ASC',
    );
    return rows
        .map((row) => ProductModel.fromRow(Map<String, Object?>.from(row)))
        .toList();
  }

  Future<int> insert(ProductModel product) async {
    final database = await _open();
    return database.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO products '
        '(name, batch, category_id, expiry_date, manufacture_date, quantity, '
        'location, barcode, photo_path, notes, notifications_enabled, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          product.name,
          product.batch,
          product.categoryId,
          product.expiryDate.millisecondsSinceEpoch,
          product.manufactureDate?.millisecondsSinceEpoch,
          product.quantity,
          product.location,
          product.barcode,
          product.photoPath,
          product.notes,
          product.notificationsEnabled ? 1 : 0,
          product.createdAt.millisecondsSinceEpoch,
        ],
      );
      final row = await tx.get('SELECT last_insert_rowid() AS id');
      return (row['id'] as int?) ?? 0;
    });
  }

  Future<void> update(ProductModel product) async {
    final database = await _open();
    final id = product.id;
    if (id == null) return;

    await database.writeTransaction((tx) async {
      await tx.execute(
        'UPDATE products SET name = ?, batch = ?, category_id = ?, '
        'expiry_date = ?, manufacture_date = ?, quantity = ?, location = ?, '
        'barcode = ?, photo_path = ?, notes = ?, notifications_enabled = ? '
        'WHERE id = ?',
        [
          product.name,
          product.batch,
          product.categoryId,
          product.expiryDate.millisecondsSinceEpoch,
          product.manufactureDate?.millisecondsSinceEpoch,
          product.quantity,
          product.location,
          product.barcode,
          product.photoPath,
          product.notes,
          product.notificationsEnabled ? 1 : 0,
          id,
        ],
      );
    });
  }

  Future<void> delete(int id) async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute('DELETE FROM products WHERE id = ?', [id]);
    });
  }
}
