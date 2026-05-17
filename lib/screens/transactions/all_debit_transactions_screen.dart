import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/dashboard_provider.dart';
import '../../models/transaction_model.dart';
import '../../widgets/recent_debit_transaction_tile.dart';

class AllDebitTransactionsScreen extends StatelessWidget {
  const AllDebitTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          "All expenses",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<DashboardProvider>(
        builder: (context, dashboard, _) {
          final debitTxns = dashboard.transactions
              .where((t) => t.type == TransactionType.debit)
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date));

          if (debitTxns.isEmpty) {
            return const Center(
              child: Text(
                "No expenses found",
                style: TextStyle(color: Colors.white54),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: debitTxns.length,
            itemBuilder: (context, index) {
              return RecentDebitTransactionTile(
                txn: debitTxns[index],
              );
            },
          );
        },
      ),
    );
  }
}
