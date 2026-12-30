import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/widgets/responsive_content.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/services/in_app_review_service.dart';
import 'package:expirygo/core/utils/coach_tour.dart';
import 'package:expirygo/core/widgets/coach_content.dart';
import 'package:expirygo/features/categories/presentation/controllers/categories_controller.dart';
import 'package:expirygo/features/export/domain/entities/export_result.dart';
import 'package:expirygo/features/export/presentation/controllers/export_controller.dart';
import 'package:expirygo/features/export/presentation/controllers/import_controller.dart';
import 'package:expirygo/features/products/presentation/controllers/products_controller.dart';
import 'package:expirygo/features/shopping/presentation/controllers/shopping_controller.dart';

class ExportPage extends ConsumerStatefulWidget {
  const ExportPage({super.key});

  @override
  ConsumerState<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends ConsumerState<ExportPage> {
  final _exportKey = GlobalKey();
  final _importKey = GlobalKey();
  final _templateKey = GlobalKey();
  final _exportScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(shoppingControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _exportScrollController.dispose();
    super.dispose();
  }

  Future<void> _showCoachMarks() async {
    if (_exportScrollController.hasClients) {
      await _exportScrollController.animateTo(
        0,
        duration: AppDurations.selection,
        curve: Curves.easeOutCubic,
      );
    }
    if (!mounted) return;

    final l10n = context.l10n;
    final targets = <TargetFocus>[];

    void addTarget(
      GlobalKey key,
      String title,
      String body, {
      ContentAlign align = ContentAlign.bottom,
    }) {
      if (key.currentContext == null) return;
      targets.add(
        TargetFocus(
          keyTarget: key,
          shape: ShapeLightFocus.RRect,
          radius: AppRadii.md,
          paddingFocus: AppSpacing.s8,
          contents: [
            TargetContent(
              align: align,
              padding: const EdgeInsets.only(top: AppSpacing.s12),
              child: CoachContent(title: title, body: body),
            ),
          ],
        ),
      );
    }

    addTarget(
      _exportKey,
      l10n.coachExcelExportTitle,
      l10n.coachExcelExportBody,
    );
    addTarget(
      _templateKey,
      l10n.coachExcelTemplateTitle,
      l10n.coachExcelTemplateBody,
      align: ContentAlign.top,
    );
    addTarget(
      _importKey,
      l10n.coachExcelImportTitle,
      l10n.coachExcelImportBody,
      align: ContentAlign.top,
    );

    showCoachTour(
      context: context,
      targets: targets,
      skipLabel: l10n.onboardingSkip,
    );
  }

  Future<void> _export() async {
    final products = ref.read(productsControllerProvider).products;
    await ref
        .read(exportControllerProvider.notifier)
        .exportProducts(products: products);
    if (!mounted) return;

    final result = ref.read(exportControllerProvider).result;
    if (result?.filePath != null) {
      await _shareResult(result!);
    }
    await requestInAppReview(ref);
  }

  Future<void> _exportShoppingList() async {
    final items = ref
        .read(shoppingControllerProvider)
        .items
        .where((item) => !item.isChecked)
        .toList();
    await ref
        .read(exportControllerProvider.notifier)
        .exportShoppingList(items: items);
    if (!mounted) return;

    final result = ref.read(exportControllerProvider).result;
    if (result?.filePath != null) {
      await _shareResult(result!);
    }
    await requestInAppReview(ref);
  }

  Future<void> _createTemplate() async {
    await ref.read(importControllerProvider.notifier).createTemplate();
    if (!mounted) return;

    final result = ref.read(importControllerProvider).templateResult;
    if (result?.filePath != null) {
      await _shareResult(result!);
    }
  }

  Future<void> _importFromExcel() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    final preview = await ref
        .read(importControllerProvider.notifier)
        .previewProducts(bytes);
    if (preview == null || !mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.importPreviewTitle),
        content: Text(
          context.l10n.importPreviewMessage(preview.valid, preview.skipped),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.importConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref.read(importControllerProvider.notifier).importProducts(bytes);
    if (!mounted) return;

    final state = ref.read(importControllerProvider);
    final result = state.importResult;
    if (result != null) {
      await ref.read(productsControllerProvider.notifier).load();
      await ref.read(categoriesControllerProvider.notifier).load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.importResultMessage(result.imported, result.skipped),
          ),
        ),
      );
      await requestInAppReview(ref);
    }
  }

  Future<void> _shareResult(ExportResult result) async {
    final filePath = result.filePath;
    if (filePath == null) return;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath)],
        subject: result.fileName,
        text: result.fileName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final products = ref.watch(productsControllerProvider).products;
    final uncheckedShoppingItems = ref
        .watch(shoppingControllerProvider)
        .items
        .where((item) => !item.isChecked)
        .toList();
    final exportState = ref.watch(exportControllerProvider);
    final importState = ref.watch(importControllerProvider);
    final result = exportState.result;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.excelDataTitle),
        actions: [
          IconButton(
            onPressed: _showCoachMarks,
            tooltip: l10n.coachTooltip,
            icon: const Icon(Icons.help_outline_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: AppSizes.tabletFormWidth,
          child: SingleChildScrollView(
            controller: _exportScrollController,
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.file_download_outlined,
                  size: AppSizes.headerIcon,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.s12),
                Text(
                  l10n.exportExcelHeadline,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.excelExportCountMessage(products.length),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.excelShareHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s24),
                FilledButton.icon(
                  key: _exportKey,
                  onPressed: products.isEmpty || exportState.isLoading
                      ? null
                      : _export,
                  icon: exportState.isLoading
                      ? const SizedBox(
                          width: AppSizes.spinnerSmall,
                          height: AppSizes.spinnerSmall,
                          child: CircularProgressIndicator(
                            strokeWidth: AppSizes.spinnerStroke,
                          ),
                        )
                      : const Icon(Icons.table_chart_outlined),
                  label: Text(
                    exportState.isLoading
                        ? l10n.exporting
                        : l10n.exportExcelTitle,
                  ),
                ),
                if (products.isEmpty) ...[
                  const SizedBox(height: AppSpacing.s16),
                  Text(
                    l10n.exportNoProducts,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: AppSpacing.s24),
                Text(
                  l10n.exportShoppingExcelHeadline,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.excelShoppingExportCountMessage(
                    uncheckedShoppingItems.length,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s24),
                FilledButton.icon(
                  onPressed:
                      uncheckedShoppingItems.isEmpty || exportState.isLoading
                      ? null
                      : _exportShoppingList,
                  icon: exportState.isLoading
                      ? const SizedBox(
                          width: AppSizes.spinnerSmall,
                          height: AppSizes.spinnerSmall,
                          child: CircularProgressIndicator(
                            strokeWidth: AppSizes.spinnerStroke,
                          ),
                        )
                      : const Icon(Icons.shopping_cart_checkout_rounded),
                  label: Text(l10n.exportShoppingExcelTitle),
                ),
                if (uncheckedShoppingItems.isEmpty) ...[
                  const SizedBox(height: AppSpacing.s16),
                  Text(
                    l10n.exportNoShoppingItems,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                if (exportState.errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.s16),
                  Text(
                    exportState.errorMessage!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                if (result != null) ...[
                  const SizedBox(height: AppSpacing.s24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: AppSpacing.s8),
                              Text(
                                l10n.excelFileReady,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          SelectableText(result.fileName ?? ''),
                          if (result.filePath != null) ...[
                            const SizedBox(height: AppSpacing.s4),
                            Text(
                              result.filePath!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.s12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => _shareResult(result),
                              icon: const Icon(Icons.share_rounded),
                              label: Text(l10n.shareFile),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s24),
                const Divider(),
                const SizedBox(height: AppSpacing.s24),
                Icon(
                  Icons.upload_file_outlined,
                  size: AppSizes.headerIcon,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.s12),
                Text(
                  l10n.importExcelTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.importExcelHint,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s20),
                FilledButton.icon(
                  key: _importKey,
                  onPressed: importState.isLoading ? null : _importFromExcel,
                  icon: importState.isLoading
                      ? const SizedBox(
                          width: AppSizes.spinnerSmall,
                          height: AppSizes.spinnerSmall,
                          child: CircularProgressIndicator(
                            strokeWidth: AppSizes.spinnerStroke,
                          ),
                        )
                      : const Icon(Icons.upload_file_rounded),
                  label: Text(l10n.importExcelButton),
                ),
                const SizedBox(height: AppSpacing.s12),
                OutlinedButton.icon(
                  key: _templateKey,
                  onPressed: importState.isLoading ? null : _createTemplate,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, AppSizes.buttonHeight),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                  ),
                  icon: const Icon(Icons.download_rounded),
                  label: Text(l10n.downloadTemplateButton),
                ),
                if (importState.errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.s16),
                  Text(
                    importState.errorMessage!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                if (importState.importResult != null) ...[
                  const SizedBox(height: AppSpacing.s16),
                  Text(
                    l10n.importResultMessage(
                      importState.importResult!.imported,
                      importState.importResult!.skipped,
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
