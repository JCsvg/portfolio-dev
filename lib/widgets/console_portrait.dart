import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'game_ui.dart';
import 'pixel_loop.dart';

class ConsolePortrait extends StatelessWidget {
  const ConsolePortrait({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Retrato em pixel art de João Carlos',
    child: AspectRatio(
      aspectRatio: 4 / 3,
      child: ColoredBox(
        color: const Color(0xff040f2b),
        child: PixelLoop(
          stepMs: 80,
          builder: (frame) => FittedBox(
            child: SizedBox(
              width: 320,
              height: 240,
              child: CustomPaint(
                painter: _CodeRain(frame),
                foregroundPainter: _TouchPanels(frame),
                child: Center(child: sprite('jc-console', 144, 176)),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _CodeRain extends CustomPainter {
  const _CodeRain(this.frame);
  final int frame;
  // Caracteres desenhados em uma grade de 3 por 5 pixels.
  static const _glyphs = [
    0x7b6f,
    0x3497,
    0x73e7,
    0x73cf,
    0x5bc9,
    0x79cf,
    0x79ef,
    0x7249,
    0x7bef,
    0x7bcf,
    0x2bed,
    0x7927,
  ];
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(2);
    final p = Paint()..isAntiAlias = false;
    for (int col = 0; col < 29; col++) {
      final head = (frame * (col % 3 + 1) + col * 67) % 193;
      for (int i = 0; i < 10; i++) {
        final y = head - i * 7;
        if (y < 0 || y >= 116) continue;
        final char = _glyphs[(col * 17 + i * 5 + frame ~/ 4) % _glyphs.length];
        p.color = i == 0
            ? const Color(0xff87deff)
            : Color.fromARGB(240 - i * 23, 20, 119, 250);
        for (int bit = 0; bit < 15; bit++) {
          if (char & (1 << bit) == 0) continue;
          canvas.drawRect(
            Rect.fromLTWH(3.0 + col * 5.5 + bit % 3, y + 4.0 - bit ~/ 3, 1, 1),
            p,
          );
        }
      }
    }
    p.color = const Color(0xff0d316e);
    canvas.drawOval(const Rect.fromLTWH(47, 101, 66, 7), p);
    p.color = const Color(0xff288df6);
    canvas.drawRect(const Rect.fromLTWH(60, 105, 40, 1), p);
  }

  @override
  bool shouldRepaint(_CodeRain old) => old.frame != frame;
}

class _TouchPanels extends CustomPainter {
  const _TouchPanels(this.frame);
  final int frame;
  @override
  void paint(Canvas c, Size size) {
    c.scale(4);
    final p = Paint()..isAntiAlias = false;
    void rect(num x, num y, num w, num h, int color) {
      c.drawRect(
        Rect.fromLTWH(
          x.roundToDouble(),
          y.roundToDouble(),
          w.toDouble(),
          h.toDouble(),
        ),
        p..color = Color(color),
      );
    }

    const edge = 0xff1c1532,
        ice = 0xff98f5ff,
        aqua = 0xff39cfff,
        blue = 0xff346aff;
    for (final side in [-1, 1]) {
      final left = side < 0;
      final phase = (frame + (left ? 0 : 24)) % 48;
      final reach = (1 - ((phase - 10).abs() - 2) / 8).clamp(0.0, 1.0);
      final touch = phase >= 8 && phase <= 12;
      final handX = 40 + side * (11 + 6 * reach);
      final handY = 40 - (left ? 12 : 8) * reach;
      final elbowX = 40 + side * (11 + 3 * reach), elbowY = 39 - reach * 3;
      // Manga, cotovelo e punho se movem juntos até o ponto de contato.
      for (final outline in [true, false]) {
        void limb(num x, num y, num xx, num yy, int color) {
          final radius = outline ? 3 : 2;
          for (int i = 0; i <= 12; i++) {
            rect(
              x + (xx - x) * i / 12 - radius,
              y + (yy - y) * i / 12 - radius,
              2 * radius + 1,
              2 * radius + 1,
              outline ? edge : color,
            );
          }
        }

        limb(40 + side * 8, 34, elbowX, elbowY, 0xff387af0);
        limb(elbowX, elbowY, handX, handY, 0xff2252b3);
      }
      rect(handX - 2, handY - 2, 5, 5, edge);
      rect(handX - 1, handY - 1, 3, 3, 0xffb4633f);
      rect(handX - 1, handY - 1, 2, 1, 0xfff39967);
      final x = left ? 2 : 51, y = left ? 15 : 21;
      final line = touch ? ice : aqua;
      rect(x, y, 27, 21, touch ? 0x99277bff : 0x99143e93);
      rect(x, y, 27, 1, line);
      rect(x, y + 20, 27, 1, line);
      rect(x, y, 1, 21, line);
      rect(x + 26, y, 1, 21, line);
      rect(x + 1, y + 1, 25, 3, 0xaa2574ec);
      for (int i = 0; i < 3; i++) {
        rect(x + 2 + i * 2, y + 2, 1, 1, ice);
      }
      if (left) {
        for (int i = 0; i < 6; i++) {
          rect(
            x + 3 + (i % 3) * 2,
            y + 6 + i * 2,
            4 + ((i * 7 + frame ~/ 6) % 9),
            1,
            i % 3 == 0 ? ice : aqua,
          );
        }
        rect(x + 19, y + 11, 5, 5, 0xaa0a3974);
      } else {
        for (int i = 0; i < 6; i++) {
          final h = 3 + (i * 5 + frame ~/ 3) % 9;
          rect(x + 9 + i * 3, y + 18 - h, 2, h, i % 2 == 0 ? blue : aqua);
        }
        rect(x + 3, y + 17, 21, 1, ice);
      }
      if (phase >= 8 && phase < 16) {
        final r = phase - 6;
        for (final s in [-1, 1]) {
          rect(handX + s * r, handY - 1, 1, 3, ice);
          rect(handX - 1, handY + s * r, 3, 1, ice);
        }
        rect(handX, handY, 1, 1, 0xffffffff);
      }
    }
    // Reflexo do painel sobre o casaco.
    rect(37, 34, 6, 1, 0x8825bdff);
    if (math.sin(frame * .2) > .98) {
      rect(34, 24, 4, 3, 0xff8d482f);
      rect(44, 24, 4, 3, 0xff8d482f);
    }
  }

  @override
  bool shouldRepaint(_TouchPanels old) => old.frame != frame;
}
