import 'package:expirygo/features/products/domain/entities/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getAll();
  Future<Product> save(Product product);
  Future<void> delete(int id);
}
