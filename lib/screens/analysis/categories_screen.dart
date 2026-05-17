import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/monthly_expense_data.dart';
import '../../services/monthly_expense_service.dart';
import '../../widgets/premium_monthly_bar_chart.dart';
import '../../widgets/categories_donut_section.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() =>
      _CategoriesScreenState();
}

class _CategoriesScreenState
    extends State<CategoriesScreen> {

  DateTime? activeMonth;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0F14),
        elevation: 0,
        title: const Text(
          "All Transactions",
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            const SizedBox(height: 12),

            /// =========================
            /// 🔥 MONTHLY PREMIUM BAR CHART
            /// =========================
            Padding(
              padding:
                  const EdgeInsets.symmetric(
                      horizontal: 16),
              child: FutureBuilder<
                  List<MonthlyExpenseData>>(
                future: MonthlyExpenseService
                    .getMonthlyExpenses(),
                builder:
                    (context, snapshot) {

                  if (!snapshot.hasData) {
                    return const SizedBox(
                      height: 220,
                      child: Center(
                        child:
                            CircularProgressIndicator(),
                      ),
                    );
                  }

                  final data =
                      snapshot.data!;

                  if (data.isEmpty) {
                    return const SizedBox(
                      height: 220,
                      child: Center(
                        child: Text(
                          "No transactions yet",
                          style: TextStyle(
                              color:
                                  Colors.white38),
                        ),
                      ),
                    );
                  }

                  /// 🔥 DEFAULT SELECT CURRENT MONTH
                  activeMonth ??= DateTime.now();

                  return PremiumMonthlyBarChart(
                    data: data,
                    onMonthSelected:
                        (selectedMonth) {

                      setState(() {
                        activeMonth =
                            selectedMonth;
                      });
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 28),

            /// =========================
            /// 🔥 DONUT CATEGORIES SECTION
            /// =========================
            if (activeMonth != null)
              Expanded(
                child: CategoriesDonutSection(
                  month: activeMonth!,
                ),
              )
            else
              const Expanded(
                child: Center(
                  child: Text(
                    "Select a month",
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
