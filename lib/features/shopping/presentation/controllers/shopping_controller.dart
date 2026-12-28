import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/features/products/domain/entities/product.dart';
import 'package:expirygo/features/shopping/data/repositories/sqlite_shopping_repository.dart';
import 'package:expirygo/features/shopping/domain/entities/shopping_item.dart';

class ShoppingState {
  const ShoppingState({
    this.items = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<ShoppingItem> items;
  final bool isLoading;
  final String? errorMessage;
}

final shoppingControllerProvider =
    NotifierProvider<ShoppingController, ShoppingState>(
  ShoppingController.new,
);

class ShoppingController extends Notifier<ShoppingState> {
  @override
  ShoppingState build() => const ShoppingState();

  Future<void> load() async {
    state = ShoppingState(items: state.items, isLoading: true);
    try {
      final items = await ref.read(shoppingRepositoryProvider).getAll();
      state = ShoppingState(items: items);
    } catch (error) {
      state = ShoppingState(
        items: state.items,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> addItem(
    String name, {
    int? quantity,
    String? unit,
  }) async {
    await ref.read(shoppingRepositoryProvider).add(
          ShoppingItem(
            name: name,
            quantity: quantity,
            unit: unit,
            isChecked: false,
            createdAt: DateTime.now(),
          ),
        );
    await load();
  }

  Future<void> toggle(int id, bool isChecked) async {
    await ref.read(shoppingRepositoryProvider).toggle(id, isChecked);
    await load();
  }

  Future<void> delete(int id) async {
    await ref.read(shoppingRepositoryProvider).delete(id);
    await load();
  }

  Future<int> addOutOfStockProducts(List<Product> products) async {
    final existingNames = state.items
        .map((item) => item.name.trim().toLowerCase())
        .toSet();
    final existingProductIds = state.items
        .map((item) => item.productId)
        .whereType<int>()
        .toSet();
    var added = 0;
    for (final product in products) {
      if (product.quantity == null || product.quantity! > 0) continue;
      final productId = product.id;
      final key = product.name.trim().toLowerCase();
      if (key.isEmpty) continue;
      if (productId != null && existingProductIds.contains(productId)) continue;
      if (existingNames.contains(key)) continue;
      await ref.read(shoppingRepositoryProvider).add(
            ShoppingItem(
              name: product.name,
              quantity: 1,
              productId: productId,
              isChecked: false,
              createdAt: DateTime.now(),
            ),
          );
      existingNames.add(key);
      if (productId != null) existingProductIds.add(productId);
      added++;
    }
    await load();
    return added;
  }

  Future<void> addRestockRequest(Product product, int amount) async {
    await ref.read(shoppingRepositoryProvider).add(
          ShoppingItem(
            name: product.name,
            quantity: amount,
            productId: product.id,
            isRestock: true,
            isChecked: false,
            createdAt: DateTime.now(),
          ),
        );
    await load();
  }

  Future<void> markCheckedForProduct(int productId) async {
    try {
      await ref
          .read(shoppingRepositoryProvider)
          .markCheckedForProduct(productId);
      await load();
    } catch (_) {}
  }
}
