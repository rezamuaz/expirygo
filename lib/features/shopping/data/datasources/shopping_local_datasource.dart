import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqlite_async/sqlite_async.dart';

import 'package:expirygo/core/database/app_database.dart';
import 'package:expirygo/features/shopping/data/models/shopping_item_model.dart';

final shoppingLocalDatasourceProvider = Provider<ShoppingLocalDatasource>(
  (ref) => ShoppingLocalDatasource(ref.watch(appDatabaseProvider)),
);

class ShoppingLocalDatasource {
  ShoppingLocalDatasource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<SqliteDatabase> _open() => _appDatabase.open();

  Future<List<ShoppingItemModel>> getAll() async {
    final database = await _open();
    final rows = await database.getAll(
      'SELECT * FROM shopping_items ORDER BY mark ASC, created_at DESC',
    );
    return rows
        .map(
          (row) => ShoppingItemModel.fromRow(
            Map<String, Object?>.from(row),
          ),
        )
        .toList();
  }

  Future<void> insert(ShoppingItemModel item) async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO shopping_items '
        '(name, quantity, product_id, unit, mark, is_restock, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?)',
        [
          item.name,
          item.quantity,
          item.productId,
          item.unit,
          item.isChecked ? 1 : 0,
          item.isRestock ? 1 : 0,
          item.createdAt.millisecondsSinceEpoch,
        ],
      );
    });
  }

  Future<void> updateChecked(int id, bool isChecked) async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute(
        'UPDATE shopping_items SET mark = ? WHERE id = ?',
        [isChecked ? 1 : 0, id],
      );
    });
  }

  Future<void> markCheckedForProduct(int productId) async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute(
        'UPDATE shopping_items SET mark = 1 WHERE product_id = ?',
        [productId],
      );
    });
  }

  Future<void> delete(int id) async {
    final database = await _open();
    await database.writeTransaction((tx) async {
      await tx.execute('DELETE FROM shopping_items WHERE id = ?', [id]);
    });
  }
}
