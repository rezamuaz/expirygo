import 'package:flutter_test/flutter_test.dart';

import 'package:expirygo/core/utils/date_formatter.dart';

void main() {
  final date = DateTime(2026, 3, 5, 9, 7);

  test('formats date according to selected style', () {
    expect(DateFormatter.formatDate(date, DateFormatStyle.dmy), '05/03/2026');
    expect(DateFormatter.formatDate(date, DateFormatStyle.mdy), '03/05/2026');
    expect(DateFormatter.formatDate(date, DateFormatStyle.ymd), '2026/03/05');
    expect(
      DateFormatter.formatDate(date, DateFormatStyle.dMmmYyyy),
      '5 Mar 2026',
    );
    expect(
      DateFormatter.formatDate(date, DateFormatStyle.mmmDyyyy),
      'Mar 5, 2026',
    );
  });

  test('formats date time with selected style', () {
    expect(
      DateFormatter.formatDateTime(date, DateFormatStyle.ymd),
      '2026/03/05 09:07',
    );
  });

  test('parses stored style names with dmy fallback', () {
    expect(DateFormatter.parseStyle('mdy'), DateFormatStyle.mdy);
    expect(DateFormatter.parseStyle('ymd'), DateFormatStyle.ymd);
    expect(DateFormatter.parseStyle('dMmmYyyy'), DateFormatStyle.dMmmYyyy);
    expect(DateFormatter.parseStyle('mmmDyyyy'), DateFormatStyle.mmmDyyyy);
    expect(DateFormatter.parseStyle('unknown'), DateFormatStyle.dmy);
    expect(DateFormatter.parseStyle(null), DateFormatStyle.dmy);
  });

  test('uses Indonesian month abbreviations for id locale', () {
    final august = DateTime(2026, 8, 5);
    expect(
      DateFormatter.formatDate(august, DateFormatStyle.dMmmYyyy, 'id'),
      '5 Agu 2026',
    );
    expect(
      DateFormatter.formatDate(august, DateFormatStyle.mmmDyyyy, 'id'),
      'Agu 5, 2026',
    );
  });

  test('ISO export format remains yyyy-MM-dd', () {
    expect(DateFormatter.formatIsoDate(date), '2026-03-05');
  });
}
