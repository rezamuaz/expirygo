import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';
import 'package:expirygo/features/products/presentation/controllers/products_controller.dart';
import 'package:expirygo/features/shopping/domain/entities/shopping_item.dart';
import 'package:expirygo/features/shopping/presentation/controllers/shopping_controller.dart';

class ShoppingPage extends ConsumerStatefulWidget {
  const ShoppingPage({super.key});

  @override
  ConsumerState<ShoppingPage> createState() => _ShoppingPageState();
}

class _ShoppingPageState extends ConsumerState<ShoppingPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(shoppingControllerProvider.notifier).load();
      ref.read(productsControllerProvider.notifier).load();
    });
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

  Future<void> _restockItem(ShoppingItem item, Product product) async {
    final amount = await showDialog<int>(
      context: context,
      builder: (_) => _ShoppingRestockDialog(
        productName: product.name,
        initialAmount: item.quantity ?? 1,
      ),
    );
    if (amount == null || amount <= 0 || !mounted) return;
    await ref.read(productsControllerProvider.notifier).restock(product, amount);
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
      final qty = item.quantity == null ? '' : ' x${item.quantity}';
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
                              if (item.quantity != null) 'x${item.quantity}',
                              if (linkedProduct != null)
                                l10n.shoppingLinkedProduct,
                            ];
                            return Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                leading: Checkbox(
                                  value: item.isChecked,
                                  onChanged: (value) {
                                    if (item.id != null && value != null) {
                                      controller.toggle(item.id!, value);
                                    }
                                  },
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
                                    if (linkedProduct != null)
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
    );
  }
}

class _AddShoppingItemDialog extends StatefulWidget {
  const _AddShoppingItemDialog();

  @override
  State<_AddShoppingItemDialog> createState() =>
      _AddShoppingItemDialogState();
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
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          TextField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.quantityLabel,
              border: const OutlineInputBorder(),
            ),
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

class _ShoppingRestockDialog extends StatefulWidget {
  const _ShoppingRestockDialog({
    required this.productName,
    required this.initialAmount,
  });

  final String productName;
  final int initialAmount;

  @override
  State<_ShoppingRestockDialog> createState() =>
      _ShoppingRestockDialogState();
}

class _ShoppingRestockDialogState extends State<_ShoppingRestockDialog> {
  late final TextEditingController _amountController;
  String? _error;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: '${widget.initialAmount}',
    );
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
