class ParseSpokenDate {
  const ParseSpokenDate();

  static const _months = <String, int>{
    'januari': 1,
    'january': 1,
    'jan': 1,
    'februari': 2,
    'february': 2,
    'feb': 2,
    'maret': 3,
    'march': 3,
    'mar': 3,
    'april': 4,
    'apr': 4,
    'mei': 5,
    'may': 5,
    'juni': 6,
    'june': 6,
    'jun': 6,
    'juli': 7,
    'july': 7,
    'jul': 7,
    'agustus': 8,
    'august': 8,
    'agu': 8,
    'agt': 8,
    'aug': 8,
    'september': 9,
    'sep': 9,
    'sept': 9,
    'oktober': 10,
    'october': 10,
    'okt': 10,
    'oct': 10,
    'november': 11,
    'nov': 11,
    'desember': 12,
    'december': 12,
    'des': 12,
    'dec': 12,
  };

  DateTime? parse(String spokenText, {DateTime? now}) {
    final text = spokenText.toLowerCase().trim();
    if (text.isEmpty) return null;

    final today = now ?? DateTime.now();

    if (RegExp(r'\b(hari ini|today)\b').hasMatch(text)) {
      return DateTime(today.year, today.month, today.day);
    }

    final numeric = RegExp(
      r'\b(\d{1,2})[\/\-.](\d{1,2})[\/\-.](\d{2,4})\b',
    ).firstMatch(text);
    if (numeric != null) {
      return _buildDate(
        day: numeric.group(1)!,
        month: int.tryParse(numeric.group(2)!),
        year: numeric.group(3)!,
      );
    }

    final iso = RegExp(
      r'\b(\d{4})[\/\-.](\d{1,2})[\/\-.](\d{1,2})\b',
    ).firstMatch(text);
    if (iso != null) {
      return _buildDate(
        day: iso.group(3)!,
        month: int.tryParse(iso.group(2)!),
        year: iso.group(1)!,
      );
    }

    final dayMonth = RegExp(
      r'\b(\d{1,2})\s+([a-z]+)\s+(\d{2,4})\b',
    ).firstMatch(text);
    if (dayMonth != null) {
      final month = _months[dayMonth.group(2)];
      if (month != null) {
        return _buildDate(
          day: dayMonth.group(1)!,
          month: month,
          year: dayMonth.group(3)!,
        );
      }
    }

    final monthDay = RegExp(
      r'\b([a-z]+)\s+(\d{1,2})\s+(\d{2,4})\b',
    ).firstMatch(text);
    if (monthDay != null) {
      final month = _months[monthDay.group(1)];
      if (month != null) {
        return _buildDate(
          day: monthDay.group(2)!,
          month: month,
          year: monthDay.group(3)!,
        );
      }
    }

    final spaced = RegExp(
      r'\b(\d{1,2})\s+(\d{1,2})\s+(\d{2,4})\b',
    ).firstMatch(text);
    if (spaced != null) {
      return _buildDate(
        day: spaced.group(1)!,
        month: int.tryParse(spaced.group(2)!),
        year: spaced.group(3)!,
      );
    }

    return null;
  }

  DateTime? _buildDate({
    required String day,
    required int? month,
    required String year,
  }) {
    final parsedDay = int.tryParse(day);
    var parsedYear = int.tryParse(year);
    if (parsedDay == null || parsedYear == null || month == null) return null;
    if (parsedYear < 100) parsedYear += 2000;
    if (month < 1 || month > 12 || parsedDay < 1 || parsedDay > 31) return null;

    final date = DateTime(parsedYear, month, parsedDay);
    if (date.year != parsedYear ||
        date.month != month ||
        date.day != parsedDay) {
      return null;
    }
    return date;
  }
}
