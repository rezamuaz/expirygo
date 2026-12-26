import 'package:flutter_test/flutter_test.dart';

import 'package:expirygo/features/expiry/domain/usecases/parse_spoken_date.dart';

void main() {
  const parser = ParseSpokenDate();

  test('parses Indonesian day month year', () {
    expect(
      parser.parse('tanggal 20 desember 2026'),
      DateTime(2026, 12, 20),
    );
  });

  test('parses English month day year', () {
    expect(parser.parse('December 20 2026'), DateTime(2026, 12, 20));
  });

  test('parses numeric and ISO dates', () {
    expect(parser.parse('20/12/2026'), DateTime(2026, 12, 20));
    expect(parser.parse('2026-12-20'), DateTime(2026, 12, 20));
  });

  test('returns null for invalid or unrecognized text', () {
    expect(parser.parse('besok lusa'), isNull);
    expect(parser.parse('31 februari 2026'), isNull);
  });

  test('parses today and hari ini using the provided now', () {
    final now = DateTime(2026, 12, 25, 15, 30);
    expect(parser.parse('today', now: now), DateTime(2026, 12, 25));
    expect(parser.parse('tanggal hari ini', now: now), DateTime(2026, 12, 25));
  });
}
