import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expirygo/features/activity/domain/entities/activity_entry.dart';
import 'package:expirygo/features/activity/presentation/controllers/activity_controller.dart';
import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/widgets/responsive_content.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/utils/date_format_controller.dart';
import 'package:expirygo/core/utils/date_formatter.dart';

class ActivityHistoryPage extends ConsumerStatefulWidget {
  const ActivityHistoryPage({super.key});

  @override
  ConsumerState<ActivityHistoryPage> createState() =>
      _ActivityHistoryPageState();
}

class _ActivityHistoryPageState extends ConsumerState<ActivityHistoryPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(activityControllerProvider.notifier).load();
    });
  }

  Future<void> _clearHistory() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.clearHistory),
        content: Text(l10n.clearHistoryConfirm),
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
    if (confirmed != true || !mounted) return;
    await ref.read(activityControllerProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final state = ref.watch(activityControllerProvider);
    final dateFormat = ref.watch(dateFormatControllerProvider);

    IconData iconFor(ActivityType type) {
      return switch (type) {
        ActivityType.added => Icons.add_circle_outline_rounded,
        ActivityType.updated => Icons.edit_outlined,
        ActivityType.deleted => Icons.delete_outline_rounded,
        ActivityType.used => Icons.remove_circle_outline_rounded,
        ActivityType.restocked => Icons.add_shopping_cart_rounded,
        ActivityType.imported => Icons.file_upload_outlined,
      };
    }

    String labelFor(ActivityType type) {
      return switch (type) {
        ActivityType.added => l10n.activityAdded,
        ActivityType.updated => l10n.activityUpdated,
        ActivityType.deleted => l10n.activityDeleted,
        ActivityType.used => l10n.activityUsed,
        ActivityType.restocked => l10n.activityRestocked,
        ActivityType.imported => l10n.activityImported,
      };
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.historyTitle),
        actions: [
          if (state.entries.isNotEmpty)
            IconButton(
              onPressed: _clearHistory,
              tooltip: l10n.clearHistory,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: ResponsiveContent(
        maxWidth: AppSizes.tabletFormWidth,
        child: state.isLoading && state.entries.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : state.entries.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: AppSizes.emptyStateIcon,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      Text(
                        l10n.historyEmptyTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        l10n.historyEmptySubtitle,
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
                padding: const EdgeInsets.all(AppSpacing.s16),
                itemCount: state.entries.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.s10),
                itemBuilder: (context, index) {
                  final entry = state.entries[index];
                  final qty = entry.quantityChange;
                  return Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      leading: Icon(
                        iconFor(entry.type),
                        color: colorScheme.primary,
                      ),
                      title: Text(
                        entry.productName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        [
                          labelFor(entry.type),
                          if (qty != 0) qty > 0 ? '+$qty' : '$qty',
                          DateFormatter.formatDateTime(
                            entry.createdAt,
                            dateFormat,
                            Localizations.localeOf(context).languageCode,
                          ),
                        ].join(' • '),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
