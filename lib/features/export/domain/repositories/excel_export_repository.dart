import 'package:expirygo/features/export/domain/entities/export_result.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';

abstract class ExcelExportRepository {
  Future<ExportResult> exportProducts({required List<Product> products});
}
