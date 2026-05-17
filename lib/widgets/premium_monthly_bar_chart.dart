import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/monthly_expense_data.dart';

class PremiumMonthlyBarChart extends StatefulWidget {

  final List<MonthlyExpenseData> data;
  final Function(DateTime selectedMonth) onMonthSelected;

  const PremiumMonthlyBarChart({
    super.key,
    required this.data,
    required this.onMonthSelected,
  });

  @override
  State<PremiumMonthlyBarChart> createState() =>
      _PremiumMonthlyBarChartState();
}

class _PremiumMonthlyBarChartState
    extends State<PremiumMonthlyBarChart> {

  final ScrollController _scrollController =
      ScrollController();

  int selectedIndex = -1;

  double maxAmount = 0;

  @override
  void initState() {
    super.initState();

    if (widget.data.isNotEmpty) {
      maxAmount = widget.data
          .map((e) => e.total)
          .reduce(max);
    }

    _selectCurrentMonth();
  }

  void _selectCurrentMonth() {

    final now = DateTime.now();

    final index = widget.data.indexWhere((e) =>
        e.month.month == now.month &&
        e.month.year == now.year);

    if (index != -1) {
      selectedIndex = index;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToIndex(index);
      });
    }
  }

  void _scrollToIndex(int index) {
    const itemWidth = 70.0;
    final offset = index * itemWidth;

    _scrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {

    return SizedBox(
      height: 220,
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(
            widget.data.length,
            (index) =>
                _buildBar(widget.data[index], index),
          ),
        ),
      ),
    );
  }

  Widget _buildBar(
      MonthlyExpenseData item,
      int index,
      ) {

    const double barWidth = 28;
    const double spacing = 42;

    final heightFactor =
        item.total == 0
            ? 0.05
            : item.total / maxAmount;

    final barHeight = 160 * heightFactor;

    final isSelected =
        selectedIndex == index;

    return GestureDetector(
      onTap: () {

        setState(() {
          selectedIndex = index;
        });

        widget.onMonthSelected(item.month);
      },
      child: Padding(
        padding: const EdgeInsets.only(
          left: 24,
          right: spacing - 24,
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.end,
          children: [

            if (item.total > 0)
              Text(
                "₹${item.total.toStringAsFixed(0)}",
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : Colors.white54,
                  fontSize: 10,
                ),
              ),

            const SizedBox(height: 6),

            AnimatedContainer(
              duration:
                  const Duration(milliseconds: 400),
              width: barWidth,
              height: barHeight,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isSelected
                      ? [
                          const Color(0xFF8E2DE2),
                          const Color(0xFF4A00E0),
                        ]
                      : [
                          const Color(0xFF3A3A3A),
                          const Color(0xFF1C1C1C),
                        ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius:
                    BorderRadius.circular(16),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.purple
                              .withOpacity(0.4),
                          blurRadius: 18,
                        )
                      ]
                    : [],
              ),
            ),

            const SizedBox(height: 12),

            Text(
              DateFormat("MMM")
                  .format(item.month),
              style: TextStyle(
                color: isSelected
                    ? Colors.white
                    : Colors.white38,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
