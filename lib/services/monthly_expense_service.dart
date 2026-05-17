import '../db/app_database.dart';
import '../models/transaction_model.dart';
import '../models/monthly_expense_data.dart';

class MonthlyExpenseService {

  static Future<List<MonthlyExpenseData>> getMonthlyExpenses() async {

    final transactions =
        await AppDatabase.instance.getAllTransactions();

    final Map<String, double> grouped = {};

    for (final txn in transactions) {

      if (txn.type != TransactionType.debit) continue;

      final key =
          "${txn.date.year}-${txn.date.month}";

      grouped[key] =
          (grouped[key] ?? 0) + txn.amount;
    }

    final List<MonthlyExpenseData> result = [];

    grouped.forEach((key, value) {

      final parts = key.split("-");
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);

      result.add(
        MonthlyExpenseData(
          month: DateTime(year, month),
          total: value,
        ),
      );
    });

    result.sort(
      (a, b) => a.month.compareTo(b.month),
    );

    return result;
  }
}
