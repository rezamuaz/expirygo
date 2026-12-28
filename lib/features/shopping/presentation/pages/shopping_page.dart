import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/widgets/responsive_content.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/utils/date_format_controller.dart';
import 'package:expirygo/core/utils/date_formatter.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';
import 'package:expirygo/features/products/presentation/controllers/products_controller.dart';
import 'package:expirygo/features/products/presentation/pages/product_form_page.dart';
import 'package:expirygo/features/export/presentation/controllers/export_controller.dart';
import 'package:expirygo/features/shopping/domain/entities/shopping_item.dart';
import 'package:expirygo/features/shopping/domain/usecases/parse_spoken_shopping_item.dart';
import 'package:expirygo/features/shopping/presentation/controllers/shopping_controller.dart';

enum _RestockDecision { sameItem, newBatch }

class _BatchChoice {
  const _BatchChoice.existing(this.product) : isNewBatch = false;

  const _BatchChoice.newBatch() : product = null, isNewBatch = true;

  final Product? product;
  final bool isNewBatch;
}

class ShoppingPage extends ConsumerStatefulWidget {
  const ShoppingPage({super.key});

  @override
  ConsumerState<ShoppingPage> createState() => _ShoppingPageState();
}

class _ShoppingPageState extends ConsumerState<ShoppingPage> {
  final _speech = SpeechToText();
  bool _isListening = false;
  bool _voiceHandling = false;
  String _lastSpokenText = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(shoppingControllerProvider.notifier).load();
      ref.read(productsControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleVoiceInput() async {
    if (_isListening) {
      await _speech.stop();
      if (!mounted) return;
      await _finishVoiceInput();
      return;
    }
    final l10n = context.l10n;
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
          setState(() => _isListening = false);
          _showSnack(l10n.voiceInputError);
        },
      );
      if (!mounted) return;
      if (!available) {
        _showSnack(l10n.voiceInputUnavailable);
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

      _lastSpokenText = '';
      _voiceHandling = false;
      setState(() => _isListening = true);
      await _speech.listen(
        onResult: (result) {
          if (!mounted) return;
          _lastSpokenText = result.recognizedWords;
        },
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenFor: const Duration(seconds: 20),
          pauseFor: const Duration(seconds: 3),
          localeId: localeId,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isListening = false);
      _showSnack(l10n.voiceInputError);
    }
  }

  Future<void> _finishVoiceInput() async {
    if (_voiceHandling) return;
    _voiceHandling = true;
    final spoken = _lastSpokenText;
    _lastSpokenText = '';
    if (mounted) setState(() => _isListening = false);
    if (spoken.trim().isEmpty) {
      _voiceHandling = false;
      return;
    }
    final parsed = const ParseSpokenShoppingItem().parse(spoken);
    if (parsed == null) {
      if (mounted) _showSnack(context.l10n.voiceShoppingItemInvalid);
      _voiceHandling = false;
      return;
    }
    await ref
        .read(shoppingControllerProvider.notifier)
        .addItem(parsed.name, quantity: parsed.quantity, unit: parsed.unit);
    if (mounted) {
      _showSnack(context.l10n.shoppingItemAddedMessage(parsed.name));
    }
    _voiceHandling = false;
  }

  Future<void> _addItem() async {
    final result = await showDialog<({String name, int? quantity})>(
      context: context,
      builder: (_) => const _AddShoppingItemDialog(),
    );
    if (result == null || !mounted) return;
    await ref
        .read(shoppingControllerProvider.notifier)
        .addItem(result.name, quantity: result.quantity);
  }

  Future<void> _addLowStock() async {
    final products = ref.read(productsControllerProvider).products;
    final added = await ref
        .read(shoppingControllerProvider.notifier)
        .addOutOfStockProducts(products);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.lowStockAddedMessage(added))),
    );
  }

  Product? _productForItem(List<Product> products, int? productId) {
    if (productId == null) return null;
    for (final product in products) {
      if (product.id == productId) return product;
    }
    return null;
  }

  List<Product> _batchesFor(Product product) {
    final products = ref.read(productsControllerProvider).products;
    final masterId = product.productId;
    if (masterId == null) return [product];
    final batches = products
        .where((item) => item.productId == masterId || item.id == product.id)
        .toList();
    if (!batches.any((item) => item.id == product.id)) {
      batches.insert(0, product);
    }
    return batches;
  }

  Future<void> _markItemChecked(ShoppingItem item) async {
    final itemId = item.id;
    if (itemId != null && !item.isChecked) {
      await ref.read(shoppingControllerProvider.notifier).toggle(itemId, true);
    }
  }

  Future<bool> _openNewBatchForm(Product product, int amount) async {
    final template = Product(
      productId: product.productId,
      name: product.name,
      batch: '',
      categoryId: product.categoryId,
      expiryDate: product.expiryDate,
      manufactureDate: product.manufactureDate,
      quantity: amount,
      location: product.location,
      barcode: product.barcode,
      photoPath: product.photoPath,
      notes: product.notes,
      notificationsEnabled: product.notificationsEnabled,
      createdAt: DateTime.now(),
    );
    final saved = await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ProductFormPage(template: template),
      ),
    );
    return saved == true;
  }

  Future<_BatchChoice?> _selectBatchForRestock(Product product, int amount) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dateFormat = ref.read(dateFormatControllerProvider);
    final localeCode = Localizations.localeOf(context).languageCode;
    final batches = _batchesFor(product);
    return showDialog<_BatchChoice>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.restockSelectBatchTitle),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s24,
              0,
              AppSpacing.s24,
              AppSpacing.s8,
            ),
            child: Text(
              l10n.restockSelectBatchMessage(product.name),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          ...batches.map((batch) {
            final expiry = DateFormatter.formatDate(
              batch.expiryDate,
              dateFormat,
              localeCode,
            );
            final batchLabel = batch.batch.trim().isEmpty
                ? l10n.batchLabel
                : l10n.batchValue(batch.batch);
            final qtyText = batch.quantity == null
                ? ''
                : ' • ${l10n.qtyShort} ${batch.quantity}';
            return SimpleDialogOption(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_BatchChoice.existing(batch)),
              child: Row(
                children: [
                  Icon(
                    batch.id == product.id
                        ? Icons.inventory_2_rounded
                        : Icons.inventory_2_outlined,
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          batchLabel,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          '${l10n.expShort}: $expiry$qtyText',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          SimpleDialogOption(
            onPressed: () =>
                Navigator.of(dialogContext).pop(const _BatchChoice.newBatch()),
            child: Row(
              children: [
                const Icon(Icons.add_box_outlined),
                const SizedBox(width: AppSpacing.s12),
                Expanded(child: Text(l10n.restockNewBatchOption)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _approveRestock(ShoppingItem item, Product product) async {
    final l10n = context.l10n;
    final amount = item.quantity ?? 1;
    final decision = await showDialog<_RestockDecision>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.approveRestockTitle),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s24,
              0,
              AppSpacing.s24,
              AppSpacing.s8,
            ),
            child: Text(
              l10n.approveRestockMessage(product.name, amount),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          SimpleDialogOption(
            onPressed: () =>
                Navigator.of(context).pop(_RestockDecision.sameItem),
            child: Row(
              children: [
                const Icon(Icons.inventory_2_outlined),
                const SizedBox(width: AppSpacing.s12),
                Expanded(child: Text(l10n.restockSameItem)),
              ],
            ),
          ),
          SimpleDialogOption(
            onPressed: () =>
                Navigator.of(context).pop(_RestockDecision.newBatch),
            child: Row(
              children: [
                const Icon(Icons.add_box_outlined),
                const SizedBox(width: AppSpacing.s12),
                Expanded(child: Text(l10n.restockNewBatch)),
              ],
            ),
          ),
        ],
      ),
    );
    if (decision == null || !mounted) return;

    if (decision == _RestockDecision.sameItem) {
      final choice = await _selectBatchForRestock(product, amount);
      if (choice == null || !mounted) return;
      if (choice.isNewBatch) {
        final saved = await _openNewBatchForm(product, amount);
        if (saved && mounted) {
          await _markItemChecked(item);
        }
        return;
      }
      final target = choice.product!;
      await ref
          .read(productsControllerProvider.notifier)
          .restock(target, amount);
      await _markItemChecked(item);
      if (mounted) {
        _showSnack(context.l10n.productRestockedMessage(target.name));
      }
      return;
    }

    final saved = await _openNewBatchForm(product, amount);
    if (saved && mounted) {
      await _markItemChecked(item);
    }
  }

  Future<void> _restockItem(ShoppingItem item, Product product) async {
    final amount = await showDialog<int>(
      context: context,
      builder: (_) => _ShoppingRestockDialog(
        productName: product.name,
        initialAmount: item.quantity ?? 1,
      ),
    );
    if (amount == null || amount <= 0 || !mounted) return;
    await ref
        .read(productsControllerProvider.notifier)
        .restock(product, amount);
    final itemId = item.id;
    if (itemId != null && !item.isChecked) {
      await ref.read(shoppingControllerProvider.notifier).toggle(itemId, true);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.productRestockedMessage(product.name)),
      ),
    );
  }

  Future<void> _exportUncheckedToExcel() async {
    if (ref.read(exportControllerProvider).isLoading) return;
    final unchecked = ref
        .read(shoppingControllerProvider)
        .items
        .where((item) => !item.isChecked)
        .toList();
    if (unchecked.isEmpty) {
      _showSnack(context.l10n.shoppingListEmptyExport);
      return;
    }
    await ref
        .read(exportControllerProvider.notifier)
        .exportShoppingList(items: unchecked);
    if (!mounted) return;
    final state = ref.read(exportControllerProvider);
    final result = state.result;
    if (result?.filePath != null) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(result!.filePath!)],
          subject: result.fileName,
          text: result.fileName,
        ),
      );
    } else if (state.errorMessage != null) {
      _showSnack(state.errorMessage!);
    }
  }

  Future<void> _shareList() async {
    final items = ref.read(shoppingControllerProvider).items;
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.shoppingListEmptyShare)),
      );
      return;
    }
    final buffer = StringBuffer('${context.l10n.shoppingListShareTitle}\n');
    for (final item in items) {
      final checked = item.isChecked ? '[x]' : '[ ]';
      final qty = item.quantity == null
          ? ''
          : item.unit == null
          ? ' x${item.quantity}'
          : ' ${item.quantity} ${item.unit}';
      buffer.writeln('- $checked ${item.name}$qty');
    }
    await SharePlus.instance.share(
      ShareParams(
        text: buffer.toString(),
        subject: context.l10n.shoppingListShareTitle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final state = ref.watch(shoppingControllerProvider);
    final controller = ref.read(shoppingControllerProvider.notifier);
    final products = ref.watch(productsControllerProvider).products;
    final hasLowStock = products.any(
      (product) => product.quantity != null && product.quantity! <= 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.shoppingTitle),
        actions: [
          IconButton(
            onPressed: _toggleVoiceInput,
            tooltip: l10n.voiceAddShoppingItem,
            icon: Icon(
              _isListening ? Icons.stop_circle_outlined : Icons.mic_rounded,
              color: _isListening ? colorScheme.error : null,
            ),
          ),
          IconButton(
            onPressed: _exportUncheckedToExcel,
            tooltip: l10n.exportShoppingExcelTitle,
            icon: const Icon(Icons.file_download_outlined),
          ),
          IconButton(
            onPressed: _shareList,
            tooltip: l10n.shareShoppingList,
            icon: const Icon(Icons.share_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addItem,
        icon: const Icon(Icons.add),
        label: Text(l10n.addShoppingItem),
      ),
      body: SafeArea(
        child: ResponsiveContent(
          child: Column(
            children: [
              if (hasLowStock)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    AppSpacing.s8,
                    AppSpacing.s16,
                    AppSpacing.s4,
                  ),
                  child: OutlinedButton.icon(
                    onPressed: _addLowStock,
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: Text(l10n.addLowStockButton),
                  ),
                ),
              Expanded(
                child: state.isLoading && state.items.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : state.items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.s24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.shopping_cart_outlined,
                                size: AppSizes.emptyStateIcon,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(height: AppSpacing.s16),
                              Text(
                                l10n.shoppingEmptyTitle,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s8),
                              Text(
                                l10n.shoppingEmptySubtitle,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s16,
                          AppSpacing.s8,
                          AppSpacing.s16,
                          AppSpacing.listBottom,
                        ),
                        itemCount: state.items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.s10),
                        itemBuilder: (context, index) {
                          final item = state.items[index];
                          final linkedProduct = _productForItem(
                            products,
                            item.productId,
                          );
                          final subtitleParts = <String>[
                            if (item.quantity != null)
                              item.unit == null
                                  ? 'x${item.quantity}'
                                  : '${item.quantity} ${item.unit}',
                            if (item.isRestock)
                              l10n.restockRequestLabel
                            else if (linkedProduct != null)
                              l10n.shoppingLinkedProduct,
                          ];
                          return Card(
                            margin: EdgeInsets.zero,
                            child: ListTile(
                              leading: Tooltip(
                                message: item.isChecked
                                    ? l10n.markedPurchased
                                    : l10n.markPurchased,
                                child: Checkbox(
                                  value: item.isChecked,
                                  onChanged: (value) {
                                    if (item.id != null && value != null) {
                                      controller.toggle(item.id!, value);
                                    }
                                  },
                                ),
                              ),
                              title: Text(
                                item.name,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  decoration: item.isChecked
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: subtitleParts.isEmpty
                                  ? null
                                  : Text(subtitleParts.join(' • ')),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (linkedProduct != null && item.isRestock)
                                    IconButton(
                                      onPressed: () =>
                                          _approveRestock(item, linkedProduct),
                                      tooltip: l10n.approveRestockTitle,
                                      icon: const Icon(
                                        Icons.check_circle_outline_rounded,
                                      ),
                                    )
                                  else if (linkedProduct != null)
                                    IconButton(
                                      onPressed: () =>
                                          _restockItem(item, linkedProduct),
                                      tooltip: l10n.restockTitle,
                                      icon: const Icon(
                                        Icons.inventory_2_outlined,
                                      ),
                                    ),
                                  IconButton(
                                    onPressed: item.id == null
                                        ? null
                                        : () => controller.delete(item.id!),
                                    tooltip: l10n.delete,
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddShoppingItemDialog extends StatefulWidget {
  const _AddShoppingItemDialog();

  @override
  State<_AddShoppingItemDialog> createState() => _AddShoppingItemDialogState();
}

class _AddShoppingItemDialogState extends State<_AddShoppingItemDialog> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = context.l10n.shoppingItemNameRequired);
      return;
    }
    final qtyText = _quantityController.text.trim();
    final quantity = qtyText.isEmpty ? null : int.tryParse(qtyText);
    Navigator.of(context).pop((name: name, quantity: quantity));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.addShoppingItem),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.shoppingItemNameLabel,
              errorText: _error,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          TextField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.quantityLabel),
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

class _ShoppingRestockDialog extends StatefulWidget {
  const _ShoppingRestockDialog({
    required this.productName,
    required this.initialAmount,
  });

  final String productName;
  final int initialAmount;

  @override
  State<_ShoppingRestockDialog> createState() => _ShoppingRestockDialogState();
}

class _ShoppingRestockDialogState extends State<_ShoppingRestockDialog> {
  late final TextEditingController _amountController;
  String? _error;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: '${widget.initialAmount}');
  }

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
