import 'dart:io';

import 'package:ai_barcode_scanner/ai_barcode_scanner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/widgets/responsive_content.dart';
import 'package:expirygo/core/theme/app_theme.dart';
import 'package:expirygo/core/theme/theme_style.dart';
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
  final _firstProductBellKey = GlobalKey();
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
    addTarget(
      _firstProductBellKey,
      l10n.coachProductNotificationTitle,
      l10n.coachProductNotificationBody,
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
    await ref
        .read(shoppingControllerProvider.notifier)
        .addRestockRequest(product, amount);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.restockRequestAdded(product.name))),
    );
  }

  Future<void> _toggleNotifications(Product product, bool enabled) async {
    await ref
        .read(productsControllerProvider.notifier)
        .toggleNotifications(product, enabled);
    if (mounted) await _syncNotifications();
  }

  Widget _buildBellIcon({
    required bool active,
    required AppThemeTokens tokens,
    required ColorScheme colorScheme,
  }) {
    const icon = Icons.notifications_rounded;
    if (!active) {
      return Icon(
        icon,
        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
      );
    }
    if (tokens.style == AppThemeStyle.modern) {
      final accent = tokens.palette.primary;
      return ShaderMask(
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(accent, colorScheme.surface, 0.30)!,
            Color.lerp(accent, colorScheme.surface, 0.12)!,
          ],
        ).createShader(bounds),
        blendMode: BlendMode.srcIn,
        child: const Icon(icon, color: AppColors.white),
      );
    }
    final accent = tokens.palette.accent;
    return Icon(
      icon,
      color: accent,
      shadows: const [
        Shadow(
          color: AppColors.blackShadow,
          blurRadius: AppSpacing.s2,
          offset: Offset(0, AppSpacing.s2),
        ),
      ],
    );
  }

  Widget _buildProductActionMenu(Product product) {
    final l10n = context.l10n;
    final controller = ref.read(productsControllerProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      tooltip: l10n.moreOptions,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s2),
        child: Icon(
          Icons.more_vert_rounded,
          size: AppSizes.iconSmall,
          color: colorScheme.onSurfaceVariant,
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
        final items = <PopupMenuEntry<String>>[];
        if (product.quantity != null && product.quantity! > 0) {
          items.add(PopupMenuItem(value: 'use', child: Text(l10n.useOne)));
        }
        if (product.quantity == null || product.quantity! > 0) {
          items.add(
            PopupMenuItem(value: 'useUp', child: Text(l10n.markUsedUp)),
          );
        }
        items.addAll([
          PopupMenuItem(value: 'restock', child: Text(l10n.restock)),
          const PopupMenuDivider(height: AppSpacing.s12),
          PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
          const PopupMenuDivider(height: AppSpacing.s8),
          PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
        ]);
        return items;
      },
    );
  }

  Future<void> _scanSearchBarcode() async {
    final capture = await showAiBarcodeScanner(context);
    if (capture == null || !mounted) return;
    final code = (capture.firstRawValue ?? '').trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.barcodeScanFailed)));
      return;
    }
    _searchController.text = code;
    _searchController.selection = TextSelection.collapsed(offset: code.length);
    setState(() {
      _searchQuery = code;
      _selectedCategoryId = null;
      _selectedStatus = null;
    });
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
      body: ResponsiveContent(
        child: Column(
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
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: _scanSearchBarcode,
                          tooltip: l10n.scanBarcode,
                          icon: const Icon(Icons.qr_code_scanner_rounded),
                        ),
                        if (_searchQuery.isNotEmpty)
                          IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            tooltip: l10n.clearSearch,
                            icon: const Icon(Icons.clear_rounded),
                          ),
                      ],
                    ),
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
                  if (productsState.isLoading &&
                      productsState.products.isEmpty) {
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
                        final tokens = AppTheme.tokensOf(context);
                        final status = controller.statusFor(product);
                        final categoryIconKey = category?.iconKey ?? 'other';
                        final categoryColor = Color(
                          category?.colorValue ??
                              tokens.palette.categoryFallbackValue,
                        );
                        final localeCode = Localizations.localeOf(context)
                            .languageCode;
                        final manufactureDate = product.manufactureDate == null
                            ? ''
                            : DateFormatter.formatDate(
                                product.manufactureDate!,
                                dateFormat,
                                localeCode,
                              );
                        final quantity = product.quantity?.toString() ?? '-';
                        final expiryText = DateFormatter.formatDate(
                          product.expiryDate,
                          dateFormat,
                          localeCode,
                        );
                        final now = DateTime.now();
                        final daysLeft =
                            DateTime(
                                  product.expiryDate.year,
                                  product.expiryDate.month,
                                  product.expiryDate.day,
                                )
                                .difference(
                                  DateTime(now.year, now.month, now.day),
                                )
                                .inDays;
                        final showRemaining = status != ExpiryStatus.safe;
                        final statusPillText = status == ExpiryStatus.expired
                            ? '$daysLeft ${l10n.remainingDayUnit}'
                            : daysLeft == 0
                            ? l10n.dueToday
                            : l10n.daysLeftPill(daysLeft);
                        final isCozy = tokens.style == AppThemeStyle.cozy;
                        final badgeAccent = isCozy
                            ? tokens.palette.accent
                            : tokens.palette.primary;
                        final remainingStart = Color.lerp(
                          badgeAccent,
                          colorScheme.surface,
                          isCozy ? 0.0 : 0.26,
                        )!.withValues(alpha: isCozy ? 0.90 : 0.78);
                        final remainingEnd = Color.lerp(
                          badgeAccent,
                          colorScheme.surface,
                          isCozy ? 0.28 : 0.58,
                        )!.withValues(alpha: isCozy ? 0.64 : 0.38);
                        final (
                          statusBg,
                          statusBgEnd,
                          statusFg,
                        ) = switch (status) {
                          ExpiryStatus.expired => (
                            colorScheme.errorContainer.withValues(alpha: 0.88),
                            colorScheme.errorContainer.withValues(alpha: 0.56),
                            colorScheme.onErrorContainer,
                          ),
                          ExpiryStatus.expiringSoon => (
                            remainingStart,
                            remainingEnd,
                            isCozy
                                ? AppColors.cozyCocoa
                                : colorScheme.onSurface,
                          ),
                          ExpiryStatus.safe => (
                            colorScheme.secondaryContainer,
                            colorScheme.secondaryContainer,
                            colorScheme.onSecondaryContainer,
                          ),
                        };
                        final photoPath = product.photoPath;
                        final hasPhoto =
                            photoPath != null && photoPath.trim().isNotEmpty;
                        final batchText = l10n.batchValue(product.batch);
                        final locationText = product.location?.trim() ?? '';
                        final hasLocation = locationText.isNotEmpty;
                        final notesText = product.notes?.trim() ?? '';

                        final expiryDay = DateTime(
                          product.expiryDate.year,
                          product.expiryDate.month,
                          product.expiryDate.day,
                        );
                        final today = DateTime(now.year, now.month, now.day);
                        final mfgDay = product.manufactureDate == null
                            ? null
                            : DateTime(
                                product.manufactureDate!.year,
                                product.manufactureDate!.month,
                                product.manufactureDate!.day,
                              );
                        double progress = 0;
                        if (mfgDay != null) {
                          final totalDays = expiryDay.difference(mfgDay).inDays;
                          if (totalDays > 0) {
                            progress =
                                (today.difference(mfgDay).inDays / totalDays)
                                    .clamp(0.0, 1.0)
                                    .toDouble();
                          } else {
                            progress = today.isAfter(expiryDay) ? 1.0 : 0.0;
                          }
                        }
                        final mfgDisplay = manufactureDate.isEmpty
                            ? '-'
                            : manufactureDate;

                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Card(
                              key: index == 0 ? _firstProductKey : null,
                              margin: EdgeInsets.zero,
                              clipBehavior: Clip.antiAlias,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  tokens.cardRadius,
                                ),
                                side: BorderSide(
                                  color: tokens.cardBorderColor,
                                  width: tokens.cardBorderWidth,
                                ),
                              ),
                              child: InkWell(
                                onTap: () => _openForm(product),
                                child: CustomPaint(
                                  foregroundPainter: _StitchedBorderPainter(
                                    color: tokens.cardBorderColor.withValues(
                                      alpha: 0.4,
                                    ),
                                    radius: tokens.cardRadius - AppSpacing.s4,
                                    strokeWidth: AppSizes.stitchedStrokeWidth,
                                    dash: AppSizes.stitchedDash,
                                    gap: AppSizes.stitchedGap,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      AppSpacing.s10,
                                      AppSpacing.s14,
                                      AppSpacing.s8,
                                      AppSpacing.s8,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Stack(
                                              clipBehavior: Clip.none,
                                              children: [
                                                _ProductThumbnail(
                                                  photoPath: hasPhoto
                                                      ? photoPath
                                                      : null,
                                                  categoryIconKey:
                                                      categoryIconKey,
                                                  categoryColor: categoryColor,
                                                ),
                                                if (product.quantity != null)
                                                  Positioned(
                                                    top: -AppSpacing.s4,
                                                    right: -AppSpacing.s4,
                                                    child: _PillBadge(
                                                      text: 'x$quantity',
                                                      background:
                                                          colorScheme.primary,
                                                      foreground:
                                                          colorScheme.onPrimary,
                                                      borderColor: colorScheme
                                                          .surface
                                                          .withValues(
                                                            alpha: 0.9,
                                                          ),
                                                      shadowColor:
                                                          colorScheme.primary,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.s8,
                                            ),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Padding(
                                                    padding: EdgeInsets.only(
                                                      right: showRemaining
                                                          ? AppSizes
                                                                .topOverlayReserveWithStatus
                                                          : AppSizes
                                                                .topOverlayReserve,
                                                    ),
                                                    child: category == null
                                                        ? const SizedBox.shrink()
                                                        : Row(
                                                            children: [
                                                              Icon(
                                                                categoryIconData(
                                                                  categoryIconKey,
                                                                ),
                                                                size: AppSizes
                                                                    .metaIcon,
                                                                color:
                                                                    colorScheme
                                                                        .primary,
                                                              ),
                                                              const SizedBox(
                                                                width:
                                                                    AppSpacing
                                                                        .s4,
                                                              ),
                                                              Expanded(
                                                                child: Text(
                                                                  categoryDisplayName(
                                                                    l10n,
                                                                    category,
                                                                  ).toUpperCase(),
                                                                  style: theme
                                                                      .textTheme
                                                                      .labelSmall
                                                                      ?.copyWith(
                                                                        color: colorScheme
                                                                            .primary,
                                                                        fontWeight:
                                                                            FontWeight.w700,
                                                                      ),
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                  ),
                                                  if (category == null)
                                                    const SizedBox(
                                                      height: AppSpacing.s20,
                                                    ),
                                                  const SizedBox(
                                                    height: AppSpacing.s4,
                                                  ),
                                                  Padding(
                                                    padding: EdgeInsets.only(
                                                      right:
                                                          (category == null
                                                              ? (showRemaining
                                                                    ? AppSizes
                                                                          .topOverlayReserveWithStatus
                                                                    : AppSizes
                                                                          .topOverlayReserve)
                                                              : 0) +
                                                          AppSpacing.s16,
                                                    ),
                                                    child: Text(
                                                      product.name,
                                                      style: theme
                                                          .textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                            color: colorScheme
                                                                .onSurface,
                                                            fontSize: AppSizes
                                                                .productCardTitleFontSize,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    height: AppSpacing.s4,
                                                  ),
                                                  Wrap(
                                                    spacing: AppSpacing.s4,
                                                    runSpacing: AppSpacing.s4,
                                                    children: [
                                                      if (hasLocation)
                                                        _PillBadge(
                                                          text: locationText,
                                                          icon: Icons
                                                              .location_on_outlined,
                                                          background: colorScheme
                                                              .secondaryContainer,
                                                          foreground: colorScheme
                                                              .onSecondaryContainer,
                                                        ),
                                                      _PillBadge(
                                                        text: batchText,
                                                        background: colorScheme
                                                            .surfaceContainerHighest,
                                                        foreground: colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                    ],
                                                  ),
                                                  if (notesText.isNotEmpty) ...[
                                                    const SizedBox(
                                                      height: AppSpacing.s4,
                                                    ),
                                                    Text(
                                                      notesText,
                                                      style: theme
                                                          .textTheme
                                                          .labelSmall
                                                          ?.copyWith(
                                                            color: colorScheme
                                                                .onSurfaceVariant,
                                                            fontStyle: FontStyle
                                                                .italic,
                                                          ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: AppSpacing.s6,
                                            bottom: AppSpacing.s2,
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: mfgDay == null
                                                    ? Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                              left:
                                                                  AppSizes
                                                                      .productThumbnailWidth +
                                                                  AppSpacing.s8,
                                                            ),
                                                        child: Text(
                                                          '${l10n.expShort}: $expiryText',
                                                          style: theme
                                                              .textTheme
                                                              .labelSmall
                                                              ?.copyWith(
                                                                color: colorScheme
                                                                    .onSurfaceVariant,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                              ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      )
                                                    : Row(
                                                        children: [
                                                          Text(
                                                            '${l10n.mfgShort}: $mfgDisplay',
                                                            softWrap: false,
                                                            style: theme
                                                                .textTheme
                                                                .labelSmall
                                                                ?.copyWith(
                                                                  color: colorScheme
                                                                      .onSurfaceVariant,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                ),
                                                          ),
                                                          const SizedBox(
                                                            width:
                                                                AppSpacing.s6,
                                                          ),
                                                          Expanded(
                                                            child: _ExpiryProgressBar(
                                                              value: progress,
                                                              trackColor:
                                                                  colorScheme
                                                                      .surfaceContainerHighest,
                                                              fillColor: tokens
                                                                  .palette
                                                                  .accent,
                                                              borderColor:
                                                                  colorScheme
                                                                      .outlineVariant,
                                                              thumbBorderColor:
                                                                  colorScheme
                                                                      .surface,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width:
                                                                AppSpacing.s6,
                                                          ),
                                                          Text(
                                                            '${l10n.expShort}: $expiryText',
                                                            softWrap: false,
                                                            style: theme
                                                                .textTheme
                                                                .labelSmall
                                                                ?.copyWith(
                                                                  color: colorScheme
                                                                      .onSurfaceVariant,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                              ),
                                              const SizedBox(
                                                width: AppSpacing.s4,
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  right: AppSpacing.s4,
                                                ),
                                                child: _buildProductActionMenu(
                                                  product,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: AppSpacing.s8,
                              right: AppSpacing.s4,
                              child: SizedBox(
                                height: AppSizes.bellButtonSize,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    if (showRemaining) ...[
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth:
                                              AppSizes.productStatusColumnWidth,
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerRight,
                                          child: _PillBadge(
                                            text: statusPillText,
                                            background: statusBg,
                                            gradientEnd: statusBgEnd,
                                            foreground: statusFg,
                                            borderColor: colorScheme.surface
                                                .withValues(alpha: 0.72),
                                            shadowColor: badgeAccent,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(width: AppSpacing.s4),
                                    Tooltip(
                                      message: product.notificationsEnabled
                                          ? l10n.disableNotifications
                                          : l10n.enableNotifications,
                                      child: IconButton(
                                        key: index == 0
                                            ? _firstProductBellKey
                                            : null,
                                        onPressed: () => _toggleNotifications(
                                          product,
                                          !product.notificationsEnabled,
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints:
                                            const BoxConstraints.tightFor(
                                              width: AppSizes.bellButtonSize,
                                              height: AppSizes.bellButtonSize,
                                            ),
                                        iconSize: AppSizes.bellIconSize,
                                        icon: Transform.rotate(
                                          angle: AppSizes.bellTiltRadians,
                                          child: _buildBellIcon(
                                            active:
                                                product.notificationsEnabled,
                                            tokens: tokens,
                                            colorScheme: colorScheme,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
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
          const SizedBox(height: AppSpacing.s8),
          Text(
            l10n.restockAddToShoppingHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          TextField(
            controller: _amountController,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.restockAmountLabel,
              errorText: _error,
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
        FilledButton(onPressed: _submit, child: Text(l10n.saveAction)),
      ],
    );
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({
    required this.text,
    this.icon,
    required this.background,
    this.gradientEnd,
    required this.foreground,
    this.borderColor,
    this.shadowColor,
  });

  final String text;
  final IconData? icon;
  final Color background;
  final Color? gradientEnd;
  final Color foreground;
  final Color? borderColor;
  final Color? shadowColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s2,
      ),
      decoration: BoxDecoration(
        color: gradientEnd == null ? background : null,
        gradient: gradientEnd == null
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [background, gradientEnd!],
              ),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: borderColor == null
            ? null
            : Border.all(
                color: borderColor!,
                width: AppSizes.categoryBadgeBorderThin,
              ),
        boxShadow: shadowColor == null
            ? null
            : [
                BoxShadow(
                  color: shadowColor!.withValues(alpha: 0.26),
                  blurRadius: AppSpacing.s8,
                  offset: const Offset(0, AppSpacing.s2),
                ),
              ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppSizes.metaIcon, color: foreground),
            const SizedBox(width: AppSpacing.s4),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.pillMaxWidth),
            child: Text(
              text,
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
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

class _ProductThumbnail extends StatelessWidget {
  const _ProductThumbnail({
    required this.photoPath,
    required this.categoryIconKey,
    required this.categoryColor,
  });

  final String? photoPath;
  final String categoryIconKey;
  final Color categoryColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final tokens = AppTheme.tokensOf(context);
    final hasPhoto = photoPath != null && photoPath!.trim().isNotEmpty;
    final emojiPrefix = ConstantKeys.categoryEmojiPrefix;
    final imageAsset = ConstantKeys.categoryImageAssets[categoryIconKey];

    Widget content;
    if (hasPhoto) {
      content = Image.file(File(photoPath!), fit: BoxFit.cover);
    } else if (imageAsset != null) {
      content = Padding(
        padding: const EdgeInsets.all(AppSpacing.s2),
        child: Image.asset(
          imageAsset,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        ),
      );
    } else if (categoryIconKey.startsWith(emojiPrefix)) {
      content = Center(
        child: Text(
          categoryIconKey.substring(emojiPrefix.length),
          style: TextStyle(
            fontSize:
                AppSizes.productThumbnailWidth * AppSizes.categoryEmojiScale,
          ),
        ),
      );
    } else {
      content = Center(
        child: Icon(
          categoryIconData(categoryIconKey),
          size:
              AppSizes.productThumbnailWidth * AppSizes.categoryBadgeIconScale,
          color: categoryColor,
        ),
      );
    }

    return Container(
      width: AppSizes.productThumbnailWidth,
      height: AppSizes.productThumbnailHeight,
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorScheme.surfaceContainerLowest,
        border: Border.all(
          color: tokens.cardBorderColor,
          width: tokens.cardBorderWidth,
        ),
        boxShadow: tokens.cardElevation > 0
            ? [
                BoxShadow(
                  color: categoryColor.withValues(alpha: 0.25),
                  blurRadius: AppSpacing.s8,
                  offset: const Offset(0, AppSpacing.s2),
                ),
              ]
            : null,
      ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: categoryColor.withValues(alpha: 0.18),
          border: Border.all(
            color: categoryColor.withValues(alpha: 0.45),
            width: AppSizes.categoryBadgeBorderThin,
          ),
        ),
        child: content,
      ),
    );
  }
}

class _ExpiryProgressBar extends StatelessWidget {
  const _ExpiryProgressBar({
    required this.value,
    required this.trackColor,
    required this.fillColor,
    required this.borderColor,
    required this.thumbBorderColor,
  });

  final double value;
  final Color trackColor;
  final Color fillColor;
  final Color borderColor;
  final Color thumbBorderColor;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final thumbLeft = ((width - AppSizes.expiryProgressThumbSize) * clamped)
            .clamp(0.0, width);
        return SizedBox(
          height: AppSizes.expiryProgressThumbSize,
          child: Stack(
            alignment: Alignment.centerLeft,
            clipBehavior: Clip.none,
            children: [
              Container(
                height: AppSizes.expiryProgressHeight,
                decoration: BoxDecoration(
                  color: trackColor,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(
                    color: borderColor,
                    width: AppSizes.categoryBadgeBorderThin,
                  ),
                ),
              ),
              FractionallySizedBox(
                widthFactor: clamped,
                child: Container(
                  height: AppSizes.expiryProgressHeight,
                  decoration: BoxDecoration(
                    color: fillColor,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
              ),
              Positioned(
                left: thumbLeft,
                child: Container(
                  width: AppSizes.expiryProgressThumbSize,
                  height: AppSizes.expiryProgressThumbSize,
                  decoration: BoxDecoration(
                    color: fillColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: thumbBorderColor,
                      width: AppSizes.categoryBadgeBorderThin,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.blackShadow,
                        blurRadius: AppSpacing.s2,
                        offset: const Offset(0, AppSpacing.s2),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StitchedBorderPainter extends CustomPainter {
  const _StitchedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dash,
    required this.gap,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = AppSpacing.s4;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = distance + dash > metric.length
            ? metric.length
            : distance + dash;
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StitchedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dash != dash ||
        oldDelegate.gap != gap;
  }
}
