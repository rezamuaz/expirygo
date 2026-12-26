import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expirygo/features/categories/domain/entities/category.dart';
import 'package:expirygo/features/categories/domain/repositories/category_repository.dart';
import 'package:expirygo/features/export/data/export_config.dart';
import 'package:expirygo/features/export/data/repositories/excel_import_repository_impl.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';
import 'package:expirygo/features/products/domain/repositories/product_repository.dart';

class _FakeProductRepository implements ProductRepository {
  final List<Product> saved = [];

  @override
  Future<List<Product>> getAll() async => saved;

  @override
  Future<Product> save(Product product) async {
    saved.add(product);
    return product;
  }

  @override
  Future<void> delete(int id) async {}
}

class _FakeCategoryRepository implements CategoryRepository {
  final List<Category> categories = [];
  int createCount = 0;

  @override
  Future<List<Category>> getAll() async => List.of(categories);

  @override
  Future<Category> create({
    required String name,
    required String iconKey,
    required int colorValue,
    required int reminderDays,
    int? secondaryReminderDays,
  }) async {
    createCount++;
    final category = Category(
      id: 'custom_$createCount',
      name: name,
      iconKey: iconKey,
      colorValue: colorValue,
      reminderDays: reminderDays,
    );
    categories.add(category);
    return category;
  }

  @override
  Future<void> updateReminderDays(
    String id,
    int reminderDays,
    int? secondaryReminderDays,
  ) async {}

  @override
  Future<void> updateCategory(Category category) async {}

  @override
  Future<void> deleteAndReassign(String id, String reassignId) async {}
}

List<int> _sampleExcel() {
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
    TextCellValue('Quantity'),
    TextCellValue('Barcode'),
    TextCellValue('Location'),
  ]);
  sheet.appendRow([
    TextCellValue('Susu UHT'),
    TextCellValue('A1'),
    TextCellValue('Kategori Baru'),
    TextCellValue('2026-12-31'),
    IntCellValue(3),
    TextCellValue('8991234567890'),
    TextCellValue('Fridge'),
  ]);
  sheet.appendRow([
    TextCellValue('Rusak'),
    TextCellValue('B1'),
    TextCellValue('Kategori Baru'),
    TextCellValue('bukan tanggal'),
  ]);
  return excel.save()!;
}

void main() {
  test('previews valid and skipped rows without saving', () async {
    final products = _FakeProductRepository();
    final categories = _FakeCategoryRepository();
    final repository = ExcelImportRepositoryImpl(products, categories);

    final preview = await repository.previewProducts(bytes: _sampleExcel());

    expect(preview.valid, 1);
    expect(preview.skipped, 1);
    expect(products.saved, isEmpty);
    expect(categories.createCount, 0);
  });

  test('imports rows and creates unknown category automatically', () async {
    final products = _FakeProductRepository();
    final categories = _FakeCategoryRepository();
    final repository = ExcelImportRepositoryImpl(products, categories);

    final result = await repository.importProducts(bytes: _sampleExcel());

    expect(result.imported, 1);
    expect(result.skipped, 1);
    expect(products.saved, hasLength(1));
    expect(products.saved.first.name, 'Susu UHT');
    expect(products.saved.first.categoryId, 'custom_1');
    expect(products.saved.first.quantity, 3);
    expect(products.saved.first.barcode, '8991234567890');
    expect(products.saved.first.location, 'Fridge');
    expect(categories.createCount, 1);
    expect(categories.categories.first.name, 'Kategori Baru');
  });
}
