import 'package:flutter_test/flutter_test.dart';

import 'package:expirygo/features/activity/data/models/activity_model.dart';
import 'package:expirygo/features/activity/domain/entities/activity_entry.dart';

void main() {
  test('maps activity row to model and entity', () {
    final createdAt = DateTime(2026, 12, 26, 10, 30);
    final model = ActivityModel.fromRow({
      'id': 7,
      'type': 'restocked',
      'product_name': 'Susu UHT',
      'quantity_change': 4,
      'created_at': createdAt.millisecondsSinceEpoch,
    });

    expect(model.id, 7);
    expect(model.type, ActivityType.restocked);
    expect(model.productName, 'Susu UHT');
    expect(model.quantityChange, 4);
    expect(model.createdAt, createdAt);

    final entity = model.toEntity();
    expect(entity.type, ActivityType.restocked);
    expect(entity.productName, 'Susu UHT');
    expect(entity.quantityChange, 4);
  });

  test('unknown activity type falls back to added', () {
    final model = ActivityModel.fromRow({
      'id': 1,
      'type': 'unknown',
      'product_name': 'Roti',
      'quantity_change': 0,
      'created_at': 0,
    });

    expect(model.type, ActivityType.added);
  });
}
