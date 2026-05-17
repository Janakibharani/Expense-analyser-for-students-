import '../utils/expense_category.dart';

class ChatExpenseResult {
  final double? amount;
  final DateTime? date;
  final String? purpose;
  final ExpenseCategory? category;
  final String? paidVia;
  final bool needsFollowUp;
  final String? followUpQuestion;
  final bool isIncome;
  final bool isMultiExpense;
  final List<ChatExpenseResult>? multiExpenses;

  ChatExpenseResult({
    this.amount,
    this.date,
    this.purpose,
    this.category,
    this.paidVia,
    this.needsFollowUp = false,
    this.followUpQuestion,
    this.isIncome = false,
    this.isMultiExpense = false,
    this.multiExpenses,
  });
}

class ChatIntelligenceEngine {

  static ChatExpenseResult analyse(String input) {

    final text = input.toLowerCase();

    // 🔴 INCOME DETECTION
    if (_contains(text, [
      "salary",
      "received",
      "got",
      "dad sent",
      "friend gave",
      "credit"
    ])) {
      return ChatExpenseResult(isIncome: true);
    }

    // 🧮 MULTI EXPENSE DETECTION (comma split)
    if (text.contains(",")) {
      final parts = text.split(",");
      final results = parts.map((e) => _singleAnalyse(e.trim())).toList();

      return ChatExpenseResult(
        isMultiExpense: true,
        multiExpenses: results,
      );
    }

    return _singleAnalyse(text);
  }

  // =====================================================

  static ChatExpenseResult _singleAnalyse(String text) {

    final amount = _extractAmount(text);
    final date = _detectDate(text);
    final purpose = _detectPurpose(text);

    if (amount == null) {
      return ChatExpenseResult(
        needsFollowUp: true,
        followUpQuestion:
            "Amount puriyala 🤔\nExample: 120 rupees",
      );
    }

    if (purpose == null) {
      return ChatExpenseResult(
        amount: amount,
        date: date,
        needsFollowUp: true,
        followUpQuestion:
            "Ithu ethukaga spend pannenga?",
      );
    }

    final category = _mapCategory(purpose);
    final paidVia = _suggestPayment(text, purpose);

    return ChatExpenseResult(
      amount: amount,
      date: date,
      purpose: purpose,
      category: category,
      paidVia: paidVia,
    );
  }

  // =====================================================

  static double? _extractAmount(String text) {
    final regex = RegExp(r'(\d+(\.\d+)?)');
    final match = regex.firstMatch(text);
    if (match != null) {
      return double.tryParse(match.group(0)!);
    }
    return null;
  }

  static DateTime _detectDate(String text) {
    final now = DateTime.now();
    if (text.contains("yesterday")) {
      return now.subtract(const Duration(days: 1));
    }
    return now;
  }

  static String? _detectPurpose(String text) {

    if (_contains(text, ["tea","coffee","snack","lunch","food"])) {
      return "Food";
    }

    if (_contains(text, ["bus","auto","train"])) {
      return "Travel";
    }

    if (_contains(text, ["recharge","data"])) {
      return "Recharge";
    }

    if (_contains(text, ["xerox","print","notes"])) {
      return "Study";
    }

    if (_contains(text, ["movie","outing"])) {
      return "Entertainment";
    }

    return null;
  }

  static ExpenseCategory? _mapCategory(String purpose) {

    switch (purpose) {
      case "Food":
        return ExpenseCategory.food;
      case "Travel":
        return ExpenseCategory.travel;
      case "Recharge":
        return ExpenseCategory.mobile;
      case "Study":
        return ExpenseCategory.education;
      case "Entertainment":
        return ExpenseCategory.entertainment;
      default:
        return null;
    }
  }

  static String? _suggestPayment(String text, String purpose) {

    if (text.contains("upi")) return "UPI";
    if (text.contains("card")) return "Bank/Card";

    if (purpose == "Food" || purpose == "Travel") {
      return "Cash";
    }

    return null;
  }

  static bool _contains(String text, List<String> words) {
    for (final w in words) {
      if (text.contains(w)) return true;
    }
    return false;
  }
}
