import 'package:flutter/material.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: const Color(0xFF1C262E).withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2B3540)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _item(Icons.home_rounded, 0),
            _item(Icons.search_rounded, 1),
            _item(Icons.chat_bubble_outline_rounded, 2),
            _item(Icons.person_rounded, 3),
            _item(Icons.sensors_rounded, 4),
          ],
        ),
      ),
    );
  }

  Widget _item(IconData icon, int index) {
    final selected = index == currentIndex;
    return IconButton(
      onPressed: () => onTap(index),
      icon: Icon(
        icon,
        size: 27,
        color: selected ? const Color(0xFFF0F6FC) : const Color(0xFF8B949E),
      ),
    );
  }
}
