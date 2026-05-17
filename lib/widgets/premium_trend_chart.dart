import 'dart:math';
import 'package:flutter/material.dart';
import '../models/trend_data.dart';

class PremiumTrendChart extends StatefulWidget {
  final List<TrendData> data;

  const PremiumTrendChart({
    super.key,
    required this.data,
  });

  @override
  State<PremiumTrendChart> createState() =>
      _PremiumTrendChartState();
}

class _PremiumTrendChartState
    extends State<PremiumTrendChart> {

  final ScrollController _scrollController =
      ScrollController();

  int selectedIndex = -1;

  double visibleMax = 0;

  static const double barWidth = 26;
  static const double barSpacing = 24;

  bool _initialized = false;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(() {
      _calculateVisibleMax();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // ✅ Safe place to use MediaQuery
    if (!_initialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _calculateVisibleMax();
      });
      _initialized = true;
    }
  }

  void _calculateVisibleMax() {

    if (!mounted || widget.data.isEmpty) return;

    final screenWidth =
        MediaQuery.of(context).size.width;

    final firstVisibleIndex =
        (_scrollController.offset /
                (barWidth + barSpacing))
            .floor()
            .clamp(0, widget.data.length - 1);

    final visibleCount =
        (screenWidth /
                (barWidth + barSpacing))
            .ceil();

    final lastVisibleIndex =
        min(firstVisibleIndex + visibleCount,
            widget.data.length - 1);

    double maxValue = 0;

    for (int i = firstVisibleIndex;
        i <= lastVisibleIndex;
        i++) {
      maxValue =
          max(maxValue, widget.data[i].amount);
    }

    if (maxValue <= 0) maxValue = 10;

    if (visibleMax != maxValue) {
      setState(() {
        visibleMax = maxValue;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return LayoutBuilder(
      builder: (context, constraints) {

        final chartHeight = constraints.maxHeight;

        return Row(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [

            /// Y AXIS (FIXED)
            SizedBox(
              width: 50,
              child: _buildYAxis(),
            ),

            /// SCROLLABLE BARS
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                scrollDirection:
                    Axis.horizontal,
                physics:
                    const BouncingScrollPhysics(),
                child: Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.end,
                  children: List.generate(
                    widget.data.length,
                    (index) =>
                        _buildBar(index, chartHeight),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildYAxis() {

    final step = visibleMax / 4;

    return Column(
      mainAxisAlignment:
          MainAxisAlignment.spaceBetween,
      children: List.generate(5, (i) {

        final value =
            (visibleMax - (step * i));

        return Text(
          value.toStringAsFixed(0),
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
          ),
        );
      }),
    );
  }

  Widget _buildBar(
      int index,
      double chartHeight,
      ) {

    final item = widget.data[index];

    final barHeight =
        (item.amount / visibleMax) *
            (chartHeight * 0.75);

    final isSelected =
        selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
      },
      child: Padding(
        padding: const EdgeInsets.only(
            right: barSpacing),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.end,
          children: [

            /// BAR
            AnimatedContainer(
              duration:
                  const Duration(milliseconds: 250),
              width: barWidth,
              height: barHeight,
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.blueAccent
                    : Colors.blue,
                borderRadius:
                    BorderRadius.circular(8),
              ),
            ),

            const SizedBox(height: 8),

            /// LABEL
            SizedBox(
              width: barWidth + 10,
              child: Text(
                item.label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white70,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
