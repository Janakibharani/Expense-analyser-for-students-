import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../providers/dashboard_provider.dart';
import '../utils/period_type.dart';

class AppHeader extends StatefulWidget {
  const AppHeader({super.key});

  @override
  State<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<AppHeader> {
  PeriodType selectedPeriod = PeriodType.month;

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning 🌅";
    if (hour < 17) return "Good Afternoon ☀️";
    return "Good Evening 🌙";
  }

  String getPeriodLabel() {
    switch (selectedPeriod) {
      case PeriodType.year:
        return "This year";
      case PeriodType.all:
        return "All time";
      case PeriodType.month:
      default:
        return "This month";
    }
  }

  String _monthName(int m) {
    const months = [
      "Jan","Feb","Mar","Apr","May","Jun",
      "Jul","Aug","Sep","Oct","Nov","Dec"
    ];
    return months[m - 1];
  }

  String getPeriodSubtitle(PeriodType type) {
    final now = DateTime.now();

    if (type == PeriodType.month) {
      final endDay =
          DateTime(now.year, now.month + 1, 0).day;
      return "01 ${_monthName(now.month)} ${now.year} - "
             "$endDay ${_monthName(now.month)} ${now.year}";
    }

    if (type == PeriodType.year) {
      return "01 Jan ${now.year} - 31 Dec ${now.year}";
    }

    return "∞";
  }

  void showPeriodSelector() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.55),
      builder: (_) => Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding:
              const EdgeInsets.only(top: 120, right: 20),
          child: Material(
            color: const Color(0xFF1A1F26),
            borderRadius:
                BorderRadius.circular(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children:
                  PeriodType.values.map((type) {
                return InkWell(
                  onTap: () {
                    setState(() =>
                        selectedPeriod = type);

                    DashboardProvider.instance
                        .setPeriod(type);

                    Navigator.pop(context);
                  },
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          type ==
                                  PeriodType.month
                              ? "Month"
                              : type ==
                                      PeriodType.year
                                  ? "Year"
                                  : "All Time",
                          style:
                              const TextStyle(
                            color: Colors.white,
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          getPeriodSubtitle(type),
                          style:
                              const TextStyle(
                            color: Colors.white54,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        crossAxisAlignment:
            CrossAxisAlignment.center,
        children: [

          /// LEFT SIDE (UNCHANGED CONTENT)
          Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const Text(
                "Hey Madhu 👋",
                style: TextStyle(
                    fontSize: 26,
                    fontWeight:
                        FontWeight.w700,
                    color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                getGreeting(),
                style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 14),
              ),
            ],
          ),

          /// RIGHT SIDE PERIOD CHIP
          GestureDetector(
            onTap: showPeriodSelector,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12),
              decoration: BoxDecoration(
                gradient:
                    const LinearGradient(
                  colors: [
                    Color(0xFF1E2530),
                    Color(0xFF121820),
                  ],
                ),
                borderRadius:
                    BorderRadius.circular(
                        16),
                border: Border.all(
                  color: Colors.white
                      .withOpacity(0.06),
                ),
              ),
              child: Row(
                mainAxisSize:
                    MainAxisSize.min,
                children: [
                  const Icon(
                      Iconsax.calendar_tick,
                      size: 18,
                      color:
                          Colors.white70),
                  const SizedBox(
                      width: 8),
                  Text(
                    getPeriodLabel(),
                    style:
                        const TextStyle(
                      color:
                          Colors.white,
                      fontWeight:
                          FontWeight.w500,
                    ),
                  ),
                  const SizedBox(
                      width: 6),
                  const Icon(
                      Icons
                          .keyboard_arrow_down_rounded,
                      color:
                          Colors.white70,
                      size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}