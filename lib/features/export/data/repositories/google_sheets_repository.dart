// Disabled for now: Google Sheets export is kept for future re-enabling.
// Active export uses ExcelExportRepositoryImpl (Excel file with Products/Categories tabs).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis/sheets/v4.dart' as sheets;
import 'package:http/http.dart' as http;

import 'package:expirygo/core/services/google_sign_in_service.dart';
import 'package:expirygo/core/utils/date_formatter.dart';
import 'package:expirygo/features/categories/data/repositories/sqlite_category_repository.dart';
import 'package:expirygo/features/categories/domain/repositories/category_repository.dart';
import 'package:expirygo/features/expiry/domain/entities/expiry_status.dart';
import 'package:expirygo/features/expiry/domain/usecases/calculate_expiry_status.dart';
import 'package:expirygo/features/export/data/export_config.dart';
import 'package:expirygo/features/export/domain/entities/export_result.dart';
import 'package:expirygo/features/export/domain/repositories/spreadsheet_repository.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';

final spreadsheetRepositoryProvider = Provider<SpreadsheetRepository>(
  (ref) => GoogleSheetsRepository(
    ref.watch(calculateExpiryStatusProvider),
    ref.watch(categoryRepositoryProvider),
  ),
);

class GoogleSheetsRepository implements SpreadsheetRepository {
  GoogleSheetsRepository(this._calculateExpiryStatus, this._categories);

  final CalculateExpiryStatus _calculateExpiryStatus;
  final CategoryRepository _categories;

  @override
  Future<ExportResult> exportProducts({
    required List<Product> products,
    String? shareEmail,
  }) async {
    final googleSignIn = await GoogleSignInService.instance();
    final authorization = await googleSignIn.authorizationClient.authorizeScopes([
      sheets.SheetsApi.spreadsheetsScope,
      drive.DriveApi.driveScope,
    ]);

    final client = _BearerClient(authorization.accessToken);
    try {
      final sheetsApi = sheets.SheetsApi(client);
      final driveApi = drive.DriveApi(client);

      final created = await sheetsApi.spreadsheets.create(
        sheets.Spreadsheet(
          properties: sheets.SpreadsheetProperties(
            title:
                '${ExportConfig.spreadsheetTitlePrefix} ${DateFormatter.formatDate(DateTime.now())}',
          ),
          sheets: [
            sheets.Sheet(
              properties: sheets.SheetProperties(
                sheetId: 0,
                title: ExportConfig.productsSheetName,
                gridProperties: sheets.GridProperties(frozenRowCount: 1),
              ),
            ),
            sheets.Sheet(
              properties: sheets.SheetProperties(
                sheetId: 1,
                title: ExportConfig.categoriesSheetName,
                gridProperties: sheets.GridProperties(frozenRowCount: 1),
              ),
            ),
          ],
        ),
        $fields: 'spreadsheetId,spreadsheetUrl',
      );

      final spreadsheetId = created.spreadsheetId;
      if (spreadsheetId == null) {
        throw StateError('Google Sheets did not return a spreadsheet id.');
      }

      final categories = await _categories.getAll();
      final categoryById = {
        for (final category in categories) category.id: category,
      };

      final categoryRows = <List<Object?>>[
        [
          'Category ID',
          'Category Name',
          'Icon Key',
          'Reminder Days',
          'Color',
        ],
        ...categories.map(
          (category) => <Object?>[
            category.id,
            category.name,
            category.iconKey,
            category.reminderDays,
            _hexColor(category.colorValue),
          ],
        ),
      ];

      final productRows = <List<Object?>>[
        [
          'Name',
          'Batch',
          'Category ID',
          'Category',
          'Expiry Date',
          'Manufacture Date',
          'Status',
          'Quantity',
          'Barcode',
          'Location',
          'Notes',
        ],
        ...products.asMap().entries.map((entry) {
          final product = entry.value;
          final rowNumber = entry.key + 2;
          final category = categoryById[product.categoryId];
          final status = category == null
              ? _calculateExpiryStatus(product.expiryDate)
              : CalculateExpiryStatus(
                  warningDays: category.reminderDays,
                )(product.expiryDate);
          final categoryId = product.categoryId ?? '';
          final categoryLookup = categoryId.isEmpty
              ? ''
              : '=IFERROR(VLOOKUP(C$rowNumber,'
                  '${ExportConfig.categoriesSheetName}!A:B,2,FALSE),"")';

          return <Object?>[
            product.name,
            product.batch,
            categoryId,
            categoryLookup,
            DateFormatter.formatIsoDate(product.expiryDate),
            product.manufactureDate == null
                ? ''
                : DateFormatter.formatIsoDate(product.manufactureDate!),
            _statusLabel(status),
            product.quantity,
            product.barcode ?? '',
            product.location ?? '',
            product.notes ?? '',
          ];
        }),
      ];

      await sheetsApi.spreadsheets.values.update(
        sheets.ValueRange(values: categoryRows),
        spreadsheetId,
        "'${ExportConfig.categoriesSheetName}'!A1",
        valueInputOption: 'USER_ENTERED',
      );

      await sheetsApi.spreadsheets.values.update(
        sheets.ValueRange(values: productRows),
        spreadsheetId,
        "'${ExportConfig.productsSheetName}'!A1",
        valueInputOption: 'USER_ENTERED',
      );

      final email = shareEmail?.trim();
      if (email != null && email.isNotEmpty) {
        await driveApi.permissions.create(
          drive.Permission(
            type: 'user',
            role: 'writer',
            emailAddress: email,
          ),
          spreadsheetId,
          sendNotificationEmail: true,
        );
      }

      return ExportResult(
        spreadsheetId: spreadsheetId,
        spreadsheetUrl: created.spreadsheetUrl ??
            'https://docs.google.com/spreadsheets/d/$spreadsheetId/edit',
      );
    } finally {
      client.close();
    }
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

class _BearerClient extends http.BaseClient {
  _BearerClient(this._accessToken);

  final String _accessToken;
  final http.Client _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $_accessToken';
    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
    super.close();
  }
}
