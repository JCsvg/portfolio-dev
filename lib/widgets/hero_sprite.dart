import 'package:flutter/material.dart';

import '../city/city_map.dart';
import '../city/hero.dart';

/// O personagem parado, fora do mapa. [width] é a largura do quadro de 64.
class HeroSprite extends StatelessWidget {
  const HeroSprite({super.key, required this.width, this.facing = Facing.front});
  final double width;
  final Facing facing;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(width),
    painter: _Painter(facing, Offset.zero & const Size(64, 64)),
  );
}

/// Só a cabeça, para o canto da página.
class HeroHead extends StatelessWidget {
  const HeroHead({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: const _Painter(Facing.front, heroHead),
  );
}

class _Painter extends CustomPainter {
  const _Painter(this.facing, this.crop);
  final Facing facing;
  final Rect crop;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / crop.width);
    canvas.translate(-crop.left, -crop.top);
    paintHeroFrame(canvas, facing: facing);
  }

  @override
  bool shouldRepaint(_Painter old) => old.facing != facing;
}
