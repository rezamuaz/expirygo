import 'package:flutter_test/flutter_test.dart';

import 'package:expirygo/features/shopping/domain/usecases/parse_spoken_shopping_item.dart';

void main() {
  const parser = ParseSpokenShoppingItem();

  test('parses name quantity and unit at the end', () {
    final result = parser.parse('telur 2kg');

    expect(result, isNotNull);
    expect(result!.name, 'telur');
    expect(result.quantity, 2);
    expect(result.unit, 'kg');
  });

  test('parses spaced quantity and unit', () {
    final result = parser.parse('susu 1 liter');

    expect(result!.name, 'susu');
    expect(result.quantity, 1);
    expect(result.unit, 'liter');
  });

  test('parses number words and leading quantity', () {
    final result = parser.parse('dua kg telur');

    expect(result!.name, 'telur');
    expect(result.quantity, 2);
    expect(result.unit, 'kg');
  });

  test('parses name without quantity', () {
    final result = parser.parse('roti tawar');

    expect(result!.name, 'roti tawar');
    expect(result.quantity, isNull);
    expect(result.unit, isNull);
  });

  test('returns null for empty input', () {
    expect(parser.parse('   '), isNull);
  });
}
