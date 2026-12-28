import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/features/export/data/repositories/excel_export_repository_impl.dart';
import 'package:expirygo/features/export/domain/entities/export_result.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';
import 'package:expirygo/features/shopping/domain/entities/shopping_item.dart';

class ExportState {
  const ExportState({this.isLoading = false, this.errorMessage, this.result});

  final bool isLoading;
  final String? errorMessage;
  final ExportResult? result;
}

final exportControllerProvider =
    NotifierProvider<ExportController, ExportState>(ExportController.new);

class ExportController extends Notifier<ExportState> {
  @override
  ExportState build() => const ExportState();

  Future<void> exportProducts({required List<Product> products}) async {
    if (state.isLoading) return;

    state = const ExportState(isLoading: true);

    try {
      final result = await ref
          .read(excelExportRepositoryProvider)
          .exportProducts(products: products);
      state = ExportState(result: result);
    } catch (error) {
      state = ExportState(
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<void> exportShoppingList({required List<ShoppingItem> items}) async {
    if (state.isLoading) return;

    state = const ExportState(isLoading: true);

    try {
      final result = await ref
          .read(excelExportRepositoryProvider)
          .exportShoppingList(items: items);
      state = ExportState(result: result);
    } catch (error) {
      state = ExportState(
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }
}
