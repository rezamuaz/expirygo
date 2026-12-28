import 'package:expirygo/features/export/domain/entities/export_result.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';
import 'package:expirygo/features/shopping/domain/entities/shopping_item.dart';

abstract class ExcelExportRepository {
  Future<ExportResult> exportProducts({required List<Product> products});

  Future<ExportResult> exportShoppingList({required List<ShoppingItem> items});
}
