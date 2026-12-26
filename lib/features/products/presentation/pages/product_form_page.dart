import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/utils/date_formatter.dart';
import 'package:expirygo/core/widgets/language_toggle.dart';
import 'package:expirygo/features/categories/presentation/controllers/categories_controller.dart';
import 'package:expirygo/features/categories/presentation/pages/category_page.dart';
import 'package:expirygo/features/categories/presentation/utils/category_localization.dart';
import 'package:expirygo/features/categories/presentation/widgets/category_icon_badge.dart';
import 'package:expirygo/features/expiry/domain/usecases/parse_spoken_date.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';
import 'package:expirygo/features/products/presentation/controllers/products_controller.dart';

enum _VoiceField { name, expiryDate, purchaseDate }

class ProductFormPage extends ConsumerStatefulWidget {
  const ProductFormPage({super.key, this.product});

  final Product? product;

  @override
  ConsumerState<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends ConsumerState<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _speech = SpeechToText();
  late final TextEditingController _nameController;
  late final TextEditingController _batchController;
  late final TextEditingController _quantityController;
  late final TextEditingController _notesController;

  String? _categoryId;
  DateTime? _expiryDate;
  DateTime? _purchaseDate;
  bool _expiryMissing = false;
  bool _categoryMissing = false;
  bool _saving = false;
  bool _isListening = false;
  _VoiceField? _voiceField;
  String _lastVoiceText = '';
  String? _saveError;

  bool get _isEditing => widget.product != null;

  bool _isListeningTo(_VoiceField field) =>
      _isListening && _voiceField == field;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _batchController = TextEditingController(text: product?.batch ?? '');
    _quantityController = TextEditingController(
      text: product?.quantity?.toString() ?? '',
    );
    _notesController = TextEditingController(text: product?.notes ?? '');
    _categoryId = product?.categoryId;
    _expiryDate = product?.expiryDate;
    _purchaseDate = product?.purchaseDate;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(categoriesControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _speech.stop();
    _nameController.dispose();
    _batchController.dispose();
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _applyVoiceToField(_VoiceField field, String words) {
    if (field == _VoiceField.name) {
      _nameController.value = TextEditingValue(
        text: words,
        selection: TextSelection.collapsed(offset: words.length),
      );
      return;
    }

    final parsed = const ParseSpokenDate().parse(words);
    if (parsed != null) {
      setState(() {
        if (field == _VoiceField.expiryDate) {
          _expiryDate = parsed;
          _expiryMissing = false;
        } else {
          _purchaseDate = parsed;
        }
      });
    }
  }

  void _finishVoiceInput() {
    final field = _voiceField;
    final words = _lastVoiceText;
    setState(() {
      _isListening = false;
      _voiceField = null;
    });

    if (field == _VoiceField.expiryDate ||
        field == _VoiceField.purchaseDate) {
      final parsed = const ParseSpokenDate().parse(words);
      if (parsed != null) {
        setState(() {
          if (field == _VoiceField.expiryDate) {
            _expiryDate = parsed;
            _expiryMissing = false;
          } else {
            _purchaseDate = parsed;
          }
        });
      } else if (words.trim().isNotEmpty) {
        _showMessage(
          field == _VoiceField.expiryDate
              ? context.l10n.expiryVoiceInvalid
              : context.l10n.purchaseVoiceInvalid,
        );
      }
    }
  }

  Future<void> _toggleVoiceInput(_VoiceField field) async {
    if (_isListening) {
      final previousField = _voiceField;
      await _speech.stop();
      if (!mounted) return;
      _finishVoiceInput();
      if (previousField == field) return;
    }

    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;
          if (status == SpeechToText.doneStatus ||
              status == SpeechToText.notListeningStatus) {
            _finishVoiceInput();
          }
        },
        onError: (_) {
          if (!mounted) return;
          setState(() {
            _isListening = false;
            _voiceField = null;
          });
          _showMessage(context.l10n.voiceInputError);
        },
      );
      if (!mounted) return;
      if (!available) {
        _showMessage(context.l10n.voiceInputUnavailable);
        return;
      }

      final appLanguage = Localizations.localeOf(context).languageCode;
      final locales = await _speech.locales();
      String? localeId;
      for (final locale in locales) {
        if (locale.localeId
            .toLowerCase()
            .startsWith(appLanguage.toLowerCase())) {
          localeId = locale.localeId;
          break;
        }
      }
      if (!mounted) return;

      _lastVoiceText = '';
      setState(() {
        _isListening = true;
        _voiceField = field;
      });
      await _speech.listen(
        onResult: (result) {
          if (!mounted) return;
          _lastVoiceText = result.recognizedWords;
          _applyVoiceToField(field, result.recognizedWords);
        },
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
          localeId: localeId,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isListening = false;
        _voiceField = null;
      });
      _showMessage(context.l10n.voiceInputError);
    }
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _expiryDate = picked;
      _expiryMissing = false;
    });
  }

  Future<void> _pickPurchaseDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _purchaseDate = DateTime(picked.year, picked.month, picked.day);
    });
  }

  void _openCategories() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const CategoryPage()),
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    final expiryDate = _expiryDate;
    final categoryId = _categoryId;
    if (expiryDate == null || categoryId == null) {
      setState(() {
        _expiryMissing = expiryDate == null;
        _categoryMissing = categoryId == null;
      });
      return;
    }

    final existing = widget.product;
    final notes = _notesController.text.trim();
    final quantityText = _quantityController.text.trim();
    final product = Product(
      id: existing?.id,
      name: _nameController.text.trim(),
      batch: _batchController.text.trim(),
      categoryId: categoryId,
      expiryDate: DateTime(expiryDate.year, expiryDate.month, expiryDate.day),
      purchaseDate: _purchaseDate,
      quantity: quantityText.isEmpty ? null : int.parse(quantityText),
      notes: notes.isEmpty ? null : notes,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    final controller = ref.read(productsControllerProvider.notifier);
    setState(() {
      _saving = true;
      _saveError = null;
    });

    try {
      await controller.save(product);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final categories = ref.watch(categoriesControllerProvider).categories;
    final selectedCategoryExists =
        categories.any((category) => category.id == _categoryId);
    final selectedCategory = selectedCategoryExists
        ? categories.firstWhere((category) => category.id == _categoryId)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editProductTitle : l10n.addProductTitle),
        actions: const [LanguageToggle()],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          children: [
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.productNameLabel,
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: _saving
                      ? null
                      : () => _toggleVoiceInput(_VoiceField.name),
                  tooltip: l10n.voiceInputTooltip,
                  icon: Icon(
                    _isListeningTo(_VoiceField.name)
                        ? Icons.stop_circle_outlined
                        : Icons.mic_rounded,
                    color: _isListeningTo(_VoiceField.name)
                        ? colorScheme.error
                        : null,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.nameRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.s16),
            TextFormField(
              controller: _batchController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.batchLabel,
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.batchRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.s16),
            InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.categoryLabel,
                border: const OutlineInputBorder(),
                errorText: _categoryMissing ? l10n.categoryRequired : null,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCategoryExists ? _categoryId : null,
                  isExpanded: true,
                  hint: Text(l10n.selectCategory),
                  items: categories
                      .map(
                        (category) => DropdownMenuItem<String>(
                          value: category.id,
                          child: Row(
                            children: [
                              CategoryIconBadge(
                                iconKey: category.iconKey,
                                colorValue: category.colorValue,
                                size: AppSizes.categoryDropdownIcon,
                              ),
                              const SizedBox(width: AppSpacing.s10),
                              Expanded(
                                child: Text(
                                  categoryDisplayName(l10n, category),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (value) => setState(() {
                            _categoryId = value;
                            _categoryMissing = false;
                          }),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _saving ? null : _openCategories,
                icon: const Icon(Icons.category_rounded),
                label: Text(l10n.manageCategories),
              ),
            ),
            if (selectedCategory != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s4),
                child: Text(
                  l10n.categoryReminderSummary(
                    selectedCategory.reminderDays,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.s8),
            InkWell(
              onTap: _saving ? null : _pickExpiryDate,
              borderRadius: BorderRadius.circular(AppRadii.sm),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.expiryDateLabel,
                  border: const OutlineInputBorder(),
                  errorText: _expiryMissing ? l10n.expiryDateRequired : null,
                  suffixIcon: IconButton(
                    onPressed: _saving
                        ? null
                        : () => _toggleVoiceInput(_VoiceField.expiryDate),
                    tooltip: l10n.expiryVoiceTooltip,
                    icon: Icon(
                      _isListeningTo(_VoiceField.expiryDate)
                          ? Icons.stop_circle_outlined
                          : Icons.mic_rounded,
                      color: _isListeningTo(_VoiceField.expiryDate)
                          ? colorScheme.error
                          : null,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.event_rounded, color: colorScheme.primary),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Text(
                        _expiryDate == null
                            ? l10n.selectExpiryDate
                            : DateFormatter.formatDate(_expiryDate!),
                        style: _expiryDate == null
                            ? theme.textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              )
                            : theme.textTheme.bodyLarge,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down_rounded),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            InkWell(
              onTap: _saving ? null : _pickPurchaseDate,
              borderRadius: BorderRadius.circular(AppRadii.sm),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.purchaseDateLabel,
                  border: const OutlineInputBorder(),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_purchaseDate != null)
                        IconButton(
                          onPressed: _saving
                              ? null
                              : () => setState(() => _purchaseDate = null),
                          tooltip: l10n.clearDate,
                          icon: const Icon(Icons.clear_rounded),
                        ),
                      IconButton(
                        onPressed: _saving
                            ? null
                            : () => _toggleVoiceInput(_VoiceField.purchaseDate),
                        tooltip: l10n.purchaseVoiceTooltip,
                        icon: Icon(
                          _isListeningTo(_VoiceField.purchaseDate)
                              ? Icons.stop_circle_outlined
                              : Icons.mic_rounded,
                          color: _isListeningTo(_VoiceField.purchaseDate)
                              ? colorScheme.error
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.shopping_bag_outlined,
                        color: colorScheme.primary),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Text(
                        _purchaseDate == null
                            ? l10n.selectPurchaseDate
                            : l10n.purchasedOn(
                                DateFormatter.formatDate(_purchaseDate!),
                              ),
                        style: _purchaseDate == null
                            ? theme.textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              )
                            : theme.textTheme.bodyLarge,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down_rounded),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            TextFormField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.quantityLabel,
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return null;
                final quantity = int.tryParse(text);
                if (quantity == null || quantity < 0) {
                  return l10n.quantityInvalid;
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.s16),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.notesLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.s24),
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
              label: Text(_saving ? l10n.saving : l10n.saveProduct),
            ),
            if (_saveError != null) ...[
              const SizedBox(height: AppSpacing.s16),
              Text(
                _saveError!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
