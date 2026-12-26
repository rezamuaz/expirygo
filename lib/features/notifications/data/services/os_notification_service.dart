import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/utils/date_formatter.dart';
import 'package:expirygo/features/expiry/domain/entities/expiry_status.dart';
import 'package:expirygo/features/notifications/domain/entities/notification_item.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';

final osNotificationServiceProvider = Provider<OsNotificationService>(
  (_) => OsNotificationService(FlutterLocalNotificationsPlugin()),
);

class OsNotificationService {
  OsNotificationService(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> _initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } catch (_) {}

    const androidSettings = AndroidInitializationSettings('ic_stat_expirygo');
    const darwinSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );
    await _plugin.initialize(settings: settings);

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    _initialized = true;
  }

  Future<void> scheduleForProducts({
    required List<Product> products,
    required ExpiryStatus Function(Product product) statusFor,
    required int Function(Product product) warningDaysFor,
    int? Function(Product product)? secondaryWarningDaysFor,
    required String languageCode,
    DateFormatStyle dateFormat = DateFormatStyle.dmy,
  }) async {
    await _initialize();
    await _plugin.cancelAllPendingNotifications();

    final now = tz.TZDateTime.now(tz.local);
    final indonesian = languageCode == 'id';

    for (final product in products) {
      if (!product.notificationsEnabled) continue;
      final productId = product.id;
      if (productId == null) continue;

      final status = statusFor(product);
      if (status == ExpiryStatus.safe) continue;

      final expiryDay = tz.TZDateTime(
        tz.local,
        product.expiryDate.year,
        product.expiryDate.month,
        product.expiryDate.day,
      );
      final dateText = DateFormatter.formatDate(
        product.expiryDate,
        dateFormat,
      );

      Future<void> schedule({
        required int id,
        required NotificationType type,
        required tz.TZDateTime scheduledDate,
      }) async {
        final title = type == NotificationType.expired
            ? (indonesian ? 'Kedaluwarsa' : 'Expired')
            : (indonesian ? 'Segera kedaluwarsa' : 'Expiring soon');
        final body = type == NotificationType.expired
            ? (indonesian
                ? '${product.name} (batch ${product.batch}) telah kedaluwarsa pada $dateText.'
                : '${product.name} (batch ${product.batch}) expired on $dateText.')
            : (indonesian
                ? '${product.name} (batch ${product.batch}) kedaluwarsa pada $dateText.'
                : '${product.name} (batch ${product.batch}) expires on $dateText.');

        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              ConstantKeys.notificationChannelId,
              ConstantKeys.notificationChannelName,
              channelDescription:
                  ConstantKeys.notificationChannelDescription,
              icon: 'ic_stat_expirygo',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
            macOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }

      if (status == ExpiryStatus.expiringSoon) {
        final warningDays = warningDaysFor(product);
        tz.TZDateTime? scheduledDate =
            expiryDay.subtract(Duration(days: warningDays)).add(
          const Duration(hours: 9),
        );
        if (!scheduledDate.isAfter(now)) {
          final expiryMorning = expiryDay.add(const Duration(hours: 9));
          scheduledDate = expiryMorning.isAfter(now) ? expiryMorning : null;
        }
        if (scheduledDate != null) {
          await schedule(
            id: productId * 3,
            type: NotificationType.expiringSoon,
            scheduledDate: scheduledDate,
          );
        }

        final secondaryDays = secondaryWarningDaysFor?.call(product);
        if (secondaryDays != null &&
            secondaryDays >= 1 &&
            secondaryDays != warningDays) {
          final secondaryDate =
              expiryDay.subtract(Duration(days: secondaryDays)).add(
            const Duration(hours: 9),
          );
          if (secondaryDate.isAfter(now)) {
            await schedule(
              id: productId * 3 + 2,
              type: NotificationType.expiringSoon,
              scheduledDate: secondaryDate,
            );
          }
        }
      } else {
        final scheduledDate =
            expiryDay.add(const Duration(days: 1, hours: 9));
        if (scheduledDate.isAfter(now)) {
          await schedule(
            id: productId * 3 + 1,
            type: NotificationType.expired,
            scheduledDate: scheduledDate,
          );
        }
      }
    }
  }
}
