import 'dart:math';
import 'package:flutter/material.dart';
import '../db/app_database.dart';
import '../models/transaction_model.dart';
import '../utils/expense_category.dart';

class CategoriesDonutSection extends StatefulWidget {
  final DateTime month;

  const CategoriesDonutSection({
    super.key,
    required this.month,
  });

  @override
  State<CategoriesDonutSection> createState() =>
      _CategoriesDonutSectionState();
}

class _CategoriesDonutSectionState
    extends State<CategoriesDonutSection>
    with SingleTickerProviderStateMixin {

  /// ================= MONTH DATA =================
  Map<ExpenseCategory, double> categoryTotals = {};
  ExpenseCategory? selectedCategory;

  /// ================= ALL TIME SUMMARY =================
  Map<ExpenseCategory, double> _allTotals = {};
  Map<ExpenseCategory, int> _allCounts = {};
  Map<ExpenseCategory, DateTime?> _lastDates = {};

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _loadData();
    _loadAllTimeSummary();
  }

  @override
  void didUpdateWidget(covariant CategoriesDonutSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.month != widget.month) {
      _loadData();
    }
  }

  /// ================= MONTH FILTER =================
  Future<void> _loadData() async {
    final transactions =
        await AppDatabase.instance.getAllTransactions();

    final filtered = transactions.where((txn) {
      return txn.type == TransactionType.debit &&
          txn.date.month == widget.month.month &&
          txn.date.year == widget.month.year;
    });

    final Map<ExpenseCategory, double> grouped = {};

    for (final txn in filtered) {
      final category = txn.category;
      if (category == null) continue;

      grouped[category] =
          (grouped[category] ?? 0) + txn.amount;
    }

    grouped.removeWhere((key, value) => value == 0);

    setState(() {
      categoryTotals = grouped;
      selectedCategory = null;
    });

    _controller.forward(from: 0);
  }

  double get total =>
      categoryTotals.values.fold(0, (a, b) => a + b);

  /// ================= ALL TIME SUMMARY =================
  Future<void> _loadAllTimeSummary() async {
    final transactions =
        await AppDatabase.instance.getAllTransactions();

    final Map<ExpenseCategory, double> totals = {};
    final Map<ExpenseCategory, int> counts = {};
    final Map<ExpenseCategory, DateTime?> lastDates = {};

    for (final c in ExpenseCategory.values) {
      totals[c] = 0;
      counts[c] = 0;
      lastDates[c] = null;
    }

    for (final txn in transactions) {
      if (txn.type != TransactionType.debit) continue;
      final category = txn.category;
      if (category == null) continue;

      totals[category] =
          (totals[category] ?? 0) + txn.amount;

      counts[category] =
          (counts[category] ?? 0) + 1;

      if (lastDates[category] == null ||
          txn.date.isAfter(lastDates[category]!)) {
        lastDates[category] = txn.date;
      }
    }

    setState(() {
      _allTotals = totals;
      _allCounts = counts;
      _lastDates = lastDates;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [

            /// ================= EXISTING SECTION =================
            if (categoryTotals.isNotEmpty) ...[
              const Text(
                "Categories",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 10),

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [

                  SizedBox(
                    width: 160,
                    height: 160,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [

                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) {
                            return CustomPaint(
                              size: const Size(160, 160),
                              painter: _DonutPainter(
                                data: categoryTotals,
                                total: total,
                                animationValue:
                                    _controller.value,
                                selectedCategory:
                                    selectedCategory,
                              ),
                            );
                          },
                        ),

                        Column(
                          mainAxisSize:
                              MainAxisSize.min,
                          children: [
                            const Text(
                              "Total spent",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white54,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "₹${total.toStringAsFixed(0)}",
                              style:
                                  const TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.w600,
                                color:
                                    Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 28),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children:
                          _buildCategoryPercentList(),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              const Text(
                "Where your money went",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight:
                      FontWeight.w600,
                  color: Colors.white70,
                ),
              ),

              const SizedBox(height: 16),

              ..._buildCategoryCards(),
            ],

            /// ================= NEW SECTION =================
            const SizedBox(height: 36),

            const Text(
              "Category summary",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 14),

            _buildCategorySummary(),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  /// ================= CATEGORY SUMMARY =================
  Widget _buildCategorySummary() {
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: ExpenseCategory.values.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: 16),
        itemBuilder: (context, index) {

          final category =
              ExpenseCategory.values[index];

          final totalAmount =
              _allTotals[category] ?? 0;

          final count =
              _allCounts[category] ?? 0;

          final lastDate =
              _lastDates[category];

          final avg =
              count == 0 ? 0 : totalAmount / count;

          final color =
              _categoryColor(category);

          return Container(
            width: 240,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0.25),
                  color.withOpacity(0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black
                      .withOpacity(0.35),
                  blurRadius: 10,
                  offset:
                      const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [

                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor:
                          color.withOpacity(0.35),
                      child: Text(
                        category.emoji,
                        style:
                            const TextStyle(
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      category.label,
                      style:
                          const TextStyle(
                        color: Colors.white,
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Text(
                  count == 0
                      ? "No spending yet"
                      : "₹${totalAmount.toStringAsFixed(0)}",
                  style:
                      const TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  count == 0
                      ? "Transactions: —"
                      : "$count transactions",
                  style:
                      const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  count == 0
                      ? "Avg spend: —"
                      : "Avg: ₹${avg.toStringAsFixed(0)}",
                  style:
                      const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  count == 0
                      ? "Last spend: —"
                      : "Last: ${_formatDate(lastDate)}",
                  style:
                      const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "—";
    final now = DateTime.now();
    final diff = now.difference(date).inDays;
    if (diff == 0) return "Today";
    if (diff == 1) return "Yesterday";
    return "${date.day}/${date.month}/${date.year}";
  }

  /// ================= EXISTING METHODS =================
  List<Widget> _buildCategoryPercentList() {
    final sorted =
        categoryTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.map((entry) {

      final percent =
          ((entry.value / total) * 100)
              .toStringAsFixed(0);

      final color = _categoryColor(entry.key);

      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              entry.key.name,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              "$percent%",
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildCategoryCards() {
    final sorted =
        categoryTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.map((entry) {

      final color = _categoryColor(entry.key);

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF141A21),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              _categoryIcon(entry.key),
              color: color,
              size: 20,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                entry.key.name,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                ),
              ),
            ),
            Text(
              "₹${entry.value.toStringAsFixed(0)}",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  IconData _categoryIcon(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return Icons.restaurant;
      case ExpenseCategory.travel:
        return Icons.flight;
      case ExpenseCategory.shopping:
        return Icons.shopping_cart;
      case ExpenseCategory.mobile:
        return Icons.phone_android;
      case ExpenseCategory.education:
        return Icons.school;
      case ExpenseCategory.health:
        return Icons.health_and_safety;
      case ExpenseCategory.entertainment:
        return Icons.movie;
      case ExpenseCategory.xerox:
        return Icons.print;
      case ExpenseCategory.transfer:
        return Icons.swap_horiz;
      default:
        return Icons.category;
    }
  }

  Color _categoryColor(ExpenseCategory category) {
    switch (category) {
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
        return const Color(0xFF2BBBAD);
      default:
        return Colors.grey;
    }
  }
}

/// ================= DONUT PAINTER =================
class _DonutPainter extends CustomPainter {

  final Map<ExpenseCategory, double> data;
  final double total;
  final double animationValue;
  final ExpenseCategory? selectedCategory;

  _DonutPainter({
    required this.data,
    required this.total,
    required this.animationValue,
    required this.selectedCategory,
  });

  @override
  void paint(Canvas canvas, Size size) {

    final center =
        Offset(size.width / 2, size.height / 2);

    final radius =
        min(size.width, size.height) / 2;

    final rect =
        Rect.fromCircle(center: center, radius: radius);

    double startAngle = -pi / 2;

    for (final entry in data.entries) {

      final sweepAngle =
          (entry.value / total) *
              2 *
              pi *
              animationValue;

      final paint = Paint()
        ..color =
            _getColor(entry.key)
                .withOpacity(
                    selectedCategory == null ||
                            selectedCategory ==
                                entry.key
                        ? 1
                        : 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        rect,
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }

    final holePaint = Paint()
      ..color = const Color(0xFF0B0F14)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
        center, radius - 24, holePaint);
  }

  Color _getColor(ExpenseCategory category) {
    switch (category) {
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
        return const Color(0xFF2BBBAD);
      default:
        return Colors.grey;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
