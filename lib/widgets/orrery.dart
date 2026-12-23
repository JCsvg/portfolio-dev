import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'pixel_loop.dart';

/// Sistema Solar do mapa: céu recortado sobre a torre, Sol e seis planetas em
/// órbita, em blocos de 4 px como o resto do cenário.
class Orrery extends StatelessWidget {
  const Orrery({super.key});
  static const size = Size(176, 104);
  @override
  Widget build(BuildContext context) => PixelLoop(
    stepMs: 140,
    builder: (tick) => CustomPaint(size: size, painter: OrreryPainter(tick)),
  );
}

/// Órbita em blocos (raio x, raio y), fase inicial, passo por quadro e tamanho.
const orbits = [
  (rx: 5.5, ry: 2.5, phase: .9, speed: .150, color: 0xffc9c3bd, size: 1),
  (rx: 8.0, ry: 4.0, phase: 3.6, speed: .100, color: 0xffffc46b, size: 2),
  (rx: 11.0, ry: 5.5, phase: 5.4, speed: .072, color: 0xff57b6ff, size: 3),
  (rx: 13.5, ry: 7.0, phase: 2.2, speed: .055, color: 0xffff6a4d, size: 2),
  (rx: 16.5, ry: 9.0, phase: .2, speed: .030, color: 0xffd9a066, size: 4),
  (rx: 20.0, ry: 11.0, phase: 4.3, speed: .018, color: 0xffefd58a, size: 3),
];

class OrreryPainter extends CustomPainter {
  const OrreryPainter(this.tick);
  final int tick;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(4);
    final brush = Paint()..isAntiAlias = false;
    void rect(num x, num y, num w, num h, Color color) => canvas.drawRect(
      Rect.fromLTWH(
        x.roundToDouble(),
        y.roundToDouble(),
        w.toDouble(),
        h.toDouble(),
      ),
      brush..color = color,
    );
    const cx = 22.0, cy = 13.0;
    // Céu: elipse em degraus, com borda escura.
    for (var y = 0; y < 26; y++) {
      final d = (y + .5 - cy) / 13;
      final half = (22 * math.sqrt(math.max(0, 1 - d * d))).round();
      rect(cx - half, y, half * 2, 1, const Color(0xff161733));
      if (half > 1 && y > 0 && y < 25) {
        rect(cx - half + 1, y, half * 2 - 2, 1, const Color(0xff0c1236));
      }
    }
    for (final (i, star) in const [
      (7, 6),
      (14, 2),
      (33, 3),
      (39, 10),
      (4, 15),
      (37, 19),
      (12, 22),
      (28, 23),
    ].indexed) {
      final lit = (tick + i * 5) % 17 > 3;
      rect(
        star.$1,
        star.$2,
        1,
        1,
        lit ? const Color(0xfff2f4ff) : const Color(0xff55609f),
      );
    }
    // Órbitas em linha contínua, com meio bloco de espessura.
    for (final (i, orbit) in orbits.indexed) {
      final color = Color(i.isEven ? 0xff4a5ab0 : 0xff35418a);
      final steps = (orbit.rx * 14).round();
      for (var k = 0; k < steps; k++) {
        final a = k * 2 * math.pi / steps;
        brush.color = color;
        canvas.drawRect(
          Rect.fromLTWH(
            ((cx + math.cos(a) * orbit.rx) * 2).floor() / 2,
            ((cy + math.sin(a) * orbit.ry) * 2).floor() / 2,
            .5,
            .5,
          ),
          brush,
        );
      }
    }
    void planet(int i) {
      final o = orbits[i];
      final a = o.phase + tick * o.speed;
      final x = (cx + math.cos(a) * o.rx - o.size / 2).roundToDouble();
      final y = (cy + math.sin(a) * o.ry - o.size / 2).roundToDouble();
      final color = Color(o.color);
      if (o.size > 2) {
        // Cantos cortados para parecer esfera.
        rect(x + 1, y, o.size - 2, o.size, color);
        rect(x, y + 1, o.size, o.size - 2, color);
      } else {
        rect(x, y, o.size, o.size, color);
      }
      if (i == 1) rect(x, y, 1, 1, const Color(0xfffff0c4));
      if (i == 2) {
        rect(x + 1, y + 1, 1, 1, const Color(0xff5fe07f));
        final m = tick * .3;
        rect(
          x + .5 + math.cos(m) * 2,
          y + .5 + math.sin(m) * 2,
          1,
          1,
          const Color(0xffd5d9ff),
        );
      }
      if (i == 4) {
        rect(x, y + 1, 4, 1, const Color(0xff9c5a3c));
        rect(x + 2, y + 2, 1, 1, const Color(0xffff6a4d));
      }
      if (i == 5) {
        // Anel de Saturno.
        rect(x - 2, y + 2, 2, 1, const Color(0xffc9a85f));
        rect(x + 3, y, 2, 1, const Color(0xffc9a85f));
        rect(x, y + 1, 3, 1, const Color(0xff9c7a45));
      }
    }

    // Quem está na metade de trás passa antes do Sol.
    bool behind(int i) =>
        math.sin(orbits[i].phase + tick * orbits[i].speed) < 0;
    for (var i = 0; i < orbits.length; i++) {
      if (behind(i)) planet(i);
    }
    final flare = tick % 6 < 3;
    rect(cx - 3, cy - 1, 6, 2, const Color(0xffff8837));
    rect(cx - 1, cy - 3, 2, 6, const Color(0xffff8837));
    rect(cx - 2, cy - 2, 4, 4, const Color(0xffffc246));
    rect(cx - 1, cy - 1, 2, 2, const Color(0xfffffdcc));
    for (final (dx, dy) in const [(-4, -3), (3, -3), (-4, 2), (3, 2)]) {
      rect(cx + dx, cy + dy, 1, 1, Color(flare ? 0xffffdc65 : 0xff7a4a3c));
    }
    for (var i = 0; i < orbits.length; i++) {
      if (!behind(i)) planet(i);
    }
    // Cometa de vez em quando.
    final c = tick % 90;
    if (c < 14) {
      for (var i = 0; i < 4; i++) {
        rect(
          36 - c * 2 + i * 2,
          3 + c * .4 - i * .4,
          1,
          1,
          Color(0xffc4faff).withValues(alpha: 1 - i * .25),
        );
      }
    }
  }

  @override
  bool shouldRepaint(OrreryPainter old) => old.tick != tick;
}
