import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/app_database.dart';

import 'trends_screen.dart';
import 'categories_screen.dart';
import 'add_budget_screen.dart';
import 'widgets/budget_circular_chart.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {

  String selectedType = "month"; // week | month | year

  Future<BudgetModel?> _getSelectedBudget() async {
    return await AppDatabase.instance
        .getLatestBudgetByType(selectedType);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0F14),
        elevation: 0,
        title: Row(
          children: const [
            Icon(Icons.analytics_rounded, size: 22),
            SizedBox(width: 8),
            Text("Analysis"),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// TOP CARDS
              Row(
                children: [
                  Expanded(
                    child: _InsightCard(
                      title: "Trends",
                      icon: Icons.auto_graph_rounded,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7F00FF), Color(0xFFE100FF)],
                      ),
                      
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TrendsScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _InsightCard(
                      title: "Categories",
                      icon: Icons.pie_chart_rounded,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CategoriesScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              /// 🔥 DYNAMIC BUDGET SECTION
              FutureBuilder<BudgetModel?>(
                future: _getSelectedBudget(),
                builder: (context, snapshot) {

                  if (!snapshot.hasData || snapshot.data == null) {
                    return Column(
                      children: [
                        BudgetCircularChart(
                          spentAmount: 0,
                          budgetAmount: 0,
                          monthName: DateFormat('MMMM')
                              .format(DateTime.now()),
                          safePerDay: 0,
                        ),
                        const SizedBox(height: 30),
                        _buildNoBudgetCard(),
                      ],
                    );
                  }

                  final budget = snapshot.data!;

                  return FutureBuilder<double>(
                    future: AppDatabase.instance
                        .getSpentForRange(
                            budget.startDate,
                            budget.endDate),
                    builder: (context, spentSnapshot) {

                      final spent = spentSnapshot.data ?? 0;

                      /// SAFE PER DAY CALCULATION
                      final now = DateTime.now();

                      final totalDays =
                          budget.endDate
                              .difference(budget.startDate)
                              .inDays + 1;

                      final daysPassed =
                          now.difference(budget.startDate)
                              .inDays + 1;

                      final remainingDays =
                          totalDays - daysPassed;

                      final remainingAmount =
                          budget.amount - spent;

                      double safePerDay = 0;

                      if (remainingAmount > 0 &&
                          remainingDays > 0) {
                        safePerDay =
                            remainingAmount /
                                remainingDays;
                      }

                      return Column(
                        children: [
                          BudgetCircularChart(
                            spentAmount: spent,
                            budgetAmount: budget.amount,
                            monthName: DateFormat('MMMM')
                                .format(budget.startDate),
                            safePerDay: safePerDay,
                          ),
                          const SizedBox(height: 30),
                          _buildBudgetSummaryCard(
                              budget, spent),
                        ],
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  /// ───────── NO BUDGET CARD ─────────

  Widget _buildNoBudgetCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F26),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Text(
            "No Budget Set?",
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 10),

          const Text(
            "Setting a budget helps you stay in control.",
            style: TextStyle(color: Colors.white54),
          ),

          const SizedBox(height: 20),

          Center(
            child: GestureDetector(
              onTap: () async {
                final result =
                    await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const AddBudgetScreen(),
                  ),
                );

                if (result == true) {
                  setState(() {});
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 30, vertical: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF8E2DE2),
                      Color(0xFFFF00CC)
                    ],
                  ),
                  borderRadius:
                      BorderRadius.circular(20),
                ),
                child: const Text(
                  "Set Up Budget",
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ───────── BUDGET SUMMARY CARD ─────────

  Widget _buildBudgetSummaryCard(
      BudgetModel budget,
      double spent,
      ) {

    final remaining =
        budget.amount - spent;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F26),
        borderRadius:
            BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [

          /// HEADER
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Your Budget",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight:
                        FontWeight.w600),
              ),
              GestureDetector(
                onTap: () async {
                  final result =
                      await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const AddBudgetScreen(),
                    ),
                  );

                  if (result == true) {
                    setState(() {});
                  }
                },
                child: const Icon(
                    Icons.edit,
                    color: Colors.white54),
              )
            ],
          ),

          const SizedBox(height: 20),

          /// CAPSULE FILTER
          Row(
            children: ["week", "month", "year"]
                .map((type) {

              final isSelected =
                  selectedType == type;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedType = type;
                    });
                  },
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(
                            horizontal: 4),
                    padding:
                        const EdgeInsets.symmetric(
                            vertical: 10),
                    decoration:
                        BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(
                              12),
                      color: isSelected
                          ? Colors.white24
                          : const Color(
                              0xFF1A202A),
                    ),
                    child: Center(
                      child: Text(
                        type.toUpperCase(),
                        style:
                            const TextStyle(
                                color: Colors
                                    .white),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),

          const Text("Budget",
              style:
                  TextStyle(color: Colors.white54)),
          const SizedBox(height: 6),
          Text(
              "₹${budget.amount.toStringAsFixed(0)}",
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight:
                      FontWeight.bold)),

          const SizedBox(height: 16),

          const Text("Total Spent",
              style:
                  TextStyle(color: Colors.white54)),
          const SizedBox(height: 6),
          Text("₹${spent.toStringAsFixed(0)}",
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight:
                      FontWeight.bold)),

          const SizedBox(height: 16),

          const Text("Available Budget",
              style:
                  TextStyle(color: Colors.white54)),
          const SizedBox(height: 6),
          Text(
            "₹${remaining.toStringAsFixed(0)}",
            style: TextStyle(
                color: remaining < 0
                    ? Colors.redAccent
                    : Colors.greenAccent,
                fontSize: 18,
                fontWeight:
                    FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

/// INSIGHT CARD

class _InsightCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Gradient gradient;
  final VoidCallback onTap;

  const _InsightCard({
    required this.title,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 90,
        padding:
            const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius:
              BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: Colors.white,
                size: 24),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}