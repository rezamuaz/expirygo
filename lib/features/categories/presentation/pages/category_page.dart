import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/widgets/responsive_content.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/utils/coach_tour.dart';
import 'package:expirygo/core/utils/date_format_controller.dart';
import 'package:expirygo/core/widgets/coach_content.dart';
import 'package:expirygo/features/categories/domain/constants/default_categories.dart';
import 'package:expirygo/features/categories/domain/entities/category.dart';
import 'package:expirygo/features/categories/presentation/controllers/categories_controller.dart';
import 'package:expirygo/features/categories/presentation/pages/category_form_page.dart';
import 'package:expirygo/features/categories/presentation/utils/category_localization.dart';
import 'package:expirygo/features/categories/presentation/widgets/category_icon_badge.dart';
import 'package:expirygo/features/notifications/presentation/controllers/notifications_controller.dart';
import 'package:expirygo/features/products/presentation/controllers/products_controller.dart';

class CategoryPage extends ConsumerStatefulWidget {
  const CategoryPage({super.key});

  @override
  ConsumerState<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends ConsumerState<CategoryPage> {
  final _fabKey = GlobalKey();
  final _firstCategoryKey = GlobalKey();
  final _categoriesScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(categoriesControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _categoriesScrollController.dispose();
    super.dispose();
  }

  Future<void> _showCoachMarks() async {
    if (_categoriesScrollController.hasClients) {
      await _categoriesScrollController.animateTo(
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
      _fabKey,
      l10n.coachCategoriesAddTitle,
      l10n.coachCategoriesAddBody,
      align: ContentAlign.top,
    );
    addTarget(
      _firstCategoryKey,
      l10n.coachCategoriesEditTitle,
      l10n.coachCategoriesEditBody,
    );

    showCoachTour(
      context: context,
      targets: targets,
      skipLabel: l10n.onboardingSkip,
    );
  }

  void _openCreateCategory() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const CategoryFormPage()),
    );
  }

  Future<void> _openEditCategory(Category category) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CategoryFormPage(category: category),
      ),
    );
    if (!mounted) return;
    await _refreshCategoryEffects();
  }

  Future<void> _deleteCategory(Category category) async {
    final l10n = context.l10n;
    final others = ref
        .read(categoriesControllerProvider)
        .categories
        .where((item) => item.id != category.id)
        .toList();
    if (others.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.noReplacementCategory)));
      return;
    }
    final reassignId = await showDialog<String>(
      context: context,
      builder: (_) =>
          _DeleteCategoryDialog(category: category, alternatives: others),
    );
    if (reassignId == null || !mounted) return;
    await ref
        .read(categoriesControllerProvider.notifier)
        .deleteCategory(category.id, reassignId);
    if (!mounted) return;
    await _refreshCategoryEffects();
  }

  Future<void> _refreshCategoryEffects() async {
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

  Future<void> _editReminderDays(Category category) async {
    final result = await showDialog<({int days, int? secondaryDays})>(
      context: context,
      builder: (_) => _EditReminderDaysDialog(
        initialDays: category.reminderDays,
        initialSecondaryDays: category.secondaryReminderDays,
      ),
    );
    if (result == null || !mounted) return;

    await ref
        .read(categoriesControllerProvider.notifier)
        .updateReminderDays(category.id, result.days, result.secondaryDays);
    if (!mounted) return;
    await _refreshCategoryEffects();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final state = ref.watch(categoriesControllerProvider);
    final controller = ref.read(categoriesControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categoriesTitle),
        actions: [
          IconButton(
            onPressed: _showCoachMarks,
            tooltip: l10n.coachTooltip,
            icon: const Icon(Icons.help_outline_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: _fabKey,
        onPressed: _openCreateCategory,
        icon: const Icon(Icons.add),
        label: Text(l10n.addCategory),
      ),
      body: SafeArea(
        child: ResponsiveContent(
          child: Builder(
            builder: (context) {
              if (state.isLoading && state.categories.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.errorMessage != null && state.categories.isEmpty) {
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
                        Text(state.errorMessage!, textAlign: TextAlign.center),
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

              if (state.categories.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.category_rounded,
                          size: AppSizes.emptyStateIcon,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(height: AppSpacing.s16),
                        Text(
                          l10n.noCategoriesTitle,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        Text(
                          l10n.noCategoriesSubtitle,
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

              return ListView.separated(
                controller: _categoriesScrollController,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s8,
                  AppSpacing.s16,
                  AppSpacing.listBottom,
                ),
                itemCount: state.categories.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.s10),
                itemBuilder: (context, index) {
                  final category = state.categories[index];
                  return Card(
                    key: index == 0 ? _firstCategoryKey : null,
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      onTap: () => _openEditCategory(category),
                      leading: CategoryIconBadge(
                        iconKey: category.iconKey,
                        colorValue: category.colorValue,
                      ),
                      title: Text(
                        categoryDisplayName(l10n, category),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        l10n.categoryReminderSummary(category.reminderDays),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => _editReminderDays(category),
                            tooltip: l10n.editReminderTooltip,
                            icon: const Icon(Icons.timer_outlined),
                          ),
                          PopupMenuButton<String>(
                            padding: EdgeInsets.zero,
                            onSelected: (value) {
                              if (value == 'delete') {
                                _deleteCategory(category);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'delete',
                                child: Text(l10n.delete),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _EditReminderDaysDialog extends StatefulWidget {
  const _EditReminderDaysDialog({
    required this.initialDays,
    this.initialSecondaryDays,
  });

  final int initialDays;
  final int? initialSecondaryDays;

  @override
  State<_EditReminderDaysDialog> createState() =>
      _EditReminderDaysDialogState();
}

class _EditReminderDaysDialogState extends State<_EditReminderDaysDialog> {
  late final TextEditingController _controller;
  late final TextEditingController _secondaryController;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialDays}');
    _secondaryController = TextEditingController(
      text: widget.initialSecondaryDays == null
          ? ''
          : '${widget.initialSecondaryDays}',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _secondaryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selectedDays = int.tryParse(_controller.text.trim());
    final secondaryText = _secondaryController.text.trim();
    final secondaryDays = secondaryText.isEmpty
        ? null
        : int.tryParse(secondaryText);
    final validPrimary = selectedDays != null && selectedDays >= 1;
    final validSecondary =
        secondaryText.isEmpty ||
        (secondaryDays != null &&
            secondaryDays >= 1 &&
            secondaryDays != selectedDays);
    final valid = validPrimary && validSecondary;

    return AlertDialog(
      title: Text(l10n.editReminderDaysTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                for (final days in DefaultCategories.reminderPresets)
                  ChoiceChip(
                    label: Text(l10n.reminderDaysValue(days)),
                    selected: selectedDays == days,
                    onSelected: (_) =>
                        setState(() => _controller.text = '$days'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.categoryReminderCustomLabel,
                errorText: validPrimary ? null : l10n.categoryReminderInvalid,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            Text(
              l10n.secondaryReminderLabel,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.s8),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                ChoiceChip(
                  label: Text(l10n.reminderNone),
                  selected: secondaryText.isEmpty,
                  onSelected: (_) =>
                      setState(() => _secondaryController.text = ''),
                ),
                for (final days in DefaultCategories.reminderPresets)
                  ChoiceChip(
                    label: Text(l10n.reminderDaysValue(days)),
                    selected: secondaryDays == days,
                    onSelected: (_) =>
                        setState(() => _secondaryController.text = '$days'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            TextField(
              controller: _secondaryController,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.secondaryReminderLabel,
                errorText: validSecondary
                    ? null
                    : l10n.secondaryReminderInvalid,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: valid
              ? () =>
                    Navigator.of(context)
                        .pop((days: selectedDays, secondaryDays: secondaryDays))
              : null,
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}

class _DeleteCategoryDialog extends StatefulWidget {
  const _DeleteCategoryDialog({
    required this.category,
    required this.alternatives,
  });

  final Category category;
  final List<Category> alternatives;

  @override
  State<_DeleteCategoryDialog> createState() => _DeleteCategoryDialogState();
}

class _DeleteCategoryDialogState extends State<_DeleteCategoryDialog> {
  late String _reassignId;

  @override
  void initState() {
    super.initState();
    _reassignId = widget.alternatives.first.id;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.deleteCategoryTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.deleteCategoryMessage(
              categoryDisplayName(l10n, widget.category),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          DropdownButtonFormField<String>(
            initialValue: _reassignId,
            decoration: InputDecoration(labelText: l10n.reassignCategoryLabel),
            items: widget.alternatives
                .map(
                  (category) => DropdownMenuItem(
                    value: category.id,
                    child: Text(categoryDisplayName(l10n, category)),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _reassignId = value);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_reassignId),
          child: Text(l10n.delete),
        ),
      ],
    );
  }
}
