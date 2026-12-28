class ParsedShoppingItem {
  const ParsedShoppingItem({
    required this.name,
    this.quantity,
    this.unit,
  });

  final String name;
  final int? quantity;
  final String? unit;
}

class ParseSpokenShoppingItem {
  const ParseSpokenShoppingItem();

  static const _numberWords = <String, int>{
    'satu': 1,
    'dua': 2,
    'tiga': 3,
    'empat': 4,
    'lima': 5,
    'enam': 6,
    'tujuh': 7,
    'delapan': 8,
    'sembilan': 9,
    'sepuluh': 10,
    'one': 1,
    'two': 2,
    'three': 3,
    'four': 4,
    'five': 5,
    'six': 6,
    'seven': 7,
    'eight': 8,
    'nine': 9,
    'ten': 10,
  };

  ParsedShoppingItem? parse(String spokenText) {
    final raw = spokenText.trim();
    if (raw.isEmpty) return null;

    var processed = raw;
    for (final entry in _numberWords.entries) {
      processed = processed.replaceAll(
        RegExp('\\b${entry.key}\\b', caseSensitive: false),
        '${entry.value}',
      );
    }

    final trailing = RegExp(
      r'^(.+?)\s+(\d+)\s*([a-zA-Z]+)?$',
    ).firstMatch(processed);
    if (trailing != null) {
      final name = trailing.group(1)!.trim();
      final quantity = int.tryParse(trailing.group(2)!);
      if (name.isEmpty || quantity == null) return null;
      return ParsedShoppingItem(
        name: name,
        quantity: quantity,
        unit: _normalizeUnit(trailing.group(3)),
      );
    }

    final leading = RegExp(
      r'^(\d+)\s*([a-zA-Z]+)?\s+(.+)$',
    ).firstMatch(processed);
    if (leading != null) {
      final name = leading.group(3)!.trim();
      final quantity = int.tryParse(leading.group(1)!);
      if (name.isEmpty || quantity == null) return null;
      return ParsedShoppingItem(
        name: name,
        quantity: quantity,
        unit: _normalizeUnit(leading.group(2)),
      );
    }

    return ParsedShoppingItem(name: raw);
  }

  String? _normalizeUnit(String? unit) {
    final value = unit?.trim().toLowerCase();
    if (value == null || value.isEmpty) return null;
    return value;
  }
}
