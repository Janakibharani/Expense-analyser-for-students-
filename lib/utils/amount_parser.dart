class AmountParser {
  static double? extractAmount(String body) {
    final regex =
        RegExp(r'(?:rs\.?|inr)\s?([\d,]+\.?\d*)', caseSensitive: false);

    final match = regex.firstMatch(body);
    if (match == null) return null;

    final raw = match.group(1)?.replaceAll(',', '');
    if (raw == null) return null;

    return double.tryParse(raw);
  }
}
