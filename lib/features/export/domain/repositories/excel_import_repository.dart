import 'package:expirygo/features/export/domain/entities/export_result.dart';
import 'package:expirygo/features/export/domain/entities/import_preview.dart';
import 'package:expirygo/features/export/domain/entities/import_result.dart';

abstract class ExcelImportRepository {
  Future<ExportResult> createTemplate();
  Future<ImportPreview> previewProducts({required List<int> bytes});
  Future<ImportResult> importProducts({required List<int> bytes});
}
