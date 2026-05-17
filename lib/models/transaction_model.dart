import '../utils/expense_category.dart';
import '../utils/income_category.dart';

enum TransactionType { credit, debit }

class TransactionModel {
final double amount;
final TransactionType type;
final DateTime date;

// SMS related
final String? accountLast4;
final String? txnRef;
final String? rawSms;

// Expense category
final ExpenseCategory? category;

// 🔥 NEW — Income category
final IncomeCategory? incomeCategory;

final String? transferName;
final String? merchant;
final String? notes;
final String? paidVia;

TransactionModel({
required this.amount,
required this.type,
required this.date,
this.accountLast4,
this.txnRef,
this.rawSms,
this.category,
this.incomeCategory,   // 🔥 Added
this.transferName,
this.merchant,
this.notes,
this.paidVia,
});

// 🔥 VERY IMPORTANT (Views screen uses this)
bool get isCredit => type == TransactionType.credit;
bool get isDebit => type == TransactionType.debit;

TransactionModel copyWith({
ExpenseCategory? category,
IncomeCategory? incomeCategory,   // 🔥 Added
String? transferName,
String? merchant,
String? notes,
String? paidVia,
}) {
return TransactionModel(
amount: amount,
type: type,
date: date,
accountLast4: accountLast4,
txnRef: txnRef,
rawSms: rawSms,
category: category ?? this.category,
incomeCategory: incomeCategory ?? this.incomeCategory, // 🔥 Added
transferName: transferName ?? this.transferName,
merchant: merchant ?? this.merchant,
notes: notes ?? this.notes,
paidVia: paidVia ?? this.paidVia,
);
}
}