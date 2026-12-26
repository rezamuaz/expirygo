import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/features/categories/data/repositories/sqlite_category_repository.dart';
import 'package:expirygo/features/categories/domain/entities/category.dart';

class CategoriesState {
  const CategoriesState({
    this.categories = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<Category> categories;
  final bool isLoading;
  final String? errorMessage;
}

final categoriesControllerProvider =
    NotifierProvider<CategoriesController, CategoriesState>(
  CategoriesController.new,
);

class CategoriesController extends Notifier<CategoriesState> {
  @override
  CategoriesState build() => const CategoriesState();

  Future<void> load() async {
    state = CategoriesState(categories: state.categories, isLoading: true);
    try {
      final categories = await ref.read(categoryRepositoryProvider).getAll();
      state = CategoriesState(categories: categories);
    } catch (error) {
      state = CategoriesState(
        categories: state.categories,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> updateReminderDays(
    String id,
    int reminderDays,
    int? secondaryReminderDays,
  ) async {
    await ref
        .read(categoryRepositoryProvider)
        .updateReminderDays(id, reminderDays, secondaryReminderDays);
    await load();
  }

  Future<void> updateCategory(Category category) async {
    await ref.read(categoryRepositoryProvider).updateCategory(category);
    await load();
  }

  Future<void> deleteCategory(String id, String reassignId) async {
    await ref.read(categoryRepositoryProvider).deleteAndReassign(id, reassignId);
    await load();
  }

  Future<Category> createCategory({
    required String name,
    required String iconKey,
    required int colorValue,
    required int reminderDays,
    int? secondaryReminderDays,
  }) async {
    final category = await ref.read(categoryRepositoryProvider).create(
          name: name,
          iconKey: iconKey,
          colorValue: colorValue,
          reminderDays: reminderDays,
          secondaryReminderDays: secondaryReminderDays,
        );
    await load();
    return category;
  }
}
