import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/services/product_photo_service.dart';
import 'package:expirygo/features/activity/data/repositories/sqlite_activity_repository.dart';
import 'package:expirygo/features/activity/domain/entities/activity_entry.dart';
import 'package:expirygo/features/categories/presentation/controllers/categories_controller.dart';
import 'package:expirygo/features/expiry/domain/entities/expiry_status.dart';
import 'package:expirygo/features/expiry/domain/usecases/calculate_expiry_status.dart';
import 'package:expirygo/features/products/data/repositories/sqlite_product_repository.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';

class ProductsState {
  const ProductsState({
    this.products = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<Product> products;
  final bool isLoading;
  final String? errorMessage;
}

final productsControllerProvider =
    NotifierProvider<ProductsController, ProductsState>(
  ProductsController.new,
);

class ProductsController extends Notifier<ProductsState> {
  @override
  ProductsState build() => const ProductsState();

  int warningDaysFor(Product product) {
    final categories = ref.read(categoriesControllerProvider).categories;
    for (final category in categories) {
      if (category.id == product.categoryId) {
        return category.reminderDays;
      }
    }
    return AppConstants.expiryWarningDays;
  }

  int? secondaryWarningDaysFor(Product product) {
    final categories = ref.read(categoriesControllerProvider).categories;
    for (final category in categories) {
      if (category.id == product.categoryId) {
        return category.secondaryReminderDays;
      }
    }
    return null;
  }

  ExpiryStatus statusFor(Product product) {
    return CalculateExpiryStatus(warningDays: warningDaysFor(product))(
      product.expiryDate,
    );
  }

  Future<void> load() async {
    state = ProductsState(products: state.products, isLoading: true);

    try {
      final products = await ref.read(productRepositoryProvider).getAll();
      state = ProductsState(products: products);
    } catch (error) {
      state = ProductsState(
        products: state.products,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> save(Product product) async {
    final isNew = product.id == null;
    await ref.read(productRepositoryProvider).save(product);
    await _record(
      isNew ? ActivityType.added : ActivityType.updated,
      product.name,
      isNew ? (product.quantity ?? 0) : 0,
    );
    await load();
  }

  Future<void> delete(Product product) async {
    final id = product.id;
    if (id == null) return;
    final hasOtherBatch = product.productId != null &&
        state.products.any(
          (item) =>
              item.id != product.id &&
              item.productId == product.productId,
        );
    await ref.read(productRepositoryProvider).delete(id);
    if (!hasOtherBatch) {
      await ref.read(productPhotoServiceProvider).deletePhoto(product.photoPath);
    }
    await _record(
      ActivityType.deleted,
      product.name,
      -(product.quantity ?? 0),
    );
    await load();
  }

  Future<void> useOne(Product product) async {
    final quantity = product.quantity;
    if (quantity == null || quantity <= 0) return;
    await ref
        .read(productRepositoryProvider)
        .save(_copyWithQuantity(product, quantity - 1));
    await _record(ActivityType.used, product.name, -1);
    await load();
  }

  Future<void> markUsedUp(Product product) async {
    final current = product.quantity ?? 0;
    await ref
        .read(productRepositoryProvider)
        .save(_copyWithQuantity(product, 0));
    await _record(ActivityType.used, product.name, -current);
    await load();
  }

  Future<void> restock(Product product, int amount) async {
    final current = product.quantity ?? 0;
    await ref
        .read(productRepositoryProvider)
        .save(_copyWithQuantity(product, current + amount));
    await _record(ActivityType.restocked, product.name, amount);
    await load();
  }

  Future<void> toggleNotifications(Product product, bool enabled) async {
    if (product.id == null) return;
    await ref
        .read(productRepositoryProvider)
        .save(_copyWithNotifications(product, enabled));
    await load();
  }

  Future<void> _record(
    ActivityType type,
    String productName,
    int quantityChange,
  ) async {
    try {
      await ref.read(activityRepositoryProvider).add(
            ActivityEntry(
              type: type,
              productName: productName,
              quantityChange: quantityChange,
              createdAt: DateTime.now(),
            ),
          );
    } catch (_) {}
  }

  Product _copyWithQuantity(Product product, int? quantity) {
    return Product(
      id: product.id,
      productId: product.productId,
      name: product.name,
      batch: product.batch,
      categoryId: product.categoryId,
      expiryDate: product.expiryDate,
      manufactureDate: product.manufactureDate,
      quantity: quantity,
      location: product.location,
      barcode: product.barcode,
      photoPath: product.photoPath,
      notes: product.notes,
      notificationsEnabled: product.notificationsEnabled,
      createdAt: product.createdAt,
    );
  }

  Product _copyWithNotifications(Product product, bool enabled) {
    return Product(
      id: product.id,
      productId: product.productId,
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
      notificationsEnabled: enabled,
      createdAt: product.createdAt,
    );
  }
}
