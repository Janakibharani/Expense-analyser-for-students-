import 'package:flutter/material.dart';

import '../services/sms_engine.dart';
import 'dashboard/dashboard_screen.dart';
import 'analysis/analysis_screen.dart';
import 'views/views_screen.dart';
import '../widgets/bottom_nav_bar.dart';
import 'add_expense/add_expense_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int currentIndex = 0;

  /// ✅ SETTINGS PAGE REMOVED
  final List<Widget> pages = const [
    DashboardScreen(),   // 0 - Home
    AnalysisScreen(),    // 1 - Analysis
    SizedBox(),          // 2 - Add (handled separately)
    ViewsScreen(),       // 3 - Views
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      SmsEngine.instance.init();
    });
  }

  void _handleNavigation(int index) {
    if (index == 2) {
      // ✅ Add tapped → Navigate (NO CHANGE)
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AddExpenseScreen(),
        ),
      );
      return;
    }

    setState(() => currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: BottomNavBar(
        currentIndex: currentIndex,
        onTap: _handleNavigation,
      ),
    );
  }
}