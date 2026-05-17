import 'package:flutter/foundation.dart';
import '../db/app_database.dart';
import '../models/transaction_model.dart';
import '../utils/period_type.dart';
import '../utils/category_mapper.dart';

class DashboardProvider extends ChangeNotifier {

  // ✅ PRODUCTION SAFE SINGLETON
  DashboardProvider._internal() {
    _loadOnStart();
  }

  static final DashboardProvider instance =
      DashboardProvider._internal();

  double totalCredit = 0;
  double totalDebit = 0;

  PeriodType currentPeriod = PeriodType.month;

  List<TransactionModel> _allTransactions = [];
  List<TransactionModel> visibleTransactions = [];

  List<TransactionModel> get transactions =>
      visibleTransactions;
  /// ⚠ REQUIRED - dashboard_screen still calls this
Future<void> loadDashboard() async {
  await updateFromDb();
}

  // ===================================================
  // 🔥 FORCE LOAD ON APP START
  // ===================================================

  Future<void> _loadOnStart() async {
    await updateFromDb();
  }

  // ===================================================
  // 🔥 ALWAYS FETCH FROM DATABASE
  // ===================================================

  Future<void> updateFromDb() async {

    final freshData =
        await AppDatabase.instance.getAllTransactions();

    _allTransactions = List.from(freshData);

    _recalculate();
  }

  Future<void> refreshAfterInsert() async {
    await updateFromDb();
  }

  void setPeriod(PeriodType period) {
    currentPeriod = period;
    _recalculate();
  }

  Future<void> reCategoriseOldTransactions() async {

    final db = AppDatabase.instance;

    for (final txn in _allTransactions) {

      if (txn.type != TransactionType.debit) continue;
      if (txn.rawSms == null) continue;

      final newCategory =
          CategoryMapper.mapFromSms(txn.rawSms!);

      if (txn.category != newCategory) {
        await db.updateTransactionCategory(
          txn: txn,
          newCategory: newCategory,
        );
      }
    }

    await updateFromDb();
  }

  // ===================================================
  // 🔥 CORE CALCULATION
  // ===================================================

  void _recalculate() {

    final now = DateTime.now();
    DateTime startDate;

    switch (currentPeriod) {
      case PeriodType.month:
        startDate = DateTime(now.year, now.month, 1);
        break;
      case PeriodType.year:
        startDate = DateTime(now.year, 1, 1);
        break;
      case PeriodType.all:
        startDate = DateTime(2000);
        break;
    }

    final filtered = _allTransactions.where((t) {
      return !t.date.isBefore(startDate);
    }).toList();

    totalCredit = 0;
    totalDebit = 0;

    for (final t in filtered) {
      if (t.type == TransactionType.credit) {
        totalCredit += t.amount;
      } else {
        totalDebit += t.amount;
      }
    }

    visibleTransactions = filtered;

    notifyListeners();
  }
}
