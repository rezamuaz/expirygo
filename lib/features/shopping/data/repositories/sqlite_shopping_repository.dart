import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/features/shopping/data/datasources/shopping_local_datasource.dart';
import 'package:expirygo/features/shopping/data/models/shopping_item_model.dart';
import 'package:expirygo/features/shopping/domain/entities/shopping_item.dart';
import 'package:expirygo/features/shopping/domain/repositories/shopping_repository.dart';

final shoppingRepositoryProvider = Provider<ShoppingRepository>(
  (ref) => SqliteShoppingRepository(
    ref.watch(shoppingLocalDatasourceProvider),
  ),
);

class SqliteShoppingRepository implements ShoppingRepository {
  const SqliteShoppingRepository(this._datasource);

  final ShoppingLocalDatasource _datasource;

  @override
  Future<List<ShoppingItem>> getAll() async {
    final models = await _datasource.getAll();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> add(ShoppingItem item) {
    return _datasource.insert(
      ShoppingItemModel(
        name: item.name,
        quantity: item.quantity,
        unit: item.unit,
        productId: item.productId,
        isRestock: item.isRestock,
        isChecked: item.isChecked,
        createdAt: item.createdAt,
      ),
    );
  }

  @override
  Future<void> toggle(int id, bool isChecked) {
    return _datasource.updateChecked(id, isChecked);
  }

  @override
  Future<void> markCheckedForProduct(int productId) {
    return _datasource.markCheckedForProduct(productId);
  }

  @override
  Future<void> delete(int id) => _datasource.delete(id);
}
