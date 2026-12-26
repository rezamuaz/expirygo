import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/features/products/data/datasources/product_local_datasource.dart';
import 'package:expirygo/features/products/data/models/product_model.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';
import 'package:expirygo/features/products/domain/repositories/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => SqliteProductRepository(ref.watch(productLocalDatasourceProvider)),
);

class SqliteProductRepository implements ProductRepository {
  const SqliteProductRepository(this._datasource);

  final ProductLocalDatasource _datasource;

  @override
  Future<List<Product>> getAll() async {
    final models = await _datasource.getAll();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<Product> save(Product product) async {
    final model = ProductModel.fromEntity(product);
    if (product.id == null) {
      final id = await _datasource.insert(model);
      return Product(
        id: id,
        name: product.name,
        batch: product.batch,
        categoryId: product.categoryId,
        expiryDate: product.expiryDate,
        manufactureDate: product.manufactureDate,
        quantity: product.quantity,
        location: product.location,
        barcode: product.barcode,
        photoPath: product.photoPath,
        notes: product.notes,
        notificationsEnabled: product.notificationsEnabled,
        createdAt: product.createdAt,
      );
    }

    await _datasource.update(model);
    return product;
  }

  @override
  Future<void> delete(int id) async {
    await _datasource.delete(id);
  }
}
