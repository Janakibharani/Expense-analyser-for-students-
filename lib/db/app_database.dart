import '../models/transaction_model.dart';
import '../utils/txn_type_detector.dart';
import '../utils/expense_category.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  final List<TransactionModel> _transactions = [];

  // 🔥 NEW — Budget Storage (In-Memory for now)
  final List<BudgetModel> _budgets = [];

  // ───────────────── INSERT ─────────────────

  Future<void> insertTransaction(TransactionModel txn) async {
    _transactions.add(txn);
  }

  // ───────────────── BUDGET SAVE ─────────────────

  Future<void> saveBudget(BudgetModel budget) async {
    // Remove existing same type & period budget
    _budgets.removeWhere((b) =>
        b.type == budget.type &&
        b.startDate == budget.startDate &&
        b.endDate == budget.endDate);

    _budgets.add(budget);
  }

  Future<BudgetModel?> getActiveBudget(String type, DateTime now) async {
    try {
      return _budgets.firstWhere((b) =>
          b.type == type &&
          now.isAfter(b.startDate.subtract(const Duration(seconds: 1))) &&
          now.isBefore(b.endDate.add(const Duration(seconds: 1))));
    } catch (_) {
      return null;
    }
  }

  Future<double> getSpentForPeriod(
      DateTime start, DateTime end) async {
    double total = 0;

    for (final t in _transactions) {
      if (t.isDebit &&
          t.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
          t.date.isBefore(end.add(const Duration(seconds: 1)))) {
        total += t.amount;
      }
    }

    return total;
  }

  // ==============================
  // ✅ NEW METHODS (STEP 1 UPGRADE)
  // ==============================

  /// Get all budgets
  Future<List<BudgetModel>> getAllBudgets() async {
    return List.from(_budgets);
  }

  /// Get latest saved budget for given type
  Future<BudgetModel?> getLatestBudgetByType(String type) async {
    final list =
        _budgets.where((b) => b.type == type).toList();

    if (list.isEmpty) return null;

    list.sort(
        (a, b) => b.startDate.compareTo(a.startDate));

    return list.first;
  }

  /// Get total spent for custom date range
  Future<double> getSpentForRange(
    DateTime start,
    DateTime end,
  ) async {
    double total = 0;

    for (final t in _transactions) {
      if (t.isDebit &&
          t.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
          t.date.isBefore(end.add(const Duration(seconds: 1)))) {
        total += t.amount;
      }
    }

    return total;
  }

  // ───────────────── DUPLICATE CHECK ─────────────────

  Future<bool> isTransactionExists({
    required double amount,
    required TxnType type,
    required DateTime from,
    required DateTime to,
    String? accountLast4,
  }) async {
    for (final t in _transactions) {
      final isSameAmount = t.amount == amount;

      final isSameType = _mapType(t.type) == type;

      final isWithinRange =
          t.date.isAfter(from.subtract(const Duration(seconds: 1))) &&
              t.date.isBefore(to.add(const Duration(seconds: 1)));

      final isSameAccount =
          accountLast4 == null || t.accountLast4 == accountLast4;

      if (isSameAmount &&
          isSameType &&
          isWithinRange &&
          isSameAccount) {
        return true;
      }
    }
    return false;
  }

  // ───────────────── SMART BUDGET ANALYSIS ─────────────────

  Future<double> getSmartWeeklyBudget() async {
    final now = DateTime.now();
    final fourWeeksAgo = now.subtract(const Duration(days: 28));

    double total = 0;

    for (final t in _transactions) {
      if (t.isDebit && t.date.isAfter(fourWeeksAgo)) {
        total += t.amount;
      }
    }

    if (total == 0) return 0;

    final averageWeekly = total / 4;
    final buffered = averageWeekly * 1.10;

    return double.parse(buffered.toStringAsFixed(0));
  }

  Future<double> getSmartMonthlyBudget() async {
    final now = DateTime.now();
    final threeMonthsAgo =
        DateTime(now.year, now.month - 3, now.day);

    double total = 0;

    for (final t in _transactions) {
      if (t.isDebit && t.date.isAfter(threeMonthsAgo)) {
        total += t.amount;
      }
    }

    if (total == 0) return 0;

    final averageMonthly = total / 3;
    final buffered = averageMonthly * 1.10;

    return double.parse(buffered.toStringAsFixed(0));
  }

  Future<double> getSmartYearlyBudget() async {
    final now = DateTime.now();
    final oneYearAgo =
        DateTime(now.year - 1, now.month, now.day);

    double total = 0;

    for (final t in _transactions) {
      if (t.isDebit && t.date.isAfter(oneYearAgo)) {
        total += t.amount;
      }
    }

    if (total == 0) return 0;

    final buffered = total * 1.10;

    return double.parse(buffered.toStringAsFixed(0));
  }

  // ───────────────── EXISTING METHODS ─────────────────

  Future<double> getTotalCredit() async {
    double total = 0;
    for (final t in _transactions) {
      if (t.isCredit) total += t.amount;
    }
    return total;
  }

  Future<double> getTotalDebit() async {
    double total = 0;
    for (final t in _transactions) {
      if (t.isDebit) total += t.amount;
    }
    return total;
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final list = List<TransactionModel>.from(_transactions);
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<List<TransactionModel>> getTransactionsByMonth(
      DateTime month) async {
    return _transactions
        .where((t) =>
            t.date.year == month.year &&
            t.date.month == month.month)
        .toList();
  }

  Future<List<TransactionModel>> getTransactionsByDate(
      DateTime date) async {
    return _transactions
        .where((t) =>
            t.date.year == date.year &&
            t.date.month == date.month &&
            t.date.day == date.day)
        .toList();
  }

  Future<void> updateTransactionCategory({
    required TransactionModel txn,
    required ExpenseCategory newCategory,
  }) async {
    final index = _transactions.indexOf(txn);
    if (index == -1) return;
    _transactions[index] =
        txn.copyWith(category: newCategory);
  }

  TxnType _mapType(TransactionType type) {
    return type == TransactionType.credit
        ? TxnType.credit
        : TxnType.debit;
  }
}

// 🔥 NEW BUDGET MODEL
class BudgetModel {
  final String type; // week / month / year
  final double amount;
  final DateTime startDate;
  final DateTime endDate;

  BudgetModel({
    required this.type,
    required this.amount,
    required this.startDate,
    required this.endDate,
  });
}