import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/features/activity/data/repositories/sqlite_activity_repository.dart';
import 'package:expirygo/features/activity/domain/entities/activity_entry.dart';
import 'package:expirygo/features/export/data/repositories/excel_import_repository_impl.dart';
import 'package:expirygo/features/export/domain/entities/export_result.dart';
import 'package:expirygo/features/export/domain/entities/import_preview.dart';
import 'package:expirygo/features/export/domain/entities/import_result.dart';

class ImportState {
  const ImportState({
    this.isLoading = false,
    this.errorMessage,
    this.importResult,
    this.templateResult,
  });

  final bool isLoading;
  final String? errorMessage;
  final ImportResult? importResult;
  final ExportResult? templateResult;
}

final importControllerProvider = NotifierProvider<ImportController, ImportState>(
  ImportController.new,
);

class ImportController extends Notifier<ImportState> {
  @override
  ImportState build() => const ImportState();

  Future<void> createTemplate() async {
    if (state.isLoading) return;
    state = const ImportState(isLoading: true);
    try {
      final template =
          await ref.read(excelImportRepositoryProvider).createTemplate();
      state = ImportState(templateResult: template);
    } catch (error) {
      state = ImportState(
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<ImportPreview?> previewProducts(List<int> bytes) async {
    if (state.isLoading) return null;
    state = const ImportState(isLoading: true);
    try {
      final preview =
          await ref.read(excelImportRepositoryProvider).previewProducts(
                bytes: bytes,
              );
      state = const ImportState();
      return preview;
    } catch (error) {
      state = ImportState(
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      );
      return null;
    }
  }

  Future<void> importProducts(List<int> bytes) async {
    if (state.isLoading) return;
    state = const ImportState(isLoading: true);
    try {
      final result =
          await ref.read(excelImportRepositoryProvider).importProducts(
                bytes: bytes,
              );
      try {
        await ref.read(activityRepositoryProvider).add(
              ActivityEntry(
                type: ActivityType.imported,
                productName: 'Excel',
                quantityChange: result.imported,
                createdAt: DateTime.now(),
              ),
            );
      } catch (_) {}
      state = ImportState(importResult: result);
    } catch (error) {
      state = ImportState(
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }
}
