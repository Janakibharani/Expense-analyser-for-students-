import 'package:flutter/material.dart';

class BottomNavBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {

  int? _tempIndex;

  @override
  Widget build(BuildContext context) {

    final displayIndex = _tempIndex ?? widget.currentIndex;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0B0F14),
      ),
      child: BottomNavigationBar(
        currentIndex: displayIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white54,
        showUnselectedLabels: true,
        onTap: (index) async {

          // 🔥 If Add tab tapped
          if (index == 2) {

            // Show same highlight animation
            setState(() {
              _tempIndex = 2;
            });

            // Small delay for indicator slide animation
            await Future.delayed(
              const Duration(milliseconds: 180),
            );

            // Reset temporary highlight
            setState(() {
              _tempIndex = null;
            });

            // Call original navigation logic
            widget.onTap(index);

          } else {
            widget.onTap(index);
          }
        },
        items: [
          _buildItem(Icons.home, 'Home', 0, displayIndex),
          _buildItem(Icons.bar_chart, 'Analysis', 1, displayIndex),
          _buildItem(Icons.add, 'Add', 2, displayIndex),
          _buildItem(Icons.grid_view_rounded, 'Views', 3, displayIndex),
        ],
      ),
    );
  }

  BottomNavigationBarItem _buildItem(
    IconData icon,
    String label,
    int index,
    int displayIndex,
  ) {
    final bool isSelected = displayIndex == index;

    return BottomNavigationBarItem(
      icon: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        child: Icon(
          icon,
          size: 24,
          color: isSelected
              ? Colors.white
              : Colors.white54,
        ),
      ),
      label: label,
    );
  }
}