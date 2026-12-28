import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/widgets/responsive_content.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/utils/date_format_controller.dart';
import 'package:expirygo/core/utils/date_formatter.dart';
import 'package:expirygo/features/notifications/domain/entities/notification_item.dart';
import 'package:expirygo/features/notifications/presentation/controllers/notifications_controller.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(notificationsControllerProvider.notifier).markAllAsRead();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final state = ref.watch(notificationsControllerProvider);
    final dateFormat = ref.watch(dateFormatControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationsTitle)),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: AppSizes.tabletFormWidth,
          child: Builder(
            builder: (context) {
              if (state.isLoading && state.notifications.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.notifications.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          size: AppSizes.emptyStateIcon,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(height: AppSpacing.s16),
                        Text(
                          l10n.noNotificationsTitle,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        Text(
                          l10n.noNotificationsSubtitle,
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
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s8,
                  AppSpacing.s16,
                  AppSpacing.s24,
                ),
                itemCount: state.notifications.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.s10),
                itemBuilder: (context, index) {
                  final notification = state.notifications[index];
                  final expired = notification.type == NotificationType.expired;
                  final date = DateFormatter.formatDate(
                    notification.expiryDate,
                    dateFormat,
                    Localizations.localeOf(context).languageCode,
                  );
                  final title = expired
                      ? l10n.notificationExpiredTitle
                      : l10n.notificationExpiringTitle;
                  final body = expired
                      ? l10n.notificationExpiredBody(
                          notification.productName,
                          notification.productBatch,
                          date,
                        )
                      : l10n.notificationExpiringBody(
                          notification.productName,
                          notification.productBatch,
                          date,
                        );

                  return Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      leading: Icon(
                        expired
                            ? Icons.warning_amber_rounded
                            : Icons.schedule_rounded,
                        color: expired
                            ? colorScheme.error
                            : colorScheme.tertiary,
                      ),
                      title: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(body),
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
