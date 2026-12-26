import 'package:flutter_test/flutter_test.dart';

import 'package:expirygo/features/expiry/domain/entities/expiry_status.dart';
import 'package:expirygo/features/expiry/domain/usecases/calculate_expiry_status.dart';

void main() {
  const calculate = CalculateExpiryStatus(warningDays: 7);
  final now = DateTime(2026, 12, 25);

  test('expired when expiry date is before today', () {
    expect(
      calculate(DateTime(2026, 12, 24), now: now),
      ExpiryStatus.expired,
    );
  });

  test('expiring soon when expiry date is today', () {
    expect(
      calculate(DateTime(2026, 12, 25), now: now),
      ExpiryStatus.expiringSoon,
    );
  });

  test('expiring soon at warning boundary', () {
    expect(
      calculate(DateTime(2027, 1, 1), now: now),
      ExpiryStatus.expiringSoon,
    );
  });

  test('safe beyond warning window', () {
    expect(
      calculate(DateTime(2027, 1, 2), now: now),
      ExpiryStatus.safe,
    );
  });
}
