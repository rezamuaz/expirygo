import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/widgets/responsive_content.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/features/categories/domain/constants/default_categories.dart';
import 'package:expirygo/features/categories/domain/entities/category.dart';
import 'package:expirygo/features/categories/presentation/controllers/categories_controller.dart';
import 'package:expirygo/features/categories/presentation/widgets/category_icon_badge.dart';

class CategoryFormPage extends ConsumerStatefulWidget {
  const CategoryFormPage({super.key, this.category});

  final Category? category;

  @override
  ConsumerState<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends ConsumerState<CategoryFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _customEmojiController = TextEditingController();
  final _reminderDaysController = TextEditingController(text: '7');
  final _secondaryReminderDaysController = TextEditingController();

  String _selectedIcon = DefaultCategories.iconKeys.first;
  int _selectedColor = DefaultCategories.colorValues.first;
  bool _saving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final category = widget.category;
    if (category != null) {
      _nameController.text = category.name;
      _reminderDaysController.text = '${category.reminderDays}';
      if (category.secondaryReminderDays != null) {
        _secondaryReminderDaysController.text =
            '${category.secondaryReminderDays}';
      }
      _selectedColor = category.colorValue;
      _selectedIcon = category.iconKey;
      if (category.iconKey.startsWith(ConstantKeys.categoryEmojiPrefix)) {
        _customEmojiController.text = category.iconKey.substring(
          ConstantKeys.categoryEmojiPrefix.length,
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _customEmojiController.dispose();
    _reminderDaysController.dispose();
    _secondaryReminderDaysController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final existing = ref.read(categoriesControllerProvider).categories;
    final editingId = widget.category?.id;
    final duplicate = existing.any(
      (category) =>
          category.id != editingId &&
          category.name.toLowerCase() == name.toLowerCase(),
    );
    if (duplicate) {
      setState(() => _errorMessage = context.l10n.categoryNameExists);
      return;
    }

    final reminderDays = int.tryParse(_reminderDaysController.text.trim());
    if (reminderDays == null || reminderDays < 1) {
      setState(() => _errorMessage = context.l10n.categoryReminderInvalid);
      return;
    }
    final secondaryText = _secondaryReminderDaysController.text.trim();
    final secondaryDays = secondaryText.isEmpty
        ? null
        : int.tryParse(secondaryText);
    if (secondaryText.isNotEmpty &&
        (secondaryDays == null ||
            secondaryDays < 1 ||
            secondaryDays == reminderDays)) {
      setState(() => _errorMessage = context.l10n.secondaryReminderInvalid);
      return;
    }

    setState(() {
      _saving = true;
      _errorMessage = null;
    });

    try {
      final controller = ref.read(categoriesControllerProvider.notifier);
      final editing = widget.category;
      if (editing == null) {
        await controller.createCategory(
          name: name,
          iconKey: _selectedIcon,
          colorValue: _selectedColor,
          reminderDays: reminderDays,
          secondaryReminderDays: secondaryDays,
        );
      } else {
        await controller.updateCategory(
          Category(
            id: editing.id,
            name: name,
            iconKey: _selectedIcon,
            colorValue: _selectedColor,
            reminderDays: reminderDays,
            secondaryReminderDays: secondaryDays,
          ),
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorMessage = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category == null
              ? l10n.createCategoryTitle
              : l10n.editCategoryTitle,
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: ResponsiveContent(
          maxWidth: AppSizes.tabletFormWidth,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.s16),
              children: [
                Center(
                  child: CategoryIconBadge(
                    iconKey: _selectedIcon,
                    colorValue: _selectedColor,
                    size: AppSizes.headerIcon,
                  ),
                ),
                const SizedBox(height: AppSpacing.s20),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: l10n.categoryNameLabel,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.categoryNameRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.s20),
                Text(
                  l10n.categoryReminderLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    for (final days in DefaultCategories.reminderPresets)
                      ChoiceChip(
                        label: Text(l10n.reminderDaysValue(days)),
                        selected:
                            _reminderDaysController.text.trim() == '$days',
                        onSelected: (_) => setState(
                          () => _reminderDaysController.text = '$days',
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                TextFormField(
                  controller: _reminderDaysController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.categoryReminderCustomLabel,
                  ),
                  validator: (value) {
                    final days = int.tryParse(value?.trim() ?? '');
                    if (days == null || days < 1) {
                      return l10n.categoryReminderInvalid;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.s20),
                Text(
                  l10n.secondaryReminderLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    ChoiceChip(
                      label: Text(l10n.reminderNone),
                      selected: _secondaryReminderDaysController.text
                          .trim()
                          .isEmpty,
                      onSelected: (_) => setState(
                        () => _secondaryReminderDaysController.text = '',
                      ),
                    ),
                    for (final days in DefaultCategories.reminderPresets)
                      ChoiceChip(
                        label: Text(l10n.reminderDaysValue(days)),
                        selected:
                            _secondaryReminderDaysController.text.trim() ==
                            '$days',
                        onSelected: (_) => setState(
                          () => _secondaryReminderDaysController.text = '$days',
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                TextFormField(
                  controller: _secondaryReminderDaysController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.secondaryReminderLabel,
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) return null;
                    final days = int.tryParse(text);
                    final primary = int.tryParse(
                      _reminderDaysController.text.trim(),
                    );
                    if (days == null || days < 1 || days == primary) {
                      return l10n.secondaryReminderInvalid;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.s20),
                Text(
                  l10n.categoryIconLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                Wrap(
                  spacing: AppSpacing.s12,
                  runSpacing: AppSpacing.s12,
                  children: [
                    for (var i = 0; i < DefaultCategories.iconKeys.length; i++)
                      _IconChoice(
                        iconKey: DefaultCategories.iconKeys[i],
                        colorValue:
                            DefaultCategories.colorValues[i %
                                DefaultCategories.colorValues.length],
                        selected:
                            _selectedIcon == DefaultCategories.iconKeys[i],
                        onTap: () {
                          _customEmojiController.clear();
                          setState(() {
                            _selectedIcon = DefaultCategories.iconKeys[i];
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                TextField(
                  controller: _customEmojiController,
                  decoration: InputDecoration(
                    labelText: l10n.categoryEmojiLabel,
                    hintText: l10n.categoryEmojiHint,
                  ),
                  onChanged: (value) {
                    final text = value.trim();
                    setState(() {
                      if (text.isNotEmpty) {
                        _selectedIcon =
                            '${ConstantKeys.categoryEmojiPrefix}$text';
                      } else if (_selectedIcon.startsWith(
                        ConstantKeys.categoryEmojiPrefix,
                      )) {
                        _selectedIcon = DefaultCategories.iconKeys.first;
                      }
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.s20),
                Text(
                  l10n.categoryColorLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                Wrap(
                  spacing: AppSpacing.s12,
                  runSpacing: AppSpacing.s12,
                  children: [
                    for (final colorValue in DefaultCategories.colorValues)
                      _ColorChoice(
                        colorValue: colorValue,
                        selected: _selectedColor == colorValue,
                        onTap: () =>
                            setState(() => _selectedColor = colorValue),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s8,
            AppSpacing.s16,
            AppSpacing.s16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_errorMessage != null) ...[
                Text(
                  _errorMessage!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s8),
              ],
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: AppSizes.spinnerSmall,
                        height: AppSizes.spinnerSmall,
                        child: CircularProgressIndicator(
                          strokeWidth: AppSizes.spinnerStroke,
                        ),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(l10n.saveCategory),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.iconKey,
    required this.colorValue,
    required this.selected,
    required this.onTap,
  });

  final String iconKey;
  final int colorValue;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.selection,
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: selected ? colorScheme.primary : Colors.transparent,
            width: AppSizes.categoryBadgeBorder,
          ),
          color: selected
              ? colorScheme.primaryContainer.withValues(alpha: 0.4)
              : Colors.transparent,
        ),
        child: CategoryIconBadge(
          iconKey: iconKey,
          colorValue: colorValue,
          size: AppSizes.categoryChoiceBadge,
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.colorValue,
    required this.selected,
    required this.onTap,
  });

  final int colorValue;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(colorValue);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSizes.categoryBadge,
        height: AppSizes.categoryBadge,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.95),
              color.withValues(alpha: 0.65),
            ],
          ),
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.white : AppColors.whiteMuted,
            width: selected
                ? AppSizes.categoryBadgeBorder
                : AppSizes.categoryBadgeBorderThin,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.5),
                    blurRadius: AppSpacing.s8,
                    offset: const Offset(0, AppSpacing.s2),
                  ),
                ]
              : null,
        ),
        child: selected
            ? const Icon(Icons.check_rounded, color: AppColors.white)
            : null,
      ),
    );
  }
}
