import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/utils/date_formatter.dart';
import 'package:expirygo/features/categories/data/repositories/sqlite_category_repository.dart';
import 'package:expirygo/features/categories/domain/constants/default_categories.dart';
import 'package:expirygo/features/categories/domain/entities/category.dart';
import 'package:expirygo/features/categories/domain/repositories/category_repository.dart';
import 'package:expirygo/features/expiry/domain/usecases/parse_spoken_date.dart';
import 'package:expirygo/features/export/data/export_config.dart';
import 'package:expirygo/features/export/domain/entities/export_result.dart';
import 'package:expirygo/features/export/domain/entities/import_preview.dart';
import 'package:expirygo/features/export/domain/entities/import_result.dart';
import 'package:expirygo/features/export/domain/repositories/excel_import_repository.dart';
import 'package:expirygo/features/products/data/repositories/sqlite_product_repository.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';
import 'package:expirygo/features/products/domain/repositories/product_repository.dart';

final excelImportRepositoryProvider = Provider<ExcelImportRepository>(
  (ref) => ExcelImportRepositoryImpl(
    ref.watch(productRepositoryProvider),
    ref.watch(categoryRepositoryProvider),
  ),
);

class ExcelImportRepositoryImpl implements ExcelImportRepository {
  ExcelImportRepositoryImpl(this._products, this._categories);

  final ProductRepository _products;
  final CategoryRepository _categories;

  @override
  Future<ExportResult> createTemplate() async {
    final categories = await _categories.getAll();
    final today = DateTime.now();

    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) {
      excel.rename(defaultSheet, ExportConfig.productsSheetName);
    }
    final sheet = excel[ExportConfig.productsSheetName];

    sheet.appendRow([
      TextCellValue('Name'),
      TextCellValue('Batch'),
      TextCellValue('Category'),
      TextCellValue('Expiry Date'),
      TextCellValue('Manufacture Date'),
      TextCellValue('Quantity'),
      TextCellValue('Barcode'),
      TextCellValue('Location'),
      TextCellValue('Notes'),
    ]);

    final examples = <List<String>>[
      [
        'Susu UHT',
        'A1',
        'Expiry example 7 days',
        '7',
        '6',
        'Fridge',
        '8991234567890',
      ],
      [
        'Roti Tawar',
        'B1',
        'Expiry example 3 days',
        '3',
        '1',
        'Bread box',
        '8991234567891',
      ],
      [
        'Sabun Cuci',
        'C1',
        'Expiry example 60 days',
        '60',
        '2',
        'Laundry shelf',
        '8991234567892',
      ],
      [
        'Vitamin C',
        'D1',
        'Expiry example 30 days',
        '30',
        '1',
        'Medicine box',
        '8991234567893',
      ],
    ];

    for (var i = 0; i < examples.length; i++) {
      final example = examples[i];
      final category = categories.isEmpty
          ? ''
          : categories[i % categories.length].name;
      final expiry = today.add(Duration(days: int.parse(example[3])));
      sheet.appendRow([
        TextCellValue(example[0]),
        TextCellValue(example[1]),
        TextCellValue(category),
        TextCellValue(DateFormatter.formatIsoDate(expiry)),
        TextCellValue(DateFormatter.formatIsoDate(today)),
        IntCellValue(int.parse(example[4])),
        TextCellValue(example[6]),
        TextCellValue(example[5]),
        TextCellValue(example[2]),
      ]);
    }

    final bytes = excel.save();
    if (bytes == null) {
      throw StateError('Failed to create the Excel template.');
    }

    final docsDirectory = await getApplicationDocumentsDirectory();
    final fileName = 'expirygo_import_template.xlsx';
    final filePath = p.join(docsDirectory.path, fileName);
    await File(filePath).writeAsBytes(bytes, flush: true);

    return ExportResult(fileName: fileName, filePath: filePath);
  }

  @override
  Future<ImportPreview> previewProducts({required List<int> bytes}) async {
    final parsed = _parseRows(bytes);
    return ImportPreview(valid: parsed.rows.length, skipped: parsed.skipped);
  }

  @override
  Future<ImportResult> importProducts({required List<int> bytes}) async {
    final parsed = _parseRows(bytes);
    final categories = (await _categories.getAll()).toList();
    var imported = 0;
    var skipped = parsed.skipped;

    for (final row in parsed.rows) {
      final category = await _resolveOrCreateCategory(
        row.categoryIdText,
        row.categoryNameText,
        categories,
      );
      if (category == null) {
        skipped++;
        continue;
      }

      await _products.save(
        Product(
          name: row.name,
          batch: row.batch,
          categoryId: category.id,
          expiryDate: row.expiryDate,
          manufactureDate: row.manufactureDate,
          quantity: row.quantity,
          barcode: row.barcode,
          location: row.location,
          notes: row.notes,
          createdAt: DateTime.now(),
        ),
      );
      imported++;
    }

    return ImportResult(imported: imported, skipped: skipped);
  }

  _ParsedRows _parseRows(List<int> bytes) {
    final excel = Excel.decodeBytes(bytes);
    if (excel.tables.isEmpty) {
      throw StateError('Excel file has no sheets.');
    }

    final sheetName = excel.tables.containsKey(ExportConfig.productsSheetName)
        ? ExportConfig.productsSheetName
        : excel.tables.keys.first;
    final sheet = excel.tables[sheetName]!;

    final rows = sheet.rows;
    if (rows.isEmpty) {
      throw StateError('Products sheet is empty.');
    }

    final headerRow = rows.first;
    final headerMap = <String, int>{};
    for (var c = 0; c < headerRow.length; c++) {
      final name = _normalizeHeader(_cellText(headerRow[c]));
      if (name.isNotEmpty) headerMap[name] = c;
    }

    int? findColumn(List<String> keys) {
      for (final key in keys) {
        final index = headerMap[_normalizeHeader(key)];
        if (index != null) return index;
      }
      return null;
    }

    final nameColumn = findColumn(['Name', 'Product Name']);
    final batchColumn = findColumn(['Batch']);
    final categoryIdColumn = findColumn(['Category ID', 'CategoryId']);
    final categoryColumn = findColumn(['Category', 'Category Name']);
    final expiryColumn = findColumn(['Expiry Date', 'Expire Date']);
    final manufactureColumn = findColumn([
      'Manufacture Date',
      'Manufactured Date',
      'Purchase Date',
      'Purchased Date',
    ]);
    final quantityColumn = findColumn(['Quantity', 'Qty']);
    final barcodeColumn = findColumn(['Barcode', 'Barcode / QR', 'QR Code']);
    final locationColumn = findColumn(['Location', 'Storage Location']);
    final notesColumn = findColumn(['Notes', 'Note']);

    if (nameColumn == null || expiryColumn == null) {
      throw StateError('Template must have Name and Expiry Date columns.');
    }

    final parsedRows = <_ParsedRow>[];
    var skipped = 0;

    for (var r = 1; r < rows.length; r++) {
      final row = rows[r];
      Data? cellAt(int? column) {
        if (column == null || column >= row.length) return null;
        return row[column];
      }

      final name = _cellText(cellAt(nameColumn)).trim();
      final expiryDate = _parseDateCell(cellAt(expiryColumn));
      if (name.isEmpty || expiryDate == null) {
        skipped++;
        continue;
      }

      final categoryIdText = _cellText(cellAt(categoryIdColumn)).trim();
      final categoryNameText = _cellText(cellAt(categoryColumn)).trim();
      if (categoryIdText.isEmpty && categoryNameText.isEmpty) {
        skipped++;
        continue;
      }

      final batch = _cellText(cellAt(batchColumn)).trim();
      final manufactureDate = _parseDateCell(cellAt(manufactureColumn));
      final quantity = _parseIntCell(cellAt(quantityColumn));
      final barcode = _cellText(cellAt(barcodeColumn)).trim();
      final location = _cellText(cellAt(locationColumn)).trim();
      final notes = _cellText(cellAt(notesColumn)).trim();

      parsedRows.add(
        _ParsedRow(
          name: name,
          batch: batch,
          categoryIdText: categoryIdText,
          categoryNameText: categoryNameText,
          expiryDate: expiryDate,
          manufactureDate: manufactureDate,
          quantity: quantity,
          barcode: barcode.isEmpty ? null : barcode,
          location: location.isEmpty ? null : location,
          notes: notes.isEmpty ? null : notes,
        ),
      );
    }

    return _ParsedRows(rows: parsedRows, skipped: skipped);
  }

  Category? _resolveCategory(
    String idText,
    String nameText,
    List<Category> categories,
  ) {
    final idLower = idText.toLowerCase();
    final nameLower = nameText.toLowerCase();

    for (final category in categories) {
      if (idLower.isNotEmpty && category.id.toLowerCase() == idLower) {
        return category;
      }
      if (nameLower.isNotEmpty && category.name.toLowerCase() == nameLower) {
        return category;
      }
    }
    return null;
  }

  Future<Category?> _resolveOrCreateCategory(
    String idText,
    String nameText,
    List<Category> categories,
  ) async {
    final existing = _resolveCategory(idText, nameText, categories);
    if (existing != null) return existing;
    if (idText.isEmpty && nameText.isEmpty) return null;

    final created = await _categories.create(
      name: nameText.isNotEmpty ? nameText : idText,
      iconKey: DefaultCategories.iconKeys.first,
      colorValue: DefaultCategories.colorValues.first,
      reminderDays: AppConstants.expiryWarningDays,
    );
    categories.add(created);
    return created;
  }

  String _normalizeHeader(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  String _cellText(Data? cell) {
    final value = cell?.value;
    if (value == null) return '';
    if (value is TextCellValue) {
      return value.value.toString().trim();
    }
    if (value is DateCellValue) {
      return DateFormatter.formatIsoDate(
        DateTime(value.year, value.month, value.day),
      );
    }
    if (value is DateTimeCellValue) {
      return DateFormatter.formatIsoDate(
        DateTime(value.year, value.month, value.day),
      );
    }
    if (value is FormulaCellValue) return '';
    return value.toString().trim();
  }

  DateTime? _parseDateCell(Data? cell) {
    final value = cell?.value;
    if (value is DateCellValue) {
      return DateTime(value.year, value.month, value.day);
    }
    if (value is DateTimeCellValue) {
      return DateTime(value.year, value.month, value.day);
    }
    if (value is DoubleCellValue &&
        value.value > 20000 &&
        value.value < 80000) {
      final date = DateTime(
        1899,
        12,
        30,
      ).add(Duration(days: value.value.floor()));
      return DateTime(date.year, date.month, date.day);
    }
    final text = _cellText(cell);
    if (text.isEmpty) return null;
    final parsed = const ParseSpokenDate().parse(text);
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  int? _parseIntCell(Data? cell) {
    final value = cell?.value;
    if (value is IntCellValue) return value.value;
    if (value is DoubleCellValue) return value.value.round();
    final text = _cellText(cell);
    if (text.isEmpty) return null;
    return int.tryParse(text);
  }
}

class _ParsedRow {
  const _ParsedRow({
    required this.name,
    required this.batch,
    required this.categoryIdText,
    required this.categoryNameText,
    required this.expiryDate,
    required this.manufactureDate,
    required this.quantity,
    required this.barcode,
    required this.location,
    required this.notes,
  });

  final String name;
  final String batch;
  final String categoryIdText;
  final String categoryNameText;
  final DateTime expiryDate;
  final DateTime? manufactureDate;
  final int? quantity;
  final String? barcode;
  final String? location;
  final String? notes;
}

class _ParsedRows {
  const _ParsedRows({required this.rows, required this.skipped});

  final List<_ParsedRow> rows;
  final int skipped;
}
