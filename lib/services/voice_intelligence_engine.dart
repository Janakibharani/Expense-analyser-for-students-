import '../utils/expense_category.dart';

class VoiceResult {
  final double? amount;
  final ExpenseCategory? category;
  final DateTime? date;
  final String? merchant;
  final String? paidVia;

  final bool isCompletelyUnclear;

  VoiceResult({
    this.amount,
    this.category,
    this.date,
    this.merchant,
    this.paidVia,
    required this.isCompletelyUnclear,
  });
}

class VoiceIntelligenceEngine {

  static VoiceResult analyse(String text) {

    final lower = text.toLowerCase().trim();

    final amount = _extractAmount(lower);
    final category = _detectCategory(lower);
    final date = _detectDate(lower);
    final paidVia = _detectPaymentMethod(lower);
    final merchant = _detectMerchant(lower, category);

    // 🚨 Only reject if NOTHING meaningful found
    final completelyUnclear =
        amount == null &&
        category == null &&
        !lower.contains("today") &&
        !lower.contains("yesterday") &&
        !lower.contains("last night");

    return VoiceResult(
      amount: amount,
      category: category,
      date: date,
      merchant: merchant,
      paidVia: paidVia,
      isCompletelyUnclear: completelyUnclear,
    );
  }

  // ============================================================
  // 🔥 SMART AMOUNT DETECTION
  // ============================================================

  static double? _extractAmount(String text) {

    // 1️⃣ Digits first
    final digitMatch = RegExp(r'\d+(\.\d+)?').firstMatch(text);
    if (digitMatch != null) {
      final value = double.tryParse(digitMatch.group(0)!);
      if (value != null && value > 0 && value < 100000) {
        return value;
      }
    }

    // 2️⃣ Basic word numbers
    final words = {
      "one": 1,
      "two": 2,
      "three": 3,
      "four": 4,
      "five": 5,
      "six": 6,
      "seven": 7,
      "eight": 8,
      "nine": 9,
      "ten": 10,
      "twenty": 20,
      "thirty": 30,
      "forty": 40,
      "fifty": 50,
      "hundred": 100,
    };

    for (final entry in words.entries) {
      if (text.contains(entry.key)) {
        return entry.value.toDouble();
      }
    }

    return null;
  }

  // ============================================================
  // 🔥 CATEGORY DETECTION
  // ============================================================

  static ExpenseCategory? _detectCategory(String text) {

    if (_contains(text, [
      "tea","coffee","snack","food","hotel",
      "restaurant","canteen","lunch","dinner"
    ])) {
      return ExpenseCategory.food;
    }

    if (_contains(text, [
      "bus","train","auto","uber","ola","travel","ticket"
    ])) {
      return ExpenseCategory.travel;
    }

    if (_contains(text, [
      "recharge","data","jio","airtel","mobile"
    ])) {
      return ExpenseCategory.mobile;
    }

    if (_contains(text, [
      "book","college","school","exam","fees"
    ])) {
      return ExpenseCategory.education;
    }

    if (_contains(text, [
      "medical","doctor","hospital","clinic","pharmacy"
    ])) {
      return ExpenseCategory.health;
    }

    if (_contains(text, [
      "mall","shopping","store"
    ])) {
      return ExpenseCategory.shopping;
    }

    return null;
  }

  // ============================================================
  // 🔥 DATE INTELLIGENCE
  // ============================================================

  static DateTime _detectDate(String text) {

    final now = DateTime.now();

    if (text.contains("yesterday") ||
        text.contains("last night")) {
      return now.subtract(const Duration(days: 1));
    }

    return now;
  }

  // ============================================================
  // 🔥 PAYMENT METHOD
  // ============================================================

  static String? _detectPaymentMethod(String text) {
    if (text.contains("upi")) return "UPI";
    if (text.contains("cash")) return "Cash";
    if (text.contains("card") || text.contains("bank")) {
      return "Bank/Card";
    }
    return null;
  }

  // ============================================================
  // 🔥 MERCHANT (BASIC CONTEXTUAL)
  // ============================================================

  static String? _detectMerchant(
      String text,
      ExpenseCategory? category,
      ) {

    if (text.contains("canteen")) return "Canteen";
    if (text.contains("bus")) return "Bus";
    if (text.contains("shop")) return "Shop";

    if (category == ExpenseCategory.food) return "Food Expense";
    if (category == ExpenseCategory.travel) return "Travel Expense";

    return null;
  }

  static bool _contains(String text, List<String> words) {
    for (final w in words) {
      if (text.contains(w)) return true;
    }
    return false;
  }
}
