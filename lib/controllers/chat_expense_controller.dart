import '../models/active_expense.dart';
import '../utils/expense_category.dart';

class ChatExpenseController {

  static final ChatExpenseController instance =
      ChatExpenseController._();

  ChatExpenseController._();

  final ActiveExpense active = ActiveExpense();

  void updateFromParsedData({
    double? amount,
    String? purpose,
    ExpenseCategory? category,
    DateTime? date,
    String? paidVia,
  }) {
    if (amount != null) active.amount = amount;

    if (purpose != null && !active.purposeLocked) {
      active.purpose = purpose;
      active.purposeLocked = true;
    }

    if (category != null) active.category = category;

    active.date ??= date ?? DateTime.now();

    active.paidVia ??= paidVia ?? "Cash";
  }

  void reset() {
    active.reset();
  }
}
