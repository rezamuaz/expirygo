import 'package:flutter_test/flutter_test.dart';

import 'package:expirygo/features/shopping/data/models/shopping_item_model.dart';

void main() {
  test('maps shopping item row and exposes entity', () {
    final createdAt = DateTime(2026, 12, 26, 8);
    final model = ShoppingItemModel.fromRow({
      'id': 3,
      'name': 'Telur',
      'quantity': 2,
      'unit': 'kg',
      'product_id': 11,
      'mark': 1,
      'is_checked': 0,
      'is_restock': 1,
      'created_at': createdAt.millisecondsSinceEpoch,
    });

    expect(model.id, 3);
    expect(model.name, 'Telur');
    expect(model.quantity, 2);
    expect(model.unit, 'kg');
    expect(model.productId, 11);
    expect(model.isRestock, isTrue);
    expect(model.isChecked, isTrue);
    expect(model.createdAt, createdAt);

    final entity = model.toEntity();
    expect(entity.name, 'Telur');
    expect(entity.isChecked, isTrue);
    expect(entity.quantity, 2);
    expect(entity.unit, 'kg');
    expect(entity.productId, 11);
  });

  test('null quantity and unchecked default are preserved', () {
    final model = ShoppingItemModel.fromRow({
      'id': 4,
      'name': 'Sabun',
      'quantity': null,
      'is_checked': 0,
      'created_at': 0,
    });

    expect(model.quantity, isNull);
    expect(model.isChecked, isFalse);
  });
}
