import 'package:expirygo/features/shopping/domain/entities/shopping_item.dart';

abstract class ShoppingRepository {
  Future<List<ShoppingItem>> getAll();
  Future<void> add(ShoppingItem item);
  Future<void> toggle(int id, bool isChecked);
  Future<void> markCheckedForProduct(int productId);
  Future<void> delete(int id);
}
