import 'dart:ui';

import 'package:flutter/material.dart';

class ApertureWordmark extends StatelessWidget {
  const ApertureWordmark({
    super.key,
    this.size = 32,
    this.blur = false,
    this.center = true,
  });

  final double size;
  final bool blur;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      'APERTURE',
      textAlign: center ? TextAlign.center : TextAlign.left,
      style: TextStyle(
        color: const Color(0xFFF0F6FC),
        fontSize: size,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.6,
      ),
    );

    if (!blur) {
      return text;
    }

    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 1.8, sigmaY: 1.8),
      child: text,
    );
  }
}
