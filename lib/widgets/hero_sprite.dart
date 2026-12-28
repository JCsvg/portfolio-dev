import 'package:flutter/material.dart';

import '../city/hero.dart';

/// O personagem parado, de frente, fora do mapa.
class HeroSprite extends StatelessWidget {
  const HeroSprite({super.key, required this.width});
  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width * heroHeight / heroWidth),
    painter: const _Painter(),
  );
}

class _Painter extends CustomPainter {
  const _Painter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / heroWidth);
    paintHeroFrame(canvas);
  }

  @override
  bool shouldRepaint(_Painter old) => false;
}
