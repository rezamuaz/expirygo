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
      int productId;
      if (product.productId != null) {
        productId = product.productId!;
        await _datasource.updateMasterProduct(
          id: productId,
          name: model.name,
          categoryId: model.categoryId,
          barcode: model.barcode,
          photoPath: model.photoPath,
        );
      } else {
        final existingId = await _datasource.findMasterProductId(
          name: model.name,
          categoryId: model.categoryId,
          barcode: model.barcode,
        );
        if (existingId != null) {
          productId = existingId;
          await _datasource.updateMasterProduct(
            id: productId,
            name: model.name,
            categoryId: model.categoryId,
            barcode: model.barcode,
            photoPath: model.photoPath,
            preserveExistingNullable: true,
          );
        } else {
          productId = await _datasource.createMasterProduct(
            name: model.name,
            categoryId: model.categoryId,
            barcode: model.barcode,
            photoPath: model.photoPath,
            createdAt: model.createdAt.millisecondsSinceEpoch,
          );
        }
      }

      final batchId = await _datasource.insertBatch(model, productId);
      return Product(
        id: batchId,
        productId: productId,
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

    final productId = product.productId;
    if (productId != null) {
      await _datasource.updateMasterProduct(
        id: productId,
        name: model.name,
        categoryId: model.categoryId,
        barcode: model.barcode,
        photoPath: model.photoPath,
      );
    }
    await _datasource.updateBatch(model);
    return product;
  }

  @override
  Future<void> delete(int id) => _datasource.deleteBatch(id);
}
