import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/core/utils/date_formatter.dart';
import 'package:expirygo/features/expiry/domain/entities/expiry_status.dart';
import 'package:expirygo/features/notifications/data/repositories/sqlite_notification_repository.dart';
import 'package:expirygo/features/notifications/data/services/os_notification_service.dart';
import 'package:expirygo/features/notifications/domain/entities/notification_item.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';

class NotificationsState {
  const NotificationsState({
    this.notifications = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<NotificationItem> notifications;
  final bool isLoading;
  final String? errorMessage;

  int get unreadCount =>
      notifications.where((notification) => !notification.isRead).length;
}

final notificationsControllerProvider =
    NotifierProvider<NotificationsController, NotificationsState>(
  NotificationsController.new,
);

class NotificationsController extends Notifier<NotificationsState> {
  @override
  NotificationsState build() => const NotificationsState();

  Future<void> load() async {
    state = NotificationsState(
      notifications: state.notifications,
      isLoading: true,
    );
    try {
      final notifications =
          await ref.read(notificationRepositoryProvider).getAll();
      state = NotificationsState(notifications: notifications);
    } catch (error) {
      state = NotificationsState(
        notifications: state.notifications,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> syncFromProducts({
    required List<Product> products,
    required ExpiryStatus Function(Product product) statusFor,
  }) async {
    final items = <NotificationItem>[];
    for (final product in products) {
      if (!product.notificationsEnabled) continue;
      final productId = product.id;
      if (productId == null) continue;

      final status = statusFor(product);
      if (status != ExpiryStatus.expiringSoon &&
          status != ExpiryStatus.expired) {
        continue;
      }

      items.add(
        NotificationItem(
          productId: productId,
          type: status == ExpiryStatus.expired
              ? NotificationType.expired
              : NotificationType.expiringSoon,
          productName: product.name,
          productBatch: product.batch,
          expiryDate: product.expiryDate,
          isRead: false,
          createdAt: DateTime.now(),
        ),
      );
    }

    await ref.read(notificationRepositoryProvider).syncNotifications(items);
    await load();
  }

  Future<void> markAllAsRead() async {
    await ref.read(notificationRepositoryProvider).markAllAsRead();
    await load();
  }

  Future<void> syncOsNotifications({
    required List<Product> products,
    required ExpiryStatus Function(Product product) statusFor,
    required int Function(Product product) warningDaysFor,
    int? Function(Product product)? secondaryWarningDaysFor,
    required String languageCode,
    DateFormatStyle dateFormat = DateFormatStyle.dmy,
  }) async {
    try {
      await ref.read(osNotificationServiceProvider).scheduleForProducts(
            products: products,
            statusFor: statusFor,
            warningDaysFor: warningDaysFor,
            secondaryWarningDaysFor: secondaryWarningDaysFor,
            languageCode: languageCode,
            dateFormat: dateFormat,
          );
    } catch (_) {}
  }
}
