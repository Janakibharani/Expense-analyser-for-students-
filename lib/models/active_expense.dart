import 'package:eas/utils/expense_category.dart';

class ActiveExpense {
  double? amount;
  String? purpose;
  ExpenseCategory? category;
  DateTime? date;
  String? paidVia;

  bool purposeLocked = false;

  bool get isComplete =>
      amount != null &&
      purpose != null &&
      category != null &&
      date != null &&
      paidVia != null;

  void reset() {
    amount = null;
    purpose = null;
    category = null;
    date = null;
    paidVia = null;
    purposeLocked = false;
  }
}
