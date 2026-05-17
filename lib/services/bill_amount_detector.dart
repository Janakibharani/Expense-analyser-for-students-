class BillAmountResult {
  final double? amount;
  final double confidence;
  final List<double> detectedAmounts;

  BillAmountResult({
    required this.amount,
    required this.confidence,
    required this.detectedAmounts,
  });
}

class BillAmountDetector {

  static BillAmountResult detect(String text) {

    final lines = text.split('\n');

    List<double> allAmounts = [];

    final amountRegex =
        RegExp(r'(\d+[.,]\d{2}|\d{2,6})');

    for (final line in lines) {
      final matches = amountRegex.allMatches(line);

      for (final m in matches) {
        final value =
            double.tryParse(m.group(0)!.replaceAll(',', ''));

        if (value != null && value > 0 && value < 100000) {
          allAmounts.add(value);
        }
      }
    }

    if (allAmounts.isEmpty) {
      return BillAmountResult(
        amount: null,
        confidence: 0,
        detectedAmounts: [],
      );
    }

    // 🔥 STRATEGY:
    // 1. Look for keywords like TOTAL / GRAND TOTAL
    // 2. If not found → take highest reasonable value
    // 3. Penalize unrealistic numbers

    double? finalAmount;
    double confidence = 0.5;

    for (final line in lines) {
      final lower = line.toLowerCase();

      if (lower.contains('total') ||
          lower.contains('grand total') ||
          lower.contains('amount')) {

        final match = amountRegex.firstMatch(line);
        if (match != null) {
          final value = double.tryParse(
              match.group(0)!.replaceAll(',', ''));

          if (value != null) {
            finalAmount = value;
            confidence = 0.9;
            break;
          }
        }
      }
    }

    if (finalAmount == null) {
      finalAmount =
          allAmounts.reduce((a, b) => a > b ? a : b);
      confidence = 0.75;
    }

    return BillAmountResult(
      amount: finalAmount,
      confidence: confidence,
      detectedAmounts: allAmounts,
    );
  }
}
