import 'package:flutter/material.dart';
import '../db/app_database.dart';

enum BudgetView { week, month, year }

class YourBudgetCard extends StatefulWidget {
  const YourBudgetCard({super.key});

  @override
  State<YourBudgetCard> createState() => _YourBudgetCardState();
}

class _YourBudgetCardState extends State<YourBudgetCard>
    with SingleTickerProviderStateMixin {

  BudgetView selectedView = BudgetView.month;

  double budgetAmount = 0;
  double totalSpent = 0;

  @override
  void initState() {
    super.initState();
    _loadBudget();
  }

  Future<void> _loadBudget() async {

    final now = DateTime.now();
    DateTime start;
    DateTime end;
    String type;

    switch (selectedView) {

      case BudgetView.week:
        final weekIndex = ((now.day - 1) ~/ 7);
        start = DateTime(now.year, now.month, weekIndex * 7 + 1);
        end = DateTime(now.year, now.month, (weekIndex + 1) * 7 + 1);
        type = "week";
        break;

      case BudgetView.month:
        start = DateTime(now.year, now.month);
        end = DateTime(now.year, now.month + 1);
        type = "month";
        break;

      case BudgetView.year:
        start = DateTime(now.year);
        end = DateTime(now.year + 1);
        type = "year";
        break;
    }

    final budget =
        await AppDatabase.instance.getLatestBudgetByType(type);

    if (budget == null) return;

    final spent =
        await AppDatabase.instance.getSpentForRange(start, end);

    setState(() {
      budgetAmount = budget.amount;
      totalSpent = spent;
    });
  }

  double get percent =>
      budgetAmount == 0 ? 0 : (totalSpent / budgetAmount);

  double get remaining =>
      (budgetAmount - totalSpent) < 0
          ? 0
          : (budgetAmount - totalSpent);

  int get remainingDays {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month + 1);
    return end.difference(now).inDays;
  }

  double get safePerDay {
    if (remaining <= 0) return 0;
    if (remainingDays <= 0) return 0;
    return remaining / remainingDays;
  }

  @override
  Widget build(BuildContext context) {

    final p = percent;
    final percentage = (p * 100);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF151A22), Color(0xFF1C2330)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// TITLE ROW
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Your Budget",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white),
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white54),
                onPressed: () {
                  Navigator.pushNamed(context, "/setupBudget");
                },
              )
            ],
          ),

          const SizedBox(height: 20),

          _buildToggle(),

          const SizedBox(height: 24),

          _buildRing(percentage),

          const SizedBox(height: 20),

          Text(
            "Safe to spend per day: ₹${safePerDay.toStringAsFixed(0)}",
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildToggle() {
    return Row(
      children: BudgetView.values.map((v) {

        final selected = v == selectedView;

        return Expanded(
          child: GestureDetector(
            onTap: () async {
              setState(() {
                selectedView = v;
              });
              await _loadBudget();
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: selected
                    ? const Color(0xFF2A3140)
                    : const Color(0xFF1A202A),
              ),
              child: Center(
                child: Text(
                  v.name.toUpperCase(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRing(double percentage) {

    final over = percentage > 100;

    final color = over
        ? Colors.red
        : percentage > 80
        ? Colors.orange
        : Colors.blue;

    return Center(
      child: SizedBox(
        height: 200,
        width: 200,
        child: Stack(
          alignment: Alignment.center,
          children: [

            CircularProgressIndicator(
              value: (percentage / 100).clamp(0, 1),
              strokeWidth: 14,
              backgroundColor: Colors.grey.shade800,
              valueColor:
              AlwaysStoppedAnimation<Color>(color),
            ),

            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "₹${totalSpent.toStringAsFixed(0)}",
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  "${percentage.toStringAsFixed(0)}%",
                  style: TextStyle(
                    color: over
                        ? Colors.red
                        : Colors.green,
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}