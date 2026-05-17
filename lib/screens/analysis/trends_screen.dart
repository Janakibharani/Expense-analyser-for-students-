import 'package:flutter/material.dart';
import '../../db/app_database.dart';
import '../../models/transaction_model.dart';

enum TrendFilter { day, week, month, year }
enum AnalysisFilter { day, week, month, year }
enum FlowType { expense, income }

class TrendsScreen extends StatefulWidget {
  const TrendsScreen({super.key});

  @override
  State<TrendsScreen> createState() => _TrendsScreenState();
}

class _TrendsScreenState extends State<TrendsScreen> {

  TrendFilter spendingFilter = TrendFilter.month;
  AnalysisFilter analysisFilter = AnalysisFilter.month;
  FlowType selectedFlow = FlowType.expense;
  
  List<_InsightItem> insights = [];


  double totalExpense = 0;
  double totalIncome = 0;

  List<_BarData> graphData = [];
  double analysisTotal = 0;

  
  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    await _loadSpendingFlow();
    await _loadAnalysisGraph();
    await _generateInsights();
  }
  Future<void> _generateInsights() async {

  final transactions =
      await AppDatabase.instance.getAllTransactions();

  if (transactions.isEmpty) {
    setState(() {
      insights = [
        _InsightItem(
          emoji: "✨",
          title: "No Insights Yet",
          message:
              "Start adding expenses to unlock smart insights",
        ),
      ];
    });
    return;
  }

  double totalExpense = 0;
  double totalIncome = 0;

  final Map<String, double> categorySpend = {};
  final Map<String, double> dailySpend = {};

  final now = DateTime.now();
  final todayKey =
      "${now.year}-${now.month}-${now.day}";

  for (final txn in transactions) {

    final dateKey =
        "${txn.date.year}-${txn.date.month}-${txn.date.day}";

    if (txn.isDebit) {
      totalExpense += txn.amount;

      categorySpend[txn.category?.name ?? "other"] =
          (categorySpend[txn.category?.name ?? "other"] ?? 0)
              + txn.amount;

      dailySpend[dateKey] =
          (dailySpend[dateKey] ?? 0) + txn.amount;
    }

    if (txn.isCredit) {
      totalIncome += txn.amount;
    }
  }

  final List<_InsightItem> generated = [];

  if (totalExpense > totalIncome) {
    generated.add(
      _InsightItem(
        emoji: "🚨",
        title: "Spending Higher Than Income",
        message:
            "Your expenses are exceeding income recently.",
      ),
    );
  }

  if (categorySpend.isNotEmpty) {
    final topCategory =
        categorySpend.entries.reduce(
            (a, b) => a.value > b.value ? a : b);

    generated.add(
      _InsightItem(
        emoji: "📊",
        title: "Top Spending Category",
        message:
            "${topCategory.key} takes most of your expenses.",
      ),
    );
  }

  if (dailySpend.isNotEmpty) {

    final values = dailySpend.values.toList();
    final avg =
        values.reduce((a, b) => a + b) / values.length;

    final todaySpend =
        dailySpend[todayKey] ?? 0;

    if (todaySpend > avg * 1.5) {
      generated.add(
        _InsightItem(
          emoji: "📈",
          title: "High Spend Today",
          message:
              "Today's spending is above your usual average.",
        ),
      );
    }

    if (todaySpend == 0) {
      generated.add(
        _InsightItem(
          emoji: "👏",
          title: "No Spending Today",
          message:
              "No expenses logged today — good control!",
        ),
      );
    }
  }

  if (totalIncome > totalExpense) {
    generated.add(
      _InsightItem(
        emoji: "💪",
        title: "Savings Positive",
        message:
            "You are maintaining a healthy income-expense balance.",
      ),
    );
  }

  setState(() {
    insights = generated.take(4).toList();
  });
}

  // ==============================
  // SPENDING FLOW LOGIC
  // ==============================

  Future<void> _loadSpendingFlow() async {

    final transactions =
        await AppDatabase.instance.getAllTransactions();

    final now = DateTime.now();

    DateTime start;
    DateTime end;

    switch (spendingFilter) {
      case TrendFilter.day:
        start = DateTime(now.year, now.month, now.day);
        end = start.add(const Duration(days: 1));
        break;
      case TrendFilter.week:
        final weekIndex = ((now.day - 1) ~/ 7);
        start = DateTime(now.year, now.month, weekIndex * 7 + 1);

        final weekEndDay = (weekIndex + 1) * 7;
        final lastDayOfMonth =
            DateTime(now.year, now.month + 1, 0).day;

        final safeEndDay =
            weekEndDay > lastDayOfMonth
              ? lastDayOfMonth
              : weekEndDay;

        end = DateTime(now.year, now.month, safeEndDay + 1);
        break;


      case TrendFilter.month:
        start = DateTime(now.year, now.month);
        end = DateTime(now.year, now.month + 1);
        break;

      case TrendFilter.year:
        start = DateTime(now.year);
        end = DateTime(now.year + 1);
        break;
    }

    double expense = 0;
    double income = 0;

    for (final txn in transactions) {
      if (txn.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
          txn.date.isBefore(end)) {

        if (txn.isDebit) expense += txn.amount;
        if (txn.isCredit) income += txn.amount;
      }
    }

    setState(() {
      totalExpense = expense;
      totalIncome = income;
    });
  }

  // ==============================
  // ANALYSIS GRAPH LOGIC
  // ==============================

  Future<void> _loadAnalysisGraph() async {

    final transactions =
        await AppDatabase.instance.getAllTransactions();

    if (transactions.isEmpty) {
      setState(() {
        graphData = [];
        analysisTotal = 0;
      });
      return;
    }

    final now = DateTime.now();
    final firstDate = transactions.last.date;

    final Map<String, double> bucket = {};
    double total = 0;

    for (final txn in transactions) {

      if (selectedFlow == FlowType.expense && !txn.isDebit) continue;
      if (selectedFlow == FlowType.income && !txn.isCredit) continue;

      String key;

      switch (analysisFilter) {

        case AnalysisFilter.day:
          key ="${txn.date.year}-${txn.date.month.toString().padLeft(2, '0')}-${txn.date.day.toString().padLeft(2, '0')}";

          
          break;

        case AnalysisFilter.week:
          final weekIndex = ((txn.date.day - 1) ~/ 7);
          key = "${txn.date.year}-${txn.date.month}-W$weekIndex";
          break;

        case AnalysisFilter.month:
         

          key = "${txn.date.year}-${txn.date.month.toString().padLeft(2, '0')}";

          break;

        case AnalysisFilter.year:
          key = "${txn.date.year}";
          break;
      }

      bucket[key] = (bucket[key] ?? 0) + txn.amount;
      total += txn.amount;
    }

    final List<_BarData> bars = [];

    bucket.forEach((key, value) {
      bars.add(_BarData(label: key, value: value));
    });

    bars.sort((a, b) {
      return a.label.compareTo(b.label);
    });

    setState(() {
      graphData = bars;
      analysisTotal = total;
    });
  }

  // ==============================
  // UI
  // ==============================

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F14),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // HEADER
              Row(
                children: const [
                  Icon(Icons.show_chart, color: Colors.white),
                  SizedBox(width: 8),
                  Text("Trends",
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white))
                ],
              ),

              const SizedBox(height: 24),

              _buildSpendingFlowCard(),

              const SizedBox(height: 28),

              _buildAnalysisCard(),
              const SizedBox(height: 28),
              _buildQuickInsightsCard(),

            ],
          ),
        ),
      ),
    );
  }

  // ==============================
  // SPENDING FLOW CARD
  // ==============================

  Widget _buildSpendingFlowCard() {

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF151A22), Color(0xFF1C2330)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Spending Flow",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
              PopupMenuButton<TrendFilter>(
                color: const Color(0xFF1E2530),
                icon: const Icon(Icons.more_vert,
                    color: Colors.white),
                onSelected: (value) async {
                  spendingFilter = value;
                  await _loadSpendingFlow();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                      value: TrendFilter.day,
                      child: Text("Day")),
                  PopupMenuItem(
                      value: TrendFilter.week,
                      child: Text("Week")),
                  PopupMenuItem(
                      value: TrendFilter.month,
                      child: Text("Month")),
                  PopupMenuItem(
                      value: TrendFilter.year,
                      child: Text("Year")),
                ],
              )
            ],
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: _miniCard(
                  label: "Expense",
                  amount: totalExpense,
                  active: selectedFlow == FlowType.expense,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3A1C71), Color(0xFFD76D77)],
                  ),
                  onTap: () async {
                    setState(() {
                      selectedFlow = FlowType.expense;
                    });
                    await _loadAnalysisGraph();
                    await _generateInsights();

                  },
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _miniCard(
                  label: "Income",
                  amount: totalIncome,
                  active: selectedFlow == FlowType.income,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
                  ),
                  onTap: () async {
                    setState(() {
                      selectedFlow = FlowType.income;
                    });
                    await _loadAnalysisGraph();
                    await _generateInsights();

                  },
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _miniCard({
    required String label,
    required double amount,
    required Gradient gradient,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: gradient,
          boxShadow: active
              ? [
                  BoxShadow(
                      color: Colors.white24,
                      blurRadius: 10)
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    color: Colors.white70)),
            const SizedBox(height: 10),
            Text("₹${amount.toStringAsFixed(0)}",
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white))
          ],
        ),
      ),
    );
  }

  // ==============================
  // ANALYSIS CARD
  // ==============================

  Widget _buildAnalysisCard() {

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF151A22), Color(0xFF1C2330)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            selectedFlow == FlowType.expense
                ? "Expense Analysis"
                : "Income Analysis",
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white),
          ),

          const SizedBox(height: 20),

          _buildFilterTabs(),

          const SizedBox(height: 20),

          _buildBarGraph(),
        ],
      ),
    );
  }
  Widget _buildQuickInsightsCard() {
  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(
        colors: [Color(0xFF151A22), Color(0xFF1C2330)],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        const Text(
          "✨ Quick Insights",
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white),
        ),

        const SizedBox(height: 6),

        const Text(
          "Smart suggestions based on your spending",
          style: TextStyle(
              fontSize: 12,
              color: Colors.white54),
        ),

        const SizedBox(height: 20),

        if (insights.isEmpty)
          const Text(
            "No insights available yet",
            style: TextStyle(color: Colors.white54),
          )
        else
          Column(
            children: insights.map((insight) {
              return Padding(
                padding:
                    const EdgeInsets.only(bottom: 14),
                child: Container(
                  padding:
                      const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(14),
                    color:
                        const Color(0xFF1A202A),
                  ),
                  child: Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [

                      Text(
                        insight.emoji,
                        style:
                            const TextStyle(fontSize: 18),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [

                            Text(
                              insight.title,
                              style:
                                  const TextStyle(
                                fontWeight:
                                    FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              insight.message,
                              style:
                                  const TextStyle(
                                fontSize: 13,
                                color:
                                    Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    ),
  );
}


  Widget _buildFilterTabs() {

    return Row(
      mainAxisAlignment:
          MainAxisAlignment.spaceBetween,
      children: AnalysisFilter.values.map((f) {

        final selected = f == analysisFilter;

        return Expanded(
          child: GestureDetector(
            onTap: () async {
              analysisFilter = f;
              await _loadAnalysisGraph();
              await _generateInsights();

            },
            child: Container(
              margin:
                  const EdgeInsets.symmetric(horizontal: 4),
              padding:
                  const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(12),
                gradient: selected
                    ? (selectedFlow ==
                            FlowType.expense
                        ? const LinearGradient(
                            colors: [
                                Color(0xFF3A1C71),
                                Color(0xFFD76D77)
                              ])
                        : const LinearGradient(
                            colors: [
                                Color(0xFF11998E),
                                Color(0xFF38EF7D)
                              ]))
                    : null,
                color: selected
                    ? null
                    : const Color(0xFF1A202A),
              ),
              child: Center(
                child: Text(
                  f.name.toUpperCase(),
                  style: const TextStyle(
                      color: Colors.white),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBarGraph() {

    if (graphData.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text("No data for selected period",
              style: TextStyle(color: Colors.white54)),
        ),
      );
    }

    final maxVal =
        graphData.map((e) => e.value).reduce(
            (a, b) => a > b ? a : b);

    return SizedBox(
      height: 240,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: graphData.length,
        itemBuilder: (context, index) {

          final data = graphData[index];
          final height =
              (data.value / maxVal) * 140;

          return Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.end,
              children: [

                Text(
                  "₹${data.value.toStringAsFixed(0)}",
                  style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 11),
                ),

                const SizedBox(height: 6),

                Container(
                  width: 24,
                  height: height.toDouble(),
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(8),
                    gradient: selectedFlow ==
                            FlowType.expense
                        ? const LinearGradient(
                            colors: [
                                Color(0xFF3A1C71),
                                Color(0xFFD76D77)
                              ])
                        : const LinearGradient(
                            colors: [
                                Color(0xFF11998E),
                                Color(0xFF38EF7D)
                              ]),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  data.label,
                  style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 11),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BarData {
  final String label;
  final double value;

  _BarData({required this.label, required this.value});
}
class _InsightItem {
  final String emoji;
  final String title;
  final String message;

  _InsightItem({
    required this.emoji,
    required this.title,
    required this.message,
  });
}
