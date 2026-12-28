import 'package:animate_do/animate_do.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/widgets/responsive_content.dart';
import 'package:expirygo/core/widgets/brand_logo.dart';
import 'package:expirygo/core/theme/app_theme.dart';
import 'package:expirygo/core/theme/theme_style.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/utils/coach_tour.dart';
import 'package:expirygo/core/utils/date_format_controller.dart';
import 'package:expirygo/core/utils/date_formatter.dart';
import 'package:expirygo/core/widgets/coach_content.dart';
import 'package:expirygo/core/widgets/language_toggle.dart';
import 'package:expirygo/features/auth/presentation/controllers/auth_controller.dart';
import 'package:expirygo/features/categories/presentation/controllers/categories_controller.dart';
import 'package:expirygo/features/categories/presentation/pages/category_page.dart';
import 'package:expirygo/features/categories/presentation/utils/category_localization.dart';
import 'package:expirygo/features/categories/presentation/widgets/category_icon_badge.dart';
import 'package:expirygo/features/expiry/domain/entities/expiry_status.dart';
import 'package:expirygo/features/export/presentation/pages/export_page.dart';
import 'package:expirygo/features/home/data/home_coach_local_datasource.dart';
import 'package:expirygo/features/home/presentation/widgets/stat_card.dart';
import 'package:expirygo/features/notifications/presentation/controllers/notifications_controller.dart';
import 'package:expirygo/features/notifications/presentation/pages/notifications_page.dart';
import 'package:expirygo/features/products/presentation/controllers/products_controller.dart';
import 'package:expirygo/features/products/presentation/pages/product_form_page.dart';
import 'package:expirygo/features/products/presentation/pages/products_page.dart';
import 'package:expirygo/features/products/presentation/widgets/expiry_status_chip.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  static const _widgetChannel = MethodChannel('expirygo/widget');
  final _bellKey = GlobalKey();
  final _heroKey = GlobalKey();
  final _statsKey = GlobalKey();
  final _scrollController = ScrollController();
  bool _coachChecked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _setupWidgetQuickAdd();
      if (!mounted) return;
      await _loadData();
      if (!mounted) return;
      await _maybeShowFirstCoach();
      ref.read(authControllerProvider.notifier).touchSession();
    });
  }

  @override
  void dispose() {
    _widgetChannel.setMethodCallHandler(null);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _setupWidgetQuickAdd() async {
    try {
      _widgetChannel.setMethodCallHandler((call) async {
        if (call.method == 'quickAdd') {
          await _openQuickAddForm();
        }
      });
      final shouldOpen = await _widgetChannel.invokeMethod<bool>(
        'getInitialAction',
      );
      if (shouldOpen == true && mounted) {
        await _openQuickAddForm();
      }
    } catch (_) {}
  }

  Future<void> _openQuickAddForm() async {
    if (!mounted) return;
    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(builder: (_) => const ProductFormPage()),
    );
    if (mounted) await _loadData();
  }

  Future<void> _maybeShowFirstCoach() async {
    if (_coachChecked || !mounted) return;
    _coachChecked = true;

    var seen = true;
    try {
      seen = await ref.read(homeCoachLocalDatasourceProvider).hasSeenCoach();
    } catch (_) {}
    if (!mounted || seen) return;

    await Future<void>.delayed(AppDurations.coachDelay);
    if (!mounted) return;

    await _showCoachMarks();
    try {
      await ref.read(homeCoachLocalDatasourceProvider).markSeen();
    } catch (_) {}
  }

  Future<void> _showCoachMarks() async {
    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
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
      _bellKey,
      l10n.coachNotificationsTitle,
      l10n.coachNotificationsBody,
    );
    addTarget(_heroKey, l10n.coachHeroTitle, l10n.coachHeroBody);
    addTarget(
      _statsKey,
      l10n.coachStatsTitle,
      l10n.coachStatsBody,
      align: ContentAlign.top,
    );

    if (targets.isEmpty) return;

    showCoachTour(
      context: context,
      targets: targets,
      skipLabel: l10n.onboardingSkip,
    );
  }

  Future<void> _loadData() async {
    await ref.read(categoriesControllerProvider.notifier).load();
    await ref.read(productsControllerProvider.notifier).load();
    final products = ref.read(productsControllerProvider).products;
    final productsController = ref.read(productsControllerProvider.notifier);
    final notificationsController = ref.read(
      notificationsControllerProvider.notifier,
    );
    await notificationsController.syncFromProducts(
      products: products,
      statusFor: productsController.statusFor,
    );
    if (!mounted) return;
    await notificationsController.syncOsNotifications(
      products: products,
      statusFor: productsController.statusFor,
      warningDaysFor: productsController.warningDaysFor,
      secondaryWarningDaysFor: productsController.secondaryWarningDaysFor,
      languageCode: Localizations.localeOf(context).languageCode,
      dateFormat: ref.read(dateFormatControllerProvider),
    );
  }

  Future<void> _openProducts() async {
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => const ProductsPage()));
    if (mounted) await _loadData();
  }

  Future<void> _openStatus(ExpiryStatus status) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProductsPage(initialStatus: status),
      ),
    );
    if (mounted) await _loadData();
  }

  Future<void> _openCategories() async {
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => const CategoryPage()));
    if (mounted) await _loadData();
  }

  Future<void> _openExport() async {
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => const ExportPage()));
    if (mounted) await _loadData();
  }

  Future<void> _openNotifications() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const NotificationsPage()),
    );
    if (mounted) await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final tokens = AppTheme.tokensOf(context);
    final isCozyDark =
        tokens.style == AppThemeStyle.cozy &&
        theme.brightness == Brightness.dark;
    final heroStart = isCozyDark
        ? Color.lerp(
            colorScheme.surfaceContainerHigh,
            colorScheme.primary,
            0.24,
          )!
        : colorScheme.primary;
    final heroEnd = isCozyDark
        ? Color.lerp(
            colorScheme.surfaceContainerHigh,
            colorScheme.tertiary,
            0.18,
          )!
        : colorScheme.tertiary;
    final l10n = context.l10n;
    final productsState = ref.watch(productsControllerProvider);
    final categoriesState = ref.watch(categoriesControllerProvider);
    final dateFormat = ref.watch(dateFormatControllerProvider);
    final controller = ref.read(productsControllerProvider.notifier);
    final notificationsState = ref.watch(notificationsControllerProvider);
    final products = productsState.products;
    final unreadNotifications = notificationsState.unreadCount;
    final categoriesById = {
      for (final category in categoriesState.categories) category.id: category,
    };
    final upcoming =
        products
            .where(
              (product) => controller.statusFor(product) != ExpiryStatus.safe,
            )
            .toList()
          ..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));

    final expiring = products
        .where(
          (product) =>
              controller.statusFor(product) == ExpiryStatus.expiringSoon,
        )
        .length;
    final expired = products
        .where(
          (product) => controller.statusFor(product) == ExpiryStatus.expired,
        )
        .length;
    final safe = products.length - expiring - expired;

    final categoryStats =
        categoriesState.categories
            .map((category) {
              final count = products
                  .where((product) => product.categoryId == category.id)
                  .length;
              return (category: category, count: count);
            })
            .where((entry) => entry.count > 0)
            .toList()
          ..sort((a, b) => b.count.compareTo(a.count));

    return Scaffold(
      appBar: AppBar(
        title: BrandLogo(
          text: true,
          width: AppSizes.appBarWordmarkWidth,
          height: AppSizes.appBarLogoHeight,
          fit: BoxFit.contain,
          semanticsLabel: l10n.appTitle,
        ),
        actions: [
          IconButton(
            onPressed: _showCoachMarks,
            tooltip: l10n.coachTooltip,
            icon: const Icon(Icons.help_outline_rounded),
          ),
          IconButton(
            key: _bellKey,
            onPressed: _openNotifications,
            tooltip: l10n.notificationsTooltip,
            icon: Badge(
              isLabelVisible: unreadNotifications > 0,
              label: Text(
                unreadNotifications > 99 ? '99+' : '$unreadNotifications',
              ),
              child: const Icon(Icons.notifications_rounded),
            ),
          ),
          const LanguageToggle(),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContent(
          child: productsState.isLoading && products.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s16,
                      AppSpacing.s16,
                      AppSpacing.s24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _HomeEntrance(
                          index: 0,
                          child: Container(
                            key: _heroKey,
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.s20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [heroStart, heroEnd],
                              ),
                              borderRadius: BorderRadius.circular(AppRadii.lg),
                              boxShadow: [
                                BoxShadow(
                                  color: heroStart.withValues(
                                    alpha: isCozyDark ? 0.14 : 0.35,
                                  ),
                                  blurRadius: isCozyDark
                                      ? AppSpacing.s10
                                      : AppSpacing.s16,
                                  offset: const Offset(0, AppSpacing.s6),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.homeWelcome,
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                              color: AppColors.white,
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: AppSpacing.s6),
                                      Text(
                                        l10n.homeSubtitle,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: AppColors.whiteSoft,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s12),
                                Container(
                                  width: AppSizes.heroBadge,
                                  height: AppSizes.heroBadge,
                                  padding: const EdgeInsets.all(AppSpacing.s6),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.md,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.blackShadow,
                                        blurRadius: AppSpacing.s8,
                                        offset: const Offset(0, AppSpacing.s2),
                                      ),
                                    ],
                                  ),
                                  child: const BrandLogo(
                                    text: false,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s20),
                        _HomeEntrance(
                          index: 1,
                          child: Row(
                            key: _statsKey,
                            children: [
                              Expanded(
                                child: StatCard(
                                  label: l10n.statTotal,
                                  value: products.length,
                                  icon: Icons.inventory_2_outlined,
                                  background: colorScheme.primaryContainer,
                                  foreground: colorScheme.onPrimaryContainer,
                                  onTap: _openProducts,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s10),
                              Expanded(
                                child: StatCard(
                                  label: l10n.statExpiring,
                                  value: expiring,
                                  icon: Icons.schedule_rounded,
                                  background: colorScheme.tertiaryContainer,
                                  foreground: colorScheme.onTertiaryContainer,
                                  onTap: () =>
                                      _openStatus(ExpiryStatus.expiringSoon),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s10),
                              Expanded(
                                child: StatCard(
                                  label: l10n.statExpired,
                                  value: expired,
                                  icon: Icons.warning_amber_rounded,
                                  background: colorScheme.errorContainer,
                                  foreground: colorScheme.onErrorContainer,
                                  onTap: () =>
                                      _openStatus(ExpiryStatus.expired),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s16),
                        _HomeEntrance(
                          index: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (products.isNotEmpty) ...[
                                _DistributionBar(
                                  safe: safe,
                                  expiring: expiring,
                                  expired: expired,
                                ),
                                const SizedBox(height: AppSpacing.s10),
                              ],
                              Text(
                                l10n.safeCountMessage(safe),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (upcoming.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s24),
                          _HomeEntrance(
                            index: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.upcomingExpiriesTitle,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s10),
                                ...upcoming.take(5).map((product) {
                                  final status = controller.statusFor(product);
                                  final category =
                                      categoriesById[product.categoryId];
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.s8,
                                    ),
                                    child: Card(
                                      margin: EdgeInsets.zero,
                                      child: ListTile(
                                        dense: true,
                                        leading: CategoryIconBadge(
                                          iconKey: category?.iconKey ?? 'other',
                                          colorValue:
                                              category?.colorValue ??
                                              AppColors.categoryFallbackValue,
                                          size: AppSizes.categoryBadgeIcon,
                                        ),
                                        title: Text(
                                          product.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        subtitle: Text(
                                          '${product.batch} • '
                                          '${DateFormatter.formatDate(product.expiryDate, dateFormat, Localizations.localeOf(context).languageCode)}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        trailing: ExpiryStatusChip(
                                          status: status,
                                        ),
                                        onTap: () => _openStatus(status),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],
                        if (categoryStats.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s24),
                          _HomeEntrance(
                            index: 4,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.categoryStatsTitle,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s10),
                                SizedBox(
                                  height: AppSizes.categoryStatHeight,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: categoryStats.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(width: AppSpacing.s10),
                                    itemBuilder: (context, index) {
                                      final entry = categoryStats[index];
                                      return _CategoryStatCard(
                                        iconKey: entry.category.iconKey,
                                        colorValue: entry.category.colorValue,
                                        name: categoryDisplayName(
                                          l10n,
                                          entry.category,
                                        ),
                                        countLabel: l10n.categoryProductCount(
                                          entry.count,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.s24),
                        _HomeEntrance(
                          index: 5,
                          child: Text(
                            l10n.quickActions,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s10),
                        _HomeEntrance(
                          index: 6,
                          child: _QuickActionCard(
                            icon: Icons.inventory_2_rounded,
                            color: colorScheme.primary,
                            background: colorScheme.primaryContainer,
                            title: l10n.myProducts,
                            subtitle: l10n.myProductsSubtitle,
                            onTap: _openProducts,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s10),
                        _HomeEntrance(
                          index: 7,
                          child: _QuickActionCard(
                            icon: Icons.category_rounded,
                            color: colorScheme.secondary,
                            background: colorScheme.secondaryContainer,
                            title: l10n.categoriesTitle,
                            subtitle: l10n.categoriesSubtitle,
                            onTap: _openCategories,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s10),
                        _HomeEntrance(
                          index: 8,
                          child: _QuickActionCard(
                            icon: Icons.import_export_rounded,
                            color: colorScheme.tertiary,
                            background: colorScheme.tertiaryContainer,
                            title: l10n.excelDataTitle,
                            subtitle: l10n.excelDataSubtitle,
                            onTap: _openExport,
                          ),
                        ),
                        if (productsState.errorMessage != null) ...[
                          const SizedBox(height: AppSpacing.s20),
                          Text(
                            productsState.errorMessage!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.error,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          Align(
                            alignment: Alignment.center,
                            child: FilledButton.icon(
                              onPressed: _loadData,
                              icon: const Icon(Icons.refresh_rounded),
                              label: Text(l10n.tryAgain),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _DistributionBar extends StatelessWidget {
  const _DistributionBar({
    required this.safe,
    required this.expiring,
    required this.expired,
  });

  final int safe;
  final int expiring;
  final int expired;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: SizedBox(
        height: AppSizes.distributionBarHeight,
        child: Row(
          children: [
            if (safe > 0)
              Expanded(
                flex: safe,
                child: Container(color: colorScheme.primary),
              ),
            if (expiring > 0)
              Expanded(
                flex: expiring,
                child: Container(color: colorScheme.tertiary),
              ),
            if (expired > 0)
              Expanded(
                flex: expired,
                child: Container(color: colorScheme.error),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryStatCard extends StatelessWidget {
  const _CategoryStatCard({
    required this.iconKey,
    required this.colorValue,
    required this.name,
    required this.countLabel,
  });

  final String iconKey;
  final int colorValue;
  final String name;
  final String countLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = AppTheme.tokensOf(context);
    final color = Color(colorValue);
    final isCozy = tokens.style == AppThemeStyle.cozy;
    final cardBackground = isCozy
        ? Color.lerp(theme.colorScheme.surfaceContainerLowest, color, 0.08)!
        : Color.lerp(theme.colorScheme.surfaceContainerLowest, color, 0.06)!;
    final borderColor = isCozy
        ? color.withValues(alpha: 0.24)
        : color.withValues(alpha: 0.18);
    final shadowColor = isCozy
        ? color.withValues(alpha: 0.08)
        : color.withValues(alpha: 0.12);

    return Container(
      width: AppSizes.categoryStatWidth,
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        border: Border.all(color: borderColor, width: tokens.cardBorderWidth),
        boxShadow: tokens.cardElevation > 0
            ? [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: AppSpacing.s8,
                  offset: const Offset(0, AppSpacing.s2),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryIconBadge(
                iconKey: iconKey,
                colorValue: colorValue,
                size: AppSizes.categoryStatBadge,
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  name,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            countLabel,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final colorScheme = theme.colorScheme;
    final tokens = AppTheme.tokensOf(context);
    final isCozyDark =
        tokens.style == AppThemeStyle.cozy &&
        theme.brightness == Brightness.dark;
    final cardBackground = isCozyDark
        ? Color.lerp(colorScheme.surfaceContainerHigh, background, 0.24)!
        : background.withValues(alpha: 0.65);
    final iconColor = isCozyDark
        ? Color.lerp(colorScheme.surfaceContainerHigh, color, 0.32)!
        : color;
    final radius = BorderRadius.circular(tokens.cardRadius);
    final shape = RoundedRectangleBorder(
      borderRadius: radius,
      side: BorderSide(
        color: isCozyDark
            ? colorScheme.outline.withValues(alpha: 0.25)
            : tokens.cardBorderColor,
        width: tokens.cardBorderWidth,
      ),
    );

    return Material(
      color: cardBackground,
      elevation: tokens.cardElevation,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.25),
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s14),
          child: Row(
            children: [
              Container(
                width: AppSizes.categoryBadge,
                height: AppSizes.categoryBadge,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      iconColor,
                      isCozyDark
                          ? Color.lerp(
                              colorScheme.surfaceContainerHigh,
                              color,
                              0.12,
                            )!
                          : color.withValues(alpha: 0.65),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  boxShadow: [
                    BoxShadow(
                      color: iconColor.withValues(
                        alpha: isCozyDark ? 0.14 : 0.35,
                      ),
                      blurRadius: AppSpacing.s8,
                      offset: const Offset(0, AppSpacing.s2),
                    ),
                  ],
                ),
                child: Icon(icon, color: AppColors.white),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeEntrance extends StatelessWidget {
  const _HomeEntrance({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.of(context).disableAnimations;
    return FadeInUp(
      delay: AppDurations.homeStagger * index,
      duration: AppDurations.homeSectionAnimation,
      curve: Curves.easeOutCubic,
      from: AppSizes.homeSlidePixels,
      animate: animate,
      child: child,
    );
  }
}
