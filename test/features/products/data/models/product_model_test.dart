import 'package:flutter_test/flutter_test.dart';

import 'package:expirygo/features/products/data/models/product_model.dart';
import 'package:expirygo/features/products/domain/entities/product.dart';

void main() {
  test('maps notificationsEnabled from row and preserves through entity', () {
    final model = ProductModel.fromRow({
      'id': 5,
      'product_id': 42,
      'name': 'Susu UHT',
      'batch': 'A1',
      'category_id': 'default_drink',
      'expiry_date': DateTime(2026, 12, 31).millisecondsSinceEpoch,
      'manufacture_date': null,
      'quantity': 2,
      'location': 'Fridge',
      'barcode': '8991234567890',
      'photo_path': '/docs/product_photos/photo.jpg',
      'notes': 'test',
      'notifications_enabled': 0,
      'created_at': DateTime(2026, 12, 26).millisecondsSinceEpoch,
    });

    expect(model.notificationsEnabled, isFalse);
    expect(model.productId, 42);
    expect(model.location, 'Fridge');
    expect(model.barcode, '8991234567890');
    expect(model.photoPath, '/docs/product_photos/photo.jpg');
    final entity = model.toEntity();
    expect(entity.notificationsEnabled, isFalse);
    expect(entity.productId, 42);
    expect(entity.location, 'Fridge');
    expect(entity.barcode, '8991234567890');
    expect(entity.photoPath, '/docs/product_photos/photo.jpg');

    final roundTrip = ProductModel.fromEntity(entity);
    expect(roundTrip.notificationsEnabled, isFalse);
    expect(roundTrip.productId, 42);
    expect(roundTrip.photoPath, '/docs/product_photos/photo.jpg');
    expect(roundTrip.barcode, '8991234567890');
  });

  test('notificationsEnabled defaults to true when column missing', () {
    final model = ProductModel.fromRow({
      'id': 6,
      'name': 'Roti',
      'batch': 'B1',
      'category_id': 'default_food',
      'expiry_date': 0,
      'manufacture_date': null,
      'quantity': 1,
      'notes': null,
      'created_at': 0,
    });

    expect(model.toEntity().notificationsEnabled, isTrue);
  });

  test('Product defaults notificationsEnabled to true', () {
    final product = Product(
      name: 'Telur',
      batch: 'C1',
      expiryDate: DateTime(2026, 12, 31),
      createdAt: DateTime(2026, 12, 26),
    );

    expect(product.notificationsEnabled, isTrue);
  });

  test('falls back to legacy purchase_date column', () {
    final millis = DateTime(2026, 12, 20).millisecondsSinceEpoch;
    final model = ProductModel.fromRow({
      'id': 8,
      'name': 'Obat',
      'batch': 'D1',
      'category_id': 'default_health',
      'expiry_date': 0,
      'purchase_date': millis,
      'quantity': null,
      'notes': null,
      'created_at': 0,
    });

    expect(model.manufactureDate, DateTime(2026, 12, 20));
  });
}
