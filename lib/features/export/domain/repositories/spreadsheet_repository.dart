import 'package:expirygo/features/export/domain/entities/export_result.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';

abstract class SpreadsheetRepository {
  Future<ExportResult> exportProducts({
    required List<Product> products,
    String? shareEmail,
  });
}
