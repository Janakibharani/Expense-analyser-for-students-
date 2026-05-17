import 'dart:math';
import 'package:flutter/material.dart';

class BudgetCircularChart extends StatefulWidget {
  final double spentAmount;
  final double budgetAmount;
  final String monthName;
  final double safePerDay;

  const BudgetCircularChart({
    super.key,
    required this.spentAmount,
    required this.budgetAmount,
    required this.monthName,
    required this.safePerDay,
  });

  @override
  State<BudgetCircularChart> createState() =>
      _BudgetCircularChartState();
}

class _BudgetCircularChartState
    extends State<BudgetCircularChart>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _animation;

  double get percentage {
    if (widget.budgetAmount == 0) return 0;
    return (widget.spentAmount / widget.budgetAmount) * 100;
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _animation = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant BudgetCircularChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final percent = percentage;

    return Column(
      children: [

        /// TIME CONTEXT
        Text(
          "Spent in ${widget.monthName}",
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 14,
          ),
        ),

        const SizedBox(height: 20),

        SizedBox(
          width: 220,
          height: 220,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {

              return CustomPaint(
                painter: _RingPainter(
                  progress:
                      (percent / 100) * _animation.value,
                  percentage: percent,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      /// SPENT AMOUNT
                      Text(
                        "₹${widget.spentAmount.toStringAsFixed(0)}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      /// PERCENTAGE TEXT
                      Text(
                        "${percent.toStringAsFixed(0)}%",
                        style: TextStyle(
                          color: percent <= 80
                              ? Colors.greenAccent
                              : percent <= 100
                                  ? Colors.orangeAccent
                                  : Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 20),

        /// SAFE TO SPEND
        Text(
          widget.safePerDay > 0
              ? "Safe to spend per day: ₹${widget.safePerDay.toStringAsFixed(0)}"
              : "Safe to spend per day: ₹0",
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

/// =========================
/// RING PAINTER
/// =========================

class _RingPainter extends CustomPainter {

  final double progress; // can exceed 1.0
  final double percentage;

  _RingPainter({
    required this.progress,
    required this.percentage,
  });

  @override
  void paint(Canvas canvas, Size size) {

    final center =
        Offset(size.width / 2, size.height / 2);

    final radius =
        min(size.width, size.height) / 2;

    final ringRadius = radius - 16;

    /// BASE RING
    final basePaint = Paint()
      ..color = const Color(0xFF1E2530)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16;

    canvas.drawCircle(center, ringRadius, basePaint);

    /// PROGRESS RING
    final sweepAngle =
        2 * pi * progress; // NOT CLAMPED

    final rect =
        Rect.fromCircle(center: center, radius: ringRadius);

    final paint = Paint()
      ..shader = _gradient(rect) // FIXED
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      -pi / 2,
      sweepAngle,
      false,
      paint,
    );

    /// Overspend glow
    if (percentage > 100) {
      final glowPaint = Paint()
        ..color = Colors.redAccent.withOpacity(0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22;

      canvas.drawCircle(center, ringRadius, glowPaint);
    }
  }

  /// GRADIENT LOGIC
  Shader _gradient(Rect rect) {

    if (percentage <= 50) {
      return const LinearGradient(
        colors: [Color(0xFF2196F3), Color(0xFF00BCD4)],
      ).createShader(rect);
    }

    if (percentage <= 80) {
      return const LinearGradient(
        colors: [Color(0xFF2196F3), Color(0xFFFF9800)],
      ).createShader(rect);
    }

    if (percentage <= 100) {
      return const LinearGradient(
        colors: [Color(0xFFFF9800), Color(0xFFE53935)],
      ).createShader(rect);
    }

    return const LinearGradient(
      colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
    ).createShader(rect);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}