import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/utils/coach_tour.dart';
import 'package:expirygo/core/utils/date_format_controller.dart';
import 'package:expirygo/core/utils/date_formatter.dart';
import 'package:expirygo/core/widgets/coach_content.dart';
import 'package:expirygo/features/categories/domain/entities/category.dart';
import 'package:expirygo/features/categories/presentation/controllers/categories_controller.dart';
import 'package:expirygo/features/categories/presentation/utils/category_localization.dart';
import 'package:expirygo/features/categories/presentation/widgets/category_icon_badge.dart';
import 'package:expirygo/features/expiry/domain/entities/expiry_status.dart';
import 'package:expirygo/features/export/presentation/pages/export_page.dart';
import 'package:expirygo/features/notifications/presentation/controllers/notifications_controller.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';
import 'package:expirygo/features/products/presentation/controllers/products_controller.dart';
import 'package:expirygo/features/products/presentation/pages/product_form_page.dart';
import 'package:expirygo/features/shopping/presentation/controllers/shopping_controller.dart';

enum _ProductSort {
  expirySoonest,
  expiryLatest,
  createdNewest,
  createdOldest,
  category,
}

class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key, this.initialStatus});

  final ExpiryStatus? initialStatus;

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final _exportKey = GlobalKey();
  final _fabKey = GlobalKey();
  final _filterKey = GlobalKey();
  final _firstProductKey = GlobalKey();
  final _productsScrollController = ScrollController();
  final _searchController = TextEditingController();
  String? _selectedCategoryId;
  String _searchQuery = '';
  late ExpiryStatus? _selectedStatus;
  _ProductSort _sort = _ProductSort.expirySoonest;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(productsControllerProvider.notifier).load();
      ref.read(categoriesControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _productsScrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showCoachMarks() async {
    if (_productsScrollController.hasClients) {
      await _productsScrollController.animateTo(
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
      l10n.coachProductsExportTitle,
      l10n.coachProductsExportBody,
    );
    addTarget(
      _fabKey,
      l10n.coachProductsAddTitle,
      l10n.coachProductsAddBody,
      align: ContentAlign.top,
    );
    addTarget(
      _filterKey,
      l10n.coachProductsFilterTitle,
      l10n.coachProductsFilterBody,
    );
    addTarget(
      _firstProductKey,
      l10n.coachProductsCardTitle,
      l10n.coachProductsCardBody,
    );

    showCoachTour(
      context: context,
      targets: targets,
      skipLabel: l10n.onboardingSkip,
    );
  }

  Future<void> _openForm([Product? product]) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ProductFormPage(product: product),
      ),
    );
    if (mounted) await _syncNotifications();
  }

  Future<void> _syncNotifications() async {
    final products = ref.read(productsControllerProvider).products;
    final controller = ref.read(productsControllerProvider.notifier);
    final notificationsController = ref.read(
      notificationsControllerProvider.notifier,
    );
    await notificationsController.syncFromProducts(
      products: products,
      statusFor: controller.statusFor,
    );
    if (!mounted) return;
    await notificationsController.syncOsNotifications(
      products: products,
      statusFor: controller.statusFor,
      warningDaysFor: controller.warningDaysFor,
      secondaryWarningDaysFor: controller.secondaryWarningDaysFor,
      languageCode: Localizations.localeOf(context).languageCode,
      dateFormat: ref.read(dateFormatControllerProvider),
    );
  }

  void _openExport() {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => const ExportPage()));
  }

  Future<void> _confirmDelete(Product product) async {
    final l10n = context.l10n;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteProductTitle),
        content: Text(l10n.deleteProductConfirm(product.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted || product.id == null) return;

    try {
      await ref.read(productsControllerProvider.notifier).delete(product);
      if (mounted) await _syncNotifications();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  String _sortLabel(AppLocalizations l10n, _ProductSort sort) {
    return switch (sort) {
      _ProductSort.expirySoonest => l10n.sortExpirySoonest,
      _ProductSort.expiryLatest => l10n.sortExpiryLatest,
      _ProductSort.createdNewest => l10n.sortCreatedNewest,
      _ProductSort.createdOldest => l10n.sortCreatedOldest,
      _ProductSort.category => l10n.sortCategory,
    };
  }

  Widget _statusChip(String label, ExpiryStatus? status) {
    return ChoiceChip(
      label: Text(label),
      selected: _selectedStatus == status,
      onSelected: (_) => setState(() => _selectedStatus = status),
    );
  }

  Future<void> _restock(Product product) async {
    final amount = await showDialog<int>(
      context: context,
      builder: (_) => _RestockDialog(productName: product.name),
    );
    if (amount == null || amount <= 0 || !mounted) return;
    await ref.read(productsControllerProvider.notifier).restock(product, amount);
    final productId = product.id;
    if (productId != null) {
      await ref
          .read(shoppingControllerProvider.notifier)
          .markCheckedForProduct(productId);
    }
  }

  Future<void> _toggleNotifications(Product product, bool enabled) async {
    await ref
        .read(productsControllerProvider.notifier)
        .toggleNotifications(product, enabled);
    if (mounted) await _syncNotifications();
  }

  List<Product> _filteredProducts(
    List<Product> products,
    Map<String, Category> categoriesById,
    AppLocalizations l10n,
    ExpiryStatus Function(Product product) statusFor,
  ) {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = products
        .where(
          (product) =>
              (_selectedCategoryId == null ||
                  product.categoryId == _selectedCategoryId) &&
              (_selectedStatus == null ||
                  statusFor(product) == _selectedStatus) &&
              (query.isEmpty ||
                  product.name.toLowerCase().contains(query) ||
                  product.batch.toLowerCase().contains(query) ||
                  (product.barcode?.toLowerCase().contains(query) ?? false) ||
                  (product.location?.toLowerCase().contains(query) ?? false)),
        )
        .toList();

    String categoryName(Product product) {
      final category = categoriesById[product.categoryId];
      return category == null ? '' : categoryDisplayName(l10n, category);
    }

    filtered.sort((a, b) {
      switch (_sort) {
        case _ProductSort.expirySoonest:
          return a.expiryDate.compareTo(b.expiryDate);
        case _ProductSort.expiryLatest:
          return b.expiryDate.compareTo(a.expiryDate);
        case _ProductSort.createdNewest:
          return b.createdAt.compareTo(a.createdAt);
        case _ProductSort.createdOldest:
          return a.createdAt.compareTo(b.createdAt);
        case _ProductSort.category:
          final categoryCompare = categoryName(a)
              .toLowerCase()
              .compareTo(categoryName(b).toLowerCase());
          if (categoryCompare != 0) return categoryCompare;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      }
    });

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final productsState = ref.watch(productsControllerProvider);
    final categoriesState = ref.watch(categoriesControllerProvider);
    final dateFormat = ref.watch(dateFormatControllerProvider);
    final controller = ref.read(productsControllerProvider.notifier);
    final categoriesById = {
      for (final category in categoriesState.categories) category.id: category,
    };
    final filteredProducts = _filteredProducts(
      productsState.products,
      categoriesById,
      l10n,
      controller.statusFor,
    );
    final selectedCategoryValid =
        _selectedCategoryId == null ||
        categoriesById.containsKey(_selectedCategoryId);
    final title = switch (widget.initialStatus) {
      ExpiryStatus.expiringSoon => l10n.statExpiring,
      ExpiryStatus.expired => l10n.statExpired,
      _ => l10n.myProducts,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            onPressed: _showCoachMarks,
            tooltip: l10n.coachTooltip,
            icon: const Icon(Icons.help_outline_rounded),
          ),
          IconButton(
            key: _exportKey,
            onPressed: _openExport,
            tooltip: l10n.excelDataTitle,
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: _fabKey,
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: Text(l10n.addProduct),
      ),
      body: Column(
        children: [
          if (productsState.products.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s8,
                AppSpacing.s16,
                0,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: l10n.searchProductsHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          tooltip: l10n.clearSearch,
                          icon: const Icon(Icons.clear_rounded),
                        ),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            Padding(
              key: _filterKey,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s8,
                AppSpacing.s16,
                AppSpacing.s4,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.categoryLabel,
                        border: const OutlineInputBorder(),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s12,
                          vertical: AppSpacing.s10,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String?>(
                          value: selectedCategoryValid
                              ? _selectedCategoryId
                              : null,
                          isDense: true,
                          isExpanded: true,
                          items: [
                            DropdownMenuItem<String?>(
                              value: null,
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.category_rounded,
                                    size: AppSizes.categoryBadgeIcon,
                                  ),
                                  const SizedBox(width: AppSpacing.s8),
                                  Expanded(
                                    child: Text(
                                      l10n.allCategories,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ...categoriesState.categories.map(
                              (category) => DropdownMenuItem<String?>(
                                value: category.id,
                                child: Row(
                                  children: [
                                    CategoryIconBadge(
                                      iconKey: category.iconKey,
                                      colorValue: category.colorValue,
                                      size: AppSizes.categoryBadgeIcon,
                                    ),
                                    const SizedBox(width: AppSpacing.s8),
                                    Expanded(
                                      child: Text(
                                        categoryDisplayName(l10n, category),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _selectedCategoryId = value),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s10),
                  Expanded(
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.sortByLabel,
                        border: const OutlineInputBorder(),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s12,
                          vertical: AppSpacing.s10,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<_ProductSort>(
                          value: _sort,
                          isDense: true,
                          isExpanded: true,
                          itemHeight: AppSizes.sortDropdownItemHeight,
                          items: _ProductSort.values
                              .map(
                                (sort) => DropdownMenuItem<_ProductSort>(
                                  value: sort,
                                  child: Text(
                                    _sortLabel(l10n, sort),
                                    style: theme.textTheme.bodySmall,
                                    maxLines: 2,
                                    softWrap: true,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) setState(() => _sort = value);
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s8,
                AppSpacing.s16,
                0,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _statusChip(l10n.allStatuses, null),
                    const SizedBox(width: AppSpacing.s8),
                    _statusChip(l10n.statusSafe, ExpiryStatus.safe),
                    const SizedBox(width: AppSpacing.s8),
                    _statusChip(
                      l10n.statusExpiringSoon,
                      ExpiryStatus.expiringSoon,
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    _statusChip(l10n.statusExpired, ExpiryStatus.expired),
                  ],
                ),
              ),
            ),
          ],
          Expanded(
            child: Builder(
              builder: (context) {
                if (productsState.isLoading && productsState.products.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (productsState.errorMessage != null &&
                    productsState.products.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: AppSizes.errorIcon,
                            color: colorScheme.error,
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          Text(
                            productsState.errorMessage!,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          FilledButton.icon(
                            onPressed: controller.load,
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text(l10n.tryAgain),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (productsState.products.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: AppSizes.emptyStateIcon,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          Text(
                            l10n.noProductsTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          Text(
                            l10n.noProductsSubtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (filteredProducts.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: AppSizes.emptyStateIcon,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          Text(
                            l10n.noFilteredProductsTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          Text(
                            l10n.noFilteredProductsSubtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.load,
                  child: ListView.separated(
                    controller: _productsScrollController,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s8,
                      AppSpacing.s16,
                      AppSpacing.listBottom,
                    ),
                    itemCount: filteredProducts.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.s10),
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      final category = categoriesById[product.categoryId];
                      final status = controller.statusFor(product);
                      final accentColor = Color(
                        category?.colorValue ?? AppColors.categoryFallbackValue,
                      );
                      final purchaseDate = product.manufactureDate == null
                          ? '-'
                          : DateFormatter.formatDate(
                              product.manufactureDate!,
                              dateFormat,
                            );
                      final quantity = product.quantity?.toString() ?? '-';
                      final expiryText = DateFormatter.formatDate(
                        product.expiryDate,
                        dateFormat,
                      );
                      final now = DateTime.now();
                      final daysLeft = DateTime(
                        product.expiryDate.year,
                        product.expiryDate.month,
                        product.expiryDate.day,
                      ).difference(DateTime(now.year, now.month, now.day)).inDays;
                      final showRemaining = status != ExpiryStatus.safe;
                      final remainingNumber = daysLeft;
                      final remainingUnit = daysLeft == 0
                          ? l10n.dueToday
                          : l10n.remainingDayUnit;
                      final (statusBg, statusFg) = switch (status) {
                        ExpiryStatus.expired => (
                            colorScheme.errorContainer,
                            colorScheme.onErrorContainer,
                          ),
                        ExpiryStatus.expiringSoon => (
                            colorScheme.tertiaryContainer,
                            colorScheme.onTertiaryContainer,
                          ),
                        ExpiryStatus.safe => (
                            colorScheme.secondaryContainer,
                            colorScheme.onSecondaryContainer,
                          ),
                      };
                      final photoPath = product.photoPath;
                      final hasPhoto =
                          photoPath != null && photoPath.trim().isNotEmpty;
                      Widget leadingVisual = CategoryIconBadge(
                        iconKey: category?.iconKey ?? 'other',
                        colorValue:
                            category?.colorValue ??
                            AppColors.categoryFallbackValue,
                        size: AppSizes.categoryStatBadge,
                      );
                      if (hasPhoto) {
                        leadingVisual = Container(
                          width: AppSizes.productPhotoThumbnail,
                          height: AppSizes.productPhotoThumbnail,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Image.file(
                            File(photoPath),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => CategoryIconBadge(
                              iconKey: category?.iconKey ?? 'other',
                              colorValue:
                                  category?.colorValue ??
                                  AppColors.categoryFallbackValue,
                              size: AppSizes.categoryStatBadge,
                            ),
                          ),
                        );
                      }

                      return Card(
                        key: index == 0 ? _firstProductKey : null,
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                        ),
                        child: InkWell(
                          onTap: () => _openForm(product),
                          child: Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                      color: accentColor,
                                      width: AppSizes.productCardAccentWidth,
                                    ),
                                  ),
                                ),
                                padding: const EdgeInsets.fromLTRB(
                                  AppSpacing.s10,
                                  AppSpacing.s10,
                                  AppSpacing.s10,
                                  AppSpacing.s8,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        right:
                                            AppSizes.productCornerWidth +
                                            AppSpacing.s4,
                                        bottom: AppSpacing.s4,
                                      ),
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minHeight: showRemaining
                                              ? AppSizes.productCornerHeight +
                                                  AppSpacing.s16
                                              : 0,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            leadingVisual,
                                            const SizedBox(
                                              width: AppSpacing.s8,
                                            ),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    product.name,
                                                    style: theme
                                                        .textTheme
                                                        .titleMedium
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  if (category != null) ...[
                                                    const SizedBox(
                                                      height: AppSpacing.s2,
                                                    ),
                                                    Text(
                                                      categoryDisplayName(
                                                        l10n,
                                                        category,
                                                      ),
                                                      style: theme
                                                          .textTheme
                                                          .bodySmall
                                                          ?.copyWith(
                                                            color:
                                                                colorScheme
                                                                    .primary,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                    ),
                                                  ],
                                                  if (product
                                                      .batch
                                                      .trim()
                                                      .isNotEmpty) ...[
                                                    const SizedBox(
                                                      height: AppSpacing.s2,
                                                    ),
                                                    Text(
                                                      l10n.batchValue(
                                                        product.batch,
                                                      ),
                                                      style: theme
                                                          .textTheme
                                                          .labelSmall
                                                          ?.copyWith(
                                                            color: colorScheme
                                                                .onSurfaceVariant,
                                                          ),
                                                    ),
                                                  ],
                                                  if (product.location !=
                                                          null &&
                                                      product.location!
                                                          .trim()
                                                          .isNotEmpty) ...[
                                                    const SizedBox(
                                                      height: AppSpacing.s2,
                                                    ),
                                                    Row(
                                                      children: [
                                                        Icon(
                                                          Icons
                                                              .location_on_outlined,
                                                          size: AppSizes
                                                              .iconSmall,
                                                          color: colorScheme
                                                              .onSurfaceVariant,
                                                        ),
                                                        const SizedBox(
                                                          width:
                                                              AppSpacing.s4,
                                                        ),
                                                        Expanded(
                                                          child: Text(
                                                            product.location!
                                                                .trim(),
                                                            style: theme
                                                                .textTheme
                                                                .labelSmall
                                                                ?.copyWith(
                                                                  color:
                                                                      colorScheme
                                                                          .onSurfaceVariant,
                                                                ),
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _ProductInfoTile(
                                            icon:
                                                Icons.factory_outlined,
                                            label: l10n
                                                .manufactureDateDisplayLabel,
                                            value: purchaseDate,
                                          ),
                                        ),
                                        Expanded(
                                          child: _ProductInfoTile(
                                            icon: Icons.numbers_rounded,
                                            label: l10n.quantityDisplayLabel,
                                            value: quantity,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.s4),
                                    Row(
                                      children: [
                                        Icon(
                                          product.notificationsEnabled
                                              ? Icons
                                                  .notifications_active_rounded
                                              : Icons
                                                  .notifications_off_outlined,
                                          size: AppSizes.iconSmall,
                                          color: product.notificationsEnabled
                                              ? colorScheme.primary
                                              : colorScheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: AppSpacing.s2),
                                        SizedBox(
                                          width: AppSizes.notificationSwitchWidth,
                                          height:
                                              AppSizes.notificationSwitchHeight,
                                          child: FittedBox(
                                            fit: BoxFit.contain,
                                            child: Switch(
                                              value:
                                                  product.notificationsEnabled,
                                              onChanged: (value) =>
                                                  _toggleNotifications(
                                                    product,
                                                    value,
                                                  ),
                                              materialTapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                          ),
                                        ),
                                        const Spacer(),
                                        PopupMenuButton<String>(
                                          padding: EdgeInsets.zero,
                                          child: Padding(
                                            padding: const EdgeInsets.all(
                                              AppSpacing.s4,
                                            ),
                                            child: Icon(
                                              Icons.more_vert_rounded,
                                              size: AppSizes.iconSmall,
                                            ),
                                          ),
                                          onSelected: (value) {
                                            if (value == 'use') {
                                              controller.useOne(product);
                                            } else if (value == 'useUp') {
                                              controller.markUsedUp(product);
                                            } else if (value == 'restock') {
                                              _restock(product);
                                            } else if (value == 'edit') {
                                              _openForm(product);
                                            } else if (value == 'delete') {
                                              _confirmDelete(product);
                                            }
                                          },
                                          itemBuilder: (context) {
                                            final items =
                                                <PopupMenuEntry<String>>[];
                                            if (product.quantity != null &&
                                                product.quantity! > 0) {
                                              items.add(
                                                PopupMenuItem(
                                                  value: 'use',
                                                  child: Text(l10n.useOne),
                                                ),
                                              );
                                            }
                                            if (product.quantity == null ||
                                                product.quantity! > 0) {
                                              items.add(
                                                PopupMenuItem(
                                                  value: 'useUp',
                                                  child: Text(l10n.markUsedUp),
                                                ),
                                              );
                                            }
                                            items.addAll([
                                              PopupMenuItem(
                                                value: 'restock',
                                                child: Text(l10n.restock),
                                              ),
                                              const PopupMenuDivider(
                                                height: AppSpacing.s12,
                                              ),
                                              PopupMenuItem(
                                                value: 'edit',
                                                child: Text(l10n.edit),
                                              ),
                                              const PopupMenuDivider(
                                                height: AppSpacing.s8,
                                              ),
                                              PopupMenuItem(
                                                value: 'delete',
                                                child: Text(l10n.delete),
                                              ),
                                            ]);
                                            return items;
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (showRemaining)
                                Positioned(
                                  top: AppSpacing.s8,
                                  right: AppSpacing.s8,
                                  child: _ProductCornerBadge(
                                    number: '$remainingNumber',
                                    label: remainingUnit,
                                    background: statusBg,
                                    foreground: statusFg,
                                  ),
                                ),
                              Positioned(
                                top: showRemaining
                                    ? AppSpacing.s8 +
                                        AppSizes.productCornerHeight +
                                        AppSpacing.s4
                                    : AppSpacing.s8,
                                right: AppSpacing.s12,
                                child: Text(
                                  expiryText,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: showRemaining
                                        ? statusFg
                                        : colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductInfoTile extends StatelessWidget {
  const _ProductInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Tooltip(
      message: label,
      child: Row(
        children: [
          Icon(icon, size: AppSizes.iconSmall, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.s4),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _RestockDialog extends StatefulWidget {
  const _RestockDialog({required this.productName});

  final String productName;

  @override
  State<_RestockDialog> createState() => _RestockDialogState();
}

class _RestockDialogState extends State<_RestockDialog> {
  final _amountController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _error = context.l10n.quantityInvalid);
      return;
    }
    Navigator.of(context).pop(amount);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.restockTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.productName),
          const SizedBox(height: AppSpacing.s12),
          TextField(
            controller: _amountController,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.restockAmountLabel,
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}

class _ProductCornerBadge extends StatelessWidget {
  const _ProductCornerBadge({
    required this.number,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String number;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: AppSizes.productCornerWidth,
      height: AppSizes.productCornerHeight,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s6,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(
          color: foreground.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              number,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w800,
                height: 1.0,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
