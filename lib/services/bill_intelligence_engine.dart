import '../utils/expense_category.dart';

class BillDetectionResult {
  final double? amount;
  final String? merchant;
  final ExpenseCategory? category;
  final String? paidVia;

  final double amountConfidence;
  final double merchantConfidence;
  final double categoryConfidence;

  final bool isBlurry;

  BillDetectionResult({
    this.amount,
    this.merchant,
    this.category,
    this.paidVia,
    required this.amountConfidence,
    required this.merchantConfidence,
    required this.categoryConfidence,
    required this.isBlurry,
  });
}

class BillIntelligenceEngine {

  // ============================================================
  // MAIN ANALYSE METHOD
  // ============================================================

  static BillDetectionResult analyse(String text) {
    final lowerText = text.toLowerCase();

    final amountData = _detectAmount(text);
    final merchantData = _detectMerchant(text);
    final categoryData = _detectCategory(lowerText);
    final paidVia = _detectPaymentMethod(lowerText);

    final blur = _detectBlur(text);

    return BillDetectionResult(
      amount: amountData.$1,
      amountConfidence: amountData.$2,
      merchant: merchantData.$1,
      merchantConfidence: merchantData.$2,
      category: categoryData.$1,
      categoryConfidence: categoryData.$2,
      paidVia: paidVia,
      isBlurry: blur,
    );
  }

  // ============================================================
  // 🔥 SMART AMOUNT DETECTION (RAILWAY SAFE)
  // ============================================================

  static (double?, double) _detectAmount(String text) {

    final lines = text.split('\n');

    double? detectedAmount;
    double confidence = 0.0;

    for (final line in lines) {

      final lower = line.toLowerCase();

      // PRIORITY 1 — explicit Rs pattern
      if (lower.contains("rs") || lower.contains("₹")) {

        final match =
            RegExp(r'(\d+(\.\d{1,2})?)').firstMatch(line);

        if (match != null) {
          final value =
              double.tryParse(match.group(1)!);

          if (value != null && value > 0 && value < 10000) {
            detectedAmount = value;
            confidence = 0.95;
            break;
          }
        }
      }

      // PRIORITY 2 — total keywords
      if (lower.contains("total") ||
          lower.contains("grand") ||
          lower.contains("amount")) {

        final match =
            RegExp(r'(\d+(\.\d{1,2})?)').firstMatch(line);

        if (match != null) {
          final value =
              double.tryParse(match.group(1)!);

          if (value != null && value > 0 && value < 10000) {
            detectedAmount = value;
            confidence = 0.9;
            break;
          }
        }
      }
    }

    // Fallback — choose smallest reasonable number (avoid invoice no)
    if (detectedAmount == null) {

      final numbers = RegExp(r'\d+(\.\d+)?')
          .allMatches(text)
          .map((e) => double.tryParse(e.group(0)!))
          .where((e) => e != null)
          .cast<double>()
          .where((e) => e > 0 && e < 2000)
          .toList();

      if (numbers.isNotEmpty) {
        detectedAmount =
            numbers.reduce((a, b) => a < b ? a : b);
        confidence = 0.75;
      }
    }

    return (detectedAmount, confidence);
  }

  // ============================================================
  // 🔥 MERCHANT DETECTION (RAILWAY UPGRADE)
  // ============================================================

  static (String?, double) _detectMerchant(String text) {

    final lower = text.toLowerCase();

    // Railway special case
    if (lower.contains("railway") ||
        lower.contains("journey") ||
        lower.contains("uts")) {
      return ("Indian Railways", 0.95);
    }

    final lines = text.split('\n');

    for (final line in lines) {
      final clean = line.trim();

      if (clean.length > 4 &&
          !RegExp(r'\d').hasMatch(clean)) {
        return (clean, 0.85);
      }
    }

    return (null, 0);
  }

  // ============================================================
  // 🔥 CATEGORY DETECTION
  // ============================================================

  static (ExpenseCategory?, double) _detectCategory(String text) {

    ExpenseCategory? detected;
    double confidence = 0.0;

    if (_containsAny(text, [
      "hotel",
      "tea",
      "coffee",
      "restaurant",
      "swiggy",
      "zomato",
      "canteen"
    ])) {
      detected = ExpenseCategory.food;
      confidence = 0.9;
    }

    else if (_containsAny(text, [
      "bus",
      "train",
      "railway",
      "journey",
      "uber",
      "ola",
      "km:"
    ])) {
      detected = ExpenseCategory.travel;
      confidence = 0.9;
    }

    else if (_containsAny(text, [
      "jio",
      "airtel",
      "recharge",
      "data"
    ])) {
      detected = ExpenseCategory.mobile;
      confidence = 0.85;
    }

    else if (_containsAny(text, [
      "book",
      "stationery",
      "college",
      "school",
      "exam"
    ])) {
      detected = ExpenseCategory.education;
      confidence = 0.85;
    }

    else if (_containsAny(text, [
      "pharmacy",
      "clinic",
      "hospital",
      "doctor",
      "medical"
    ])) {
      detected = ExpenseCategory.health;
      confidence = 0.85;
    }

    else if (_containsAny(text, [
      "mall",
      "mart",
      "store",
      "supermarket"
    ])) {
      detected = ExpenseCategory.shopping;
      confidence = 0.75;
    }

    return (detected, confidence);
  }

  // ============================================================
  // 🔥 PAYMENT METHOD DETECTION
  // ============================================================

  static String? _detectPaymentMethod(String text) {

    if (text.contains("cash")) {
      return "Cash";
    }

    if (text.contains("upi")) {
      return "UPI";
    }

    if (text.contains("card")) {
      return "Bank/Card";
    }

    return null;
  }

  static bool _containsAny(String text, List<String> words) {
    for (final word in words) {
      if (text.contains(word)) return true;
    }
    return false;
  }

  // ============================================================
  // 🔥 BLUR DETECTION
  // ============================================================

  static bool _detectBlur(String text) {
    if (text.trim().length < 25) return true;
    return false;
  }
}