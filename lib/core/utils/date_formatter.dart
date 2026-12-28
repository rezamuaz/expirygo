enum DateFormatStyle { ymd, mdy, dmy, dMmmYyyy, mmmDyyyy }

class DateFormatter {
  static const _monthAbbreviations = {
    'en': [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ],
    'id': [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ],
  };

  static DateFormatStyle parseStyle(String? value) {
    return DateFormatStyle.values.firstWhere(
      (style) => style.name == value,
      orElse: () => DateFormatStyle.dmy,
    );
  }

  static String formatDate(
    DateTime date, [
    DateFormatStyle style = DateFormatStyle.dmy,
    String localeCode = 'en',
  ]) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString().padLeft(4, '0');
    return switch (style) {
      DateFormatStyle.ymd => '$year/$month/$day',
      DateFormatStyle.mdy => '$month/$day/$year',
      DateFormatStyle.dmy => '$day/$month/$year',
      DateFormatStyle.dMmmYyyy =>
        '${date.day} ${_monthAbbreviation(date.month, localeCode)} $year',
      DateFormatStyle.mmmDyyyy =>
        '${_monthAbbreviation(date.month, localeCode)} ${date.day}, $year',
    };
  }

  static String formatDateTime(
    DateTime date, [
    DateFormatStyle style = DateFormatStyle.dmy,
    String localeCode = 'en',
  ]) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${formatDate(date, style, localeCode)} $hour:$minute';
  }

  static String formatIsoDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static String _monthAbbreviation(int month, String localeCode) {
    final months =
        _monthAbbreviations[localeCode] ?? _monthAbbreviations['en']!;
    return months[(month - 1).clamp(0, 11)];
  }
}
