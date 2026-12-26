import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/features/expiry/domain/entities/expiry_status.dart';

final calculateExpiryStatusProvider = Provider<CalculateExpiryStatus>(
  (_) => const CalculateExpiryStatus(),
);

class CalculateExpiryStatus {
  const CalculateExpiryStatus({
    this.warningDays = AppConstants.expiryWarningDays,
  });

  final int warningDays;

  ExpiryStatus call(DateTime expiryDate, {DateTime? now}) {
    final days = daysUntilExpiry(expiryDate, now: now);
    if (days < 0) return ExpiryStatus.expired;
    if (days <= warningDays) return ExpiryStatus.expiringSoon;
    return ExpiryStatus.safe;
  }

  int daysUntilExpiry(DateTime expiryDate, {DateTime? now}) {
    final today = _dateOnly(now ?? DateTime.now());
    final expiry = _dateOnly(expiryDate);
    return expiry.difference(today).inDays;
  }

  static DateTime _dateOnly(DateTime value) {
    return DateTime.utc(value.year, value.month, value.day);
  }
}
