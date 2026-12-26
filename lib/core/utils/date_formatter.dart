enum DateFormatStyle { ymd, mdy, dmy }

class DateFormatter {
  static DateFormatStyle parseStyle(String? value) {
    return DateFormatStyle.values.firstWhere(
      (style) => style.name == value,
      orElse: () => DateFormatStyle.dmy,
    );
  }

  static String formatDate(
    DateTime date, [
    DateFormatStyle style = DateFormatStyle.dmy,
  ]) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString().padLeft(4, '0');
    return switch (style) {
      DateFormatStyle.ymd => '$year/$month/$day',
      DateFormatStyle.mdy => '$month/$day/$year',
      DateFormatStyle.dmy => '$day/$month/$year',
    };
  }

  static String formatDateTime(
    DateTime date, [
    DateFormatStyle style = DateFormatStyle.dmy,
  ]) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${formatDate(date, style)} $hour:$minute';
  }

  static String formatIsoDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
