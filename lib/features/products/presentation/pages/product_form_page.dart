import 'dart:io';

import 'package:ai_barcode_scanner/ai_barcode_scanner.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/widgets/responsive_content.dart';
import 'package:expirygo/core/theme/app_theme.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/services/product_photo_service.dart';
import 'package:expirygo/core/utils/date_format_controller.dart';
import 'package:expirygo/core/utils/date_formatter.dart';
import 'package:expirygo/core/widgets/language_toggle.dart';
import 'package:expirygo/features/categories/presentation/controllers/categories_controller.dart';
import 'package:expirygo/features/categories/presentation/pages/category_page.dart';
import 'package:expirygo/features/categories/presentation/utils/category_localization.dart';
import 'package:expirygo/features/categories/presentation/widgets/category_icon_badge.dart';
import 'package:expirygo/features/expiry/domain/usecases/parse_spoken_date.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';
import 'package:expirygo/features/products/presentation/controllers/products_controller.dart';

enum _VoiceField { name, expiryDate, manufactureDate, location }

class ProductFormPage extends ConsumerStatefulWidget {
  const ProductFormPage({super.key, this.product, this.template});

  final Product? product;
  final Product? template;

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
  late final TextEditingController _shelfLifeDaysController;
  late final TextEditingController _locationController;
  late final TextEditingController _barcodeController;

  String? _categoryId;
  int? _selectedMasterId;
  DateTime? _expiryDate;
  DateTime? _manufactureDate;
  bool _expiryMissing = false;
  bool _categoryMissing = false;
  bool _saving = false;
  bool _isListening = false;
  bool _photoBusy = false;
  String? _photoPath;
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
    final source = product ?? widget.template;
    _nameController = TextEditingController(text: source?.name ?? '');
    final initialBatch = product?.batch ?? widget.template?.batch ?? '';
    _batchController = TextEditingController(
      text: product == null && initialBatch.trim().isEmpty
          ? AppConstants.defaultBatch
          : initialBatch,
    );
    _quantityController = TextEditingController(
      text: source?.quantity?.toString() ?? '',
    );
    _locationController = TextEditingController(text: source?.location ?? '');
    _barcodeController = TextEditingController(text: source?.barcode ?? '');
    _notesController = TextEditingController(text: source?.notes ?? '');
    _categoryId = source?.categoryId;
    _expiryDate = product?.expiryDate;
    _manufactureDate = product?.manufactureDate;
    _photoPath = product?.photoPath ?? widget.template?.photoPath;
    _selectedMasterId = product == null ? widget.template?.productId : null;
    final existingManufacture = product?.manufactureDate;
    final existingExpiry = product?.expiryDate;
    var existingShelfDays = '';
    if (existingManufacture != null && existingExpiry != null) {
      final days = existingExpiry
          .difference(
            DateTime(
              existingManufacture.year,
              existingManufacture.month,
              existingManufacture.day,
            ),
          )
          .inDays;
      if (days > 0) existingShelfDays = '$days';
    }
    _shelfLifeDaysController = TextEditingController(text: existingShelfDays);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(categoriesControllerProvider.notifier).load();
      if (!_isEditing) {
        ref.read(productsControllerProvider.notifier).load();
      }
    });
  }

  @override
  void dispose() {
    _speech.stop();
    _nameController.dispose();
    _batchController.dispose();
    _quantityController.dispose();
    _notesController.dispose();
    _shelfLifeDaysController.dispose();
    _locationController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _applyVoiceToField(_VoiceField field, String words) {
    if (field == _VoiceField.name) {
      _nameController.value = TextEditingValue(
        text: words,
        selection: TextSelection.collapsed(offset: words.length),
      );
      return;
    }
    if (field == _VoiceField.location) {
      final location = words.trim();
      _locationController.value = TextEditingValue(
        text: location,
        selection: TextSelection.collapsed(offset: location.length),
      );
      return;
    }

    final parsed = const ParseSpokenDate().parse(words);
    if (parsed != null) {
      setState(() {
        if (field == _VoiceField.expiryDate) {
          _expiryDate = parsed;
          _expiryMissing = false;
          _shelfLifeDaysController.clear();
        } else {
          _manufactureDate = parsed;
        }
      });
      if (field == _VoiceField.manufactureDate) {
        _applyShelfLifeToExpiry();
      }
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
        field == _VoiceField.manufactureDate) {
      final parsed = const ParseSpokenDate().parse(words);
      if (parsed != null) {
        setState(() {
          if (field == _VoiceField.expiryDate) {
            _expiryDate = parsed;
            _expiryMissing = false;
            _shelfLifeDaysController.clear();
          } else {
            _manufactureDate = parsed;
          }
        });
        if (field == _VoiceField.manufactureDate) {
          _applyShelfLifeToExpiry();
        }
      } else if (words.trim().isNotEmpty) {
        _showMessage(
          field == _VoiceField.expiryDate
              ? context.l10n.expiryVoiceInvalid
              : context.l10n.manufactureVoiceInvalid,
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
        if (locale.localeId.toLowerCase().startsWith(
          appLanguage.toLowerCase(),
        )) {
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

  DateTime? _computedExpiryFromShelfLife() {
    final manufactureDate = _manufactureDate;
    final days = int.tryParse(_shelfLifeDaysController.text.trim());
    if (manufactureDate == null || days == null || days <= 0) return null;
    return DateTime(
      manufactureDate.year,
      manufactureDate.month,
      manufactureDate.day,
    ).add(Duration(days: days));
  }

  void _applyShelfLifeToExpiry() {
    final computed = _computedExpiryFromShelfLife();
    if (computed == null) return;
    setState(() {
      _expiryDate = computed;
      _expiryMissing = false;
    });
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
      _shelfLifeDaysController.clear();
    });
  }

  Future<void> _pickManufactureDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _manufactureDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _manufactureDate = DateTime(picked.year, picked.month, picked.day);
    });
    _applyShelfLifeToExpiry();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (_photoBusy || _saving) return;
    final l10n = context.l10n;
    final palette = AppTheme.tokensOf(context).palette;
    setState(() => _photoBusy = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 95,
      );
      if (picked == null || !mounted) return;

      final cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        maxWidth: 1080,
        maxHeight: 1080,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 72,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: l10n.photoCropTitle,
            toolbarColor: palette.splashStart,
            toolbarWidgetColor: AppColors.white,
            activeControlsWidgetColor: palette.primary,
            backgroundColor: palette.splashStart,
            statusBarLight: false,
            navBarLight: false,
            lockAspectRatio: false,
            freeStyleCropEnabled: true,
            cropStyle: CropStyle.rectangle,
          ),
          IOSUiSettings(
            title: l10n.photoCropTitle,
            aspectRatioLockEnabled: false,
            resetAspectRatioEnabled: true,
            aspectRatioPickerButtonHidden: true,
          ),
        ],
      );
      if (cropped == null || !mounted) return;
      setState(() => _photoPath = cropped.path);
    } catch (_) {
      if (mounted) _showMessage(context.l10n.photoError);
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  Future<void> _scanBarcode() async {
    if (_saving) return;
    final capture = await showAiBarcodeScanner(context);
    if (capture == null || !mounted) return;
    final code = (capture.firstRawValue ?? '').trim();
    if (code.isEmpty) {
      _showMessage(context.l10n.barcodeScanFailed);
      return;
    }
    setState(() {
      _barcodeController.text = code;
      _barcodeController.selection = TextSelection.collapsed(
        offset: code.length,
      );
    });
    final products = ref.read(productsControllerProvider).products;
    for (final product in products) {
      if (product.id == widget.product?.id) continue;
      if (product.barcode?.trim() == code) {
        if (mounted) {
          _showMessage(context.l10n.barcodeAlreadyUsed(product.name));
        }
        break;
      }
    }
  }

  Product? _currentMasterProduct() {
    final selectedId = _selectedMasterId;
    if (selectedId == null) return null;
    final products = ref.read(productsControllerProvider).products;
    for (final product in products) {
      if (product.productId == selectedId) return product;
    }
    final template = widget.template;
    if (template?.productId == selectedId) return template;
    return null;
  }

  Future<void> _openProductPicker(Map<int, Product> masters) async {
    final result = await showDialog<({int? productId})>(
      context: context,
      builder: (_) => _ProductMasterPickerDialog(
        masters: masters,
        selectedId: _selectedMasterId,
      ),
    );
    if (result == null || !mounted) return;
    _selectMasterProduct(result.productId, masters);
  }

  void _selectMasterProduct(int? productId, Map<int, Product> masters) {
    setState(() {
      _selectedMasterId = productId;
      if (productId == null) {
        _nameController.clear();
        _barcodeController.clear();
        _photoPath = null;
        _categoryId = null;
      } else {
        final master = masters[productId];
        if (master != null) {
          _nameController.text = master.name;
          _barcodeController.text = master.barcode ?? '';
          _categoryId = master.categoryId;
          _photoPath = master.photoPath;
          _categoryMissing = false;
        }
      }
    });
  }

  void _openCategories() {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => const CategoryPage()));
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
    final location = _locationController.text.trim();
    final barcode = _barcodeController.text.trim();
    final quantityText = _quantityController.text.trim();
    final template = widget.template;
    final inheritedMaster = !_isEditing && _selectedMasterId != null
        ? _currentMasterProduct()
        : null;
    final oldPhotoPath =
        existing?.photoPath ??
        inheritedMaster?.photoPath ??
        (template != null && _selectedMasterId == template.productId
            ? template.photoPath
            : null);
    final selectedPhotoPath = _photoPath;
    final controller = ref.read(productsControllerProvider.notifier);
    final photoService = ref.read(productPhotoServiceProvider);
    setState(() {
      _saving = true;
      _saveError = null;
    });

    String? newlyPersistedPhoto;
    try {
      String? finalPhotoPath;
      if (selectedPhotoPath == null) {
        finalPhotoPath = null;
      } else if (selectedPhotoPath == oldPhotoPath) {
        finalPhotoPath = oldPhotoPath;
      } else if (existing == null &&
          template != null &&
          selectedPhotoPath == template.photoPath) {
        finalPhotoPath = template.photoPath;
      } else {
        newlyPersistedPhoto = await photoService.persistPhoto(
          selectedPhotoPath,
        );
        finalPhotoPath = newlyPersistedPhoto;
      }

      final product = Product(
        id: existing?.id,
        productId: existing?.productId ?? _selectedMasterId,
        name: _nameController.text.trim(),
        batch: _batchController.text.trim(),
        categoryId: categoryId,
        expiryDate: DateTime(expiryDate.year, expiryDate.month, expiryDate.day),
        manufactureDate: _manufactureDate,
        quantity: quantityText.isEmpty ? null : int.parse(quantityText),
        location: location.isEmpty ? null : location,
        barcode: barcode.isEmpty ? null : barcode,
        photoPath: finalPhotoPath,
        notes: notes.isEmpty ? null : notes,
        notificationsEnabled:
            existing?.notificationsEnabled ??
            widget.template?.notificationsEnabled ??
            true,
        createdAt: existing?.createdAt ?? DateTime.now(),
      );

      await controller.save(product);
      if (oldPhotoPath != null && oldPhotoPath != finalPhotoPath) {
        await photoService.deletePhoto(oldPhotoPath);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (newlyPersistedPhoto != null) {
        await photoService.deletePhoto(newlyPersistedPhoto);
      }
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
    final dateFormat = ref.watch(dateFormatControllerProvider);
    final categories = ref.watch(categoriesControllerProvider).categories;
    final products = ref.watch(productsControllerProvider).products;
    final masterProducts = <int, Product>{};
    if (!_isEditing) {
      for (final product in products) {
        final productId = product.productId;
        if (productId != null && !masterProducts.containsKey(productId)) {
          masterProducts[productId] = product;
        }
      }
      final template = widget.template;
      if (template?.productId != null) {
        masterProducts.putIfAbsent(template!.productId!, () => template);
      }
    }
    final selectedMaster = _selectedMasterId == null
        ? null
        : masterProducts[_selectedMasterId];
    final inheriting = !_isEditing && selectedMaster != null;
    final selectedMasterLabel = selectedMaster == null
        ? l10n.newProductOption
        : (selectedMaster.barcode == null ||
                  selectedMaster.barcode!.trim().isEmpty
              ? selectedMaster.name
              : '${selectedMaster.name} • ${selectedMaster.barcode}');
    final selectedCategoryExists = categories.any(
      (category) => category.id == _categoryId,
    );
    final selectedCategory = selectedCategoryExists
        ? categories.firstWhere((category) => category.id == _categoryId)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editProductTitle : l10n.addProductTitle),
        actions: const [LanguageToggle()],
      ),
      body: SafeArea(
        top: false,
        child: ResponsiveContent(
          maxWidth: AppSizes.tabletFormWidth,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.s16),
              children: [
                if (!_isEditing) ...[
                  InkWell(
                    onTap: _saving
                        ? null
                        : () => _openProductPicker(masterProducts),
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                    child: InputDecorator(
                      decoration: InputDecoration(labelText: l10n.addAsLabel),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              selectedMasterLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down_rounded),
                        ],
                      ),
                    ),
                  ),
                  if (inheriting) ...[
                    const SizedBox(height: AppSpacing.s6),
                    Text(
                      l10n.inheritProductHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s16),
                ],
                Text(
                  l10n.photoLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                if (_photoPath != null) ...[
                  SizedBox(
                    width: double.infinity,
                    height: AppSizes.productPhotoHeight,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      child: Image.file(
                        File(_photoPath!),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: colorScheme.surfaceContainerHighest,
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                ],
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _saving || _photoBusy || inheriting
                          ? null
                          : () => _pickPhoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(l10n.photoGallery),
                    ),
                    OutlinedButton.icon(
                      onPressed: _saving || _photoBusy || inheriting
                          ? null
                          : () => _pickPhoto(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(l10n.photoCamera),
                    ),
                    if (_photoPath != null)
                      OutlinedButton.icon(
                        onPressed: _saving || _photoBusy || inheriting
                            ? null
                            : () => setState(() => _photoPath = null),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: Text(l10n.photoRemove),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                TextFormField(
                  controller: _nameController,
                  readOnly: inheriting,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.productNameLabel,
                    suffixIcon: IconButton(
                      onPressed: _saving || inheriting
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
                  decoration: InputDecoration(labelText: l10n.batchLabel),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.batchRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.s16),
                TextFormField(
                  controller: _barcodeController,
                  readOnly: inheriting,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.barcodeLabel,
                    prefixIcon: const Icon(Icons.qr_code_2_rounded),
                    suffixIcon: IconButton(
                      onPressed: _saving || inheriting ? null : _scanBarcode,
                      tooltip: l10n.scanBarcode,
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.categoryLabel,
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
                      onChanged: _saving || inheriting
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
                    onPressed: _saving || inheriting ? null : _openCategories,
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
                  onTap: _saving ? null : _pickManufactureDate,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l10n.manufactureDateLabel,
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_manufactureDate != null)
                            IconButton(
                              onPressed: _saving
                                  ? null
                                  : () => setState(() {
                                      _manufactureDate = null;
                                      _shelfLifeDaysController.clear();
                                    }),
                              tooltip: l10n.clearDate,
                              icon: const Icon(Icons.clear_rounded),
                            ),
                          IconButton(
                            onPressed: _saving
                                ? null
                                : () => _toggleVoiceInput(
                                    _VoiceField.manufactureDate,
                                  ),
                            tooltip: l10n.manufactureVoiceTooltip,
                            icon: Icon(
                              _isListeningTo(_VoiceField.manufactureDate)
                                  ? Icons.stop_circle_outlined
                                  : Icons.mic_rounded,
                              color: _isListeningTo(_VoiceField.manufactureDate)
                                  ? colorScheme.error
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.factory_outlined,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: Text(
                            _manufactureDate == null
                                ? l10n.selectManufactureDate
                                : l10n.manufacturedOn(
                                    DateFormatter.formatDate(
                                      _manufactureDate!,
                                      dateFormat,
                                      Localizations.localeOf(context)
                                          .languageCode,
                                    ),
                                  ),
                            style: _manufactureDate == null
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
                  controller: _shelfLifeDaysController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => _applyShelfLifeToExpiry(),
                  decoration: InputDecoration(
                    labelText: l10n.shelfLifeLabel,
                    helperText: l10n.shelfLifeHint,
                    helperMaxLines: 2,
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) return null;
                    final days = int.tryParse(text);
                    if (days == null || days <= 0) {
                      return l10n.shelfLifeInvalid;
                    }
                    if (_manufactureDate == null) {
                      return l10n.shelfLifeNeedsManufacture;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.s16),
                InkWell(
                  onTap: _saving ? null : _pickExpiryDate,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l10n.expiryDateLabel,
                      errorText: _expiryMissing
                          ? l10n.expiryDateRequired
                          : null,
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
                                : DateFormatter.formatDate(
                                    _expiryDate!,
                                    dateFormat,
                                    Localizations.localeOf(context)
                                        .languageCode,
                                  ),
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
                TextFormField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: l10n.quantityLabel),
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
                  controller: _locationController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.locationLabel,
                    hintText: l10n.locationHint,
                    prefixIcon: const Icon(Icons.location_on_outlined),
                    suffixIcon: IconButton(
                      onPressed: _saving
                          ? null
                          : () => _toggleVoiceInput(_VoiceField.location),
                      tooltip: l10n.voiceInputTooltip,
                      icon: Icon(
                        _isListeningTo(_VoiceField.location)
                            ? Icons.stop_circle_outlined
                            : Icons.mic_rounded,
                        color: _isListeningTo(_VoiceField.location)
                            ? colorScheme.error
                            : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: l10n.notesLabel),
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
        ),
      ),
    );
  }
}

class _ProductMasterPickerDialog extends StatefulWidget {
  const _ProductMasterPickerDialog({
    required this.masters,
    required this.selectedId,
  });

  final Map<int, Product> masters;
  final int? selectedId;

  @override
  State<_ProductMasterPickerDialog> createState() =>
      _ProductMasterPickerDialogState();
}

class _ProductMasterPickerDialogState
    extends State<_ProductMasterPickerDialog> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = _query.trim().toLowerCase();
    final entries = widget.masters.entries.toList()
      ..sort(
        (a, b) =>
            a.value.name.toLowerCase().compareTo(b.value.name.toLowerCase()),
      );
    final filtered = query.isEmpty
        ? entries
        : entries
              .where(
                (entry) =>
                    entry.value.name.toLowerCase().contains(query) ||
                    (entry.value.barcode?.toLowerCase().contains(query) ??
                        false),
              )
              .toList();

    return AlertDialog(
      title: Text(l10n.selectProductTitle),
      content: SizedBox(
        width: double.maxFinite,
        height: AppSizes.productPickerDialogHeight,
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: l10n.searchProductHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.clear_rounded),
                      ),
                isDense: true,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: const Icon(Icons.add_circle_outline_rounded),
              title: Text(l10n.newProductOption),
              trailing: widget.selectedId == null
                  ? const Icon(Icons.check_circle_rounded)
                  : null,
              onTap: () => Navigator.of(context).pop((productId: null)),
            ),
            const Divider(height: 1),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        l10n.noMatchingProducts,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final entry = filtered[index];
                        final product = entry.value;
                        final photo = product.photoPath;
                        final hasPhoto =
                            photo != null && photo.trim().isNotEmpty;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          leading: hasPhoto
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.sm,
                                  ),
                                  child: Image.file(
                                    File(photo),
                                    width: AppSizes.categoryStatBadge,
                                    height: AppSizes.categoryStatBadge,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        const Icon(Icons.inventory_2_outlined),
                                  ),
                                )
                              : const Icon(Icons.inventory_2_outlined),
                          title: Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle:
                              product.barcode == null ||
                                  product.barcode!.trim().isEmpty
                              ? null
                              : Text(product.barcode!),
                          trailing: widget.selectedId == entry.key
                              ? const Icon(Icons.check_circle_rounded)
                              : null,
                          onTap: () =>
                              Navigator.of(context).pop((productId: entry.key)),
                        );
                      },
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
      ],
    );
  }
}
