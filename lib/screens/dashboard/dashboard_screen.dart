import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/app_header.dart';
import '../../widgets/credit_debit_cards.dart';
import '../../widgets/recent_debit_transaction_tile.dart';

import '../../providers/dashboard_provider.dart';
import '../../models/transaction_model.dart';

import '../transactions/all_debit_transactions_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState
    extends State<DashboardScreen> {

  @override
  void initState() {
    super.initState();

    Future.microtask(() =>
        context
            .read<DashboardProvider>()
            .loadDashboard());
  }

  @override
  Widget build(BuildContext context) {

    final dashboard =
        context.watch<DashboardProvider>();

    final debitTxns = dashboard.transactions
        .where((t) =>
            t.type == TransactionType.debit)
        .toList()
      ..sort((a, b) =>
          b.date.compareTo(a.date));

    final recentDebits =
        debitTxns.take(4).toList();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            physics:
                const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [

                const AppHeader(),

                const SizedBox(height: 20),

                CreditDebitCards(
                  creditedAmount:
                      dashboard.totalCredit,
                  debitedAmount:
                      dashboard.totalDebit,
                ),

                const SizedBox(height: 26),

                if (recentDebits.isNotEmpty)
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,
                    children: [
                      const Text(
                        "Recent transactions",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight:
                              FontWeight.w700,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const AllDebitTransactionsScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          "See all",
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 14),

                if (recentDebits.isEmpty)
                  const Center(
                    child: Padding(
                      padding:
                          EdgeInsets.only(
                              top: 40),
                      child: Text(
                        "No expenses yet",
                        style: TextStyle(
                          color:
                              Colors.white54,
                        ),
                      ),
                    ),
                  )
                else
                  Column(
                    children:
                        recentDebits
                            .map((txn) {
                      return RecentDebitTransactionTile(
                        txn: txn,
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
