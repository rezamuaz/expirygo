import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:expirygo/core/utils/date_formatter.dart';
import 'package:expirygo/features/categories/data/repositories/sqlite_category_repository.dart';
import 'package:expirygo/features/categories/domain/repositories/category_repository.dart';
import 'package:expirygo/features/expiry/domain/entities/expiry_status.dart';
import 'package:expirygo/features/expiry/domain/usecases/calculate_expiry_status.dart';
import 'package:expirygo/features/export/data/export_config.dart';
import 'package:expirygo/features/export/domain/entities/export_result.dart';
import 'package:expirygo/features/export/domain/repositories/excel_export_repository.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';
import 'package:expirygo/features/shopping/domain/entities/shopping_item.dart';

final excelExportRepositoryProvider = Provider<ExcelExportRepository>(
  (ref) => ExcelExportRepositoryImpl(
    ref.watch(calculateExpiryStatusProvider),
    ref.watch(categoryRepositoryProvider),
  ),
);

class ExcelExportRepositoryImpl implements ExcelExportRepository {
  ExcelExportRepositoryImpl(this._calculateExpiryStatus, this._categories);

  final CalculateExpiryStatus _calculateExpiryStatus;
  final CategoryRepository _categories;

  @override
  Future<ExportResult> exportProducts({required List<Product> products}) async {
    final categories = await _categories.getAll();
    final categoryById = {
      for (final category in categories) category.id: category,
    };

    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) {
      excel.rename(defaultSheet, ExportConfig.productsSheetName);
    }
    final productsSheet = excel[ExportConfig.productsSheetName];
    final categoriesSheet = excel[ExportConfig.categoriesSheetName];

    categoriesSheet.appendRow([
      TextCellValue('Category ID'),
      TextCellValue('Category Name'),
      TextCellValue('Icon Key'),
      TextCellValue('Reminder Days'),
      TextCellValue('Color'),
    ]);
    for (final category in categories) {
      categoriesSheet.appendRow([
        TextCellValue(category.id),
        TextCellValue(category.name),
        TextCellValue(category.iconKey),
        IntCellValue(category.reminderDays),
        TextCellValue(_hexColor(category.colorValue)),
      ]);
    }

    productsSheet.appendRow([
      TextCellValue('Name'),
      TextCellValue('Batch'),
      TextCellValue('Category ID'),
      TextCellValue('Category'),
      TextCellValue('Expiry Date'),
      TextCellValue('Manufacture Date'),
      TextCellValue('Status'),
      TextCellValue('Quantity'),
      TextCellValue('Barcode'),
      TextCellValue('Location'),
      TextCellValue('Notes'),
    ]);
    for (var i = 0; i < products.length; i++) {
      final product = products[i];
      final rowNumber = i + 2;
      final category = categoryById[product.categoryId];
      final status = category == null
          ? _calculateExpiryStatus(product.expiryDate)
          : CalculateExpiryStatus(warningDays: category.reminderDays)(
              product.expiryDate,
            );
      final categoryId = product.categoryId ?? '';
      final CellValue categoryLookup = categoryId.isEmpty
          ? TextCellValue('')
          : FormulaCellValue(
              '=IFERROR(VLOOKUP(C$rowNumber,'
              '${ExportConfig.categoriesSheetName}!A:B,2,FALSE),"")',
            );

      productsSheet.appendRow([
        TextCellValue(product.name),
        TextCellValue(product.batch),
        TextCellValue(categoryId),
        categoryLookup,
        TextCellValue(DateFormatter.formatIsoDate(product.expiryDate)),
        TextCellValue(
          product.manufactureDate == null
              ? ''
              : DateFormatter.formatIsoDate(product.manufactureDate!),
        ),
        TextCellValue(_statusLabel(status)),
        product.quantity == null
            ? TextCellValue('')
            : IntCellValue(product.quantity!),
        TextCellValue(product.barcode ?? ''),
        TextCellValue(product.location ?? ''),
        TextCellValue(product.notes ?? ''),
      ]);
    }

    final bytes = excel.save();
    if (bytes == null) {
      throw StateError('Failed to create the Excel file.');
    }

    final docsDirectory = await getApplicationDocumentsDirectory();
    final date = DateFormatter.formatIsoDate(DateTime.now());
    final fileName = 'expirygo_products_$date.xlsx';
    final filePath = p.join(docsDirectory.path, fileName);
    await File(filePath).writeAsBytes(bytes, flush: true);

    return ExportResult(fileName: fileName, filePath: filePath);
  }

  @override
  Future<ExportResult> exportShoppingList({
    required List<ShoppingItem> items,
  }) async {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) {
      excel.rename(defaultSheet, ExportConfig.shoppingSheetName);
    }
    final sheet = excel[ExportConfig.shoppingSheetName];
    sheet.appendRow([
      TextCellValue('Name'),
      TextCellValue('Quantity'),
      TextCellValue('Unit'),
      TextCellValue('Type'),
      TextCellValue('Created At'),
    ]);
    for (final item in items) {
      sheet.appendRow([
        TextCellValue(item.name),
        item.quantity == null
            ? TextCellValue('')
            : IntCellValue(item.quantity!),
        TextCellValue(item.unit ?? ''),
        TextCellValue(item.isRestock ? 'Restock request' : 'Shopping item'),
        TextCellValue(DateFormatter.formatIsoDate(item.createdAt)),
      ]);
    }

    final bytes = excel.save();
    if (bytes == null) {
      throw StateError('Failed to create the Excel file.');
    }

    final docsDirectory = await getApplicationDocumentsDirectory();
    final date = DateFormatter.formatIsoDate(DateTime.now());
    final fileName = 'expirygo_shopping_list_$date.xlsx';
    final filePath = p.join(docsDirectory.path, fileName);
    await File(filePath).writeAsBytes(bytes, flush: true);

    return ExportResult(fileName: fileName, filePath: filePath);
  }

  String _hexColor(int colorValue) {
    final rgb = (colorValue & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return '#${rgb.toUpperCase()}';
  }

  String _statusLabel(ExpiryStatus status) {
    return switch (status) {
      ExpiryStatus.expired => 'Expired',
      ExpiryStatus.expiringSoon => 'Expiring soon',
      ExpiryStatus.safe => 'Safe',
    };
  }
}
