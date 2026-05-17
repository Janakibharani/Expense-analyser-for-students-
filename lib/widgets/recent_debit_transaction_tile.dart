import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../utils/expense_category.dart';

class RecentDebitTransactionTile extends StatelessWidget {
  final TransactionModel txn;

  const RecentDebitTransactionTile({
    super.key,
    required this.txn,
  });

  @override
  Widget build(BuildContext context) {
    if (txn.type != TransactionType.debit) {
      return const SizedBox.shrink();
    }

    final category = txn.category ?? ExpenseCategory.transfer;
    final isTransfer = category == ExpenseCategory.transfer;

    final transferText = isTransfer
        ? (txn.transferName != null && txn.transferName!.isNotEmpty
            ? "Sent to ${txn.transferName}"
            : "Sent to Person")
        : null;

    final amountText = txn.amount % 1 == 0
        ? txn.amount.toStringAsFixed(0)
        : txn.amount.toStringAsFixed(2);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          // LEFT ICON
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _categoryColor(category).withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              category.emoji,
              style: const TextStyle(fontSize: 22),
            ),
          ),

          const SizedBox(width: 14),

          // CENTER
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "₹$amountText",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  category.label,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                if (isTransfer && transferText != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    transferText,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // RIGHT
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: const Text("🏦", style: TextStyle(fontSize: 14)),
              ),
              const SizedBox(height: 6),
              Text(
                _formatDate(txn.date),
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _categoryColor(ExpenseCategory c) {
    switch (c) {
      case ExpenseCategory.food:
        return Colors.orange;
      case ExpenseCategory.travel:
        return Colors.deepPurple;
      case ExpenseCategory.shopping:
        return Colors.pinkAccent;
      case ExpenseCategory.mobile:
        return Colors.blueAccent;
      case ExpenseCategory.education:
        return Colors.indigo;
      case ExpenseCategory.health:
        return Colors.redAccent;
      case ExpenseCategory.entertainment:
        return Colors.purpleAccent;
      case ExpenseCategory.xerox:
        return Colors.indigoAccent;
      case ExpenseCategory.transfer:
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime d) {
    const months = [
      "Jan","Feb","Mar","Apr","May","Jun",
      "Jul","Aug","Sep","Oct","Nov","Dec"
    ];
    return "${d.day} ${months[d.month - 1]} ${d.year % 100}";
  }
}
