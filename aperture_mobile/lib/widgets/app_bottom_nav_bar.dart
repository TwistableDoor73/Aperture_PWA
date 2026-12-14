import 'dart:ui';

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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xCC17212B),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.10),
                  const Color(0xCC17212B),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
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
