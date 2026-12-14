import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/world.dart';
import 'game_ui.dart';
import 'pixel_loop.dart';

class MapScenery extends StatelessWidget {
  const MapScenery({super.key, required this.dark});
  final bool dark;
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: PixelLoop(
      builder: (tick) {
        final wave = math.sin(tick * math.pi / 9);
        final boatY = 132 + 64 * math.sin(tick * math.pi / 120) + 4 * wave;
        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _WaterAndSparks(tick, dark)),
            ),
            Positioned(
              left: 1158.0 + 4 * wave.round(),
              top: (boatY / 4).round() * 4.0,
              child: sprite('boat', 48, 38),
            ),
            Positioned(
              left: 1074,
              top: 14,
              child: Opacity(
                opacity: tick % 22 < 7 ? 1 : .25,
                child: sprite('light', 28),
              ),
            ),
            for (int i = 0; i < 3; i++)
              Positioned(
                left: 338 + ((tick + i * 8) % 24 ~/ 5) * 4,
                top: 40 - ((tick + i * 8) % 24 ~/ 2) * 4,
                child: Opacity(
                  opacity: .9 - ((tick + i * 8) % 24) / 28,
                  child: sprite('smoke', 16),
                ),
              ),
            for (int i = 0; i < 2; i++)
              Positioned(
                left: ((tick * 3 + i * 660) % 1360) - 144.0,
                top: i == 0 ? 88 : 474,
                child: Opacity(
                  opacity: dark ? .12 : .22,
                  child: sprite('cloud', 144, 28),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _WaterAndSparks extends CustomPainter {
  const _WaterAndSparks(this.tick, this.dark);
  final int tick;
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(4);
    final paint = Paint()..isAntiAlias = false;
    void block(num x, num y, num w, num h, Color color) {
      canvas.drawRect(
        Rect.fromLTWH(
          x.roundToDouble(),
          y.roundToDouble(),
          w.toDouble(),
          h.toDouble(),
        ),
        paint..color = color,
      );
    }

    const light = Color(0xffc4faff), white = Color(0xfff8ffff);
    final foam = dark ? const Color(0xff5ea9ef) : const Color(0xff99e7ff);
    // Correnteza em volta das duas margens do porto.
    for (final (x, y, w, h) in const [
      (145, 0, 14, 80),
      (284, 0, 20, 80),
      (159, 68, 13, 13),
      (189, 68, 95, 13),
    ]) {
      for (int i = 0; i < w * h ~/ 50; i++) {
        final phase = (tick + 13 * i) % 28;
        final dx = x + (i * 31 + tick ~/ 3) % (w - 5);
        final dy = y + (i * 17 + tick ~/ 5) % (h - 2);
        final crest = phase < 9 ? light : foam;
        if (phase < 21) {
          block(dx, dy, 3, 1, crest);
          block(dx + 3, dy + (phase < 12 ? 1 : -1), 2, 1, foam);
        }
      }
    }
    for (int i = 0; i < 15; i++) {
      final x = 190 + i * 6;
      final y = 66 + math.sin(x * .15) * 1.6 + math.sin((tick + i) * .45);
      block(x, y, 4, 1, foam);
    }
    // Fonte da praça.
    for (final sign in [-1, 1]) {
      final t = tick % 14 / 14;
      block(152 + sign * t * 4, 90 - 26 * t * (1 - t), 1, 2, white);
      block(152 + sign * 3, 92 + tick % 3, 2, 1, light);
    }
    // Lava e fagulhas das forjas.
    for (int i = 0; i < 24; i++) {
      final x = (i * 11 + tick ~/ 2) % 137;
      final y = 169 + 2 * math.sin(x * .18) + (i % 3) - 1;
      block(
        x,
        y,
        2 + i % 2,
        1,
        i % 3 == 0 ? const Color(0xffffde68) : const Color(0xffff8837),
      );
    }
    for (final x in [16, 38, 98, 114]) {
      for (int i = 0; i < 2; i++) {
        final phase = (tick + x + i * 6) % 12;
        block(
          x + phase ~/ 4,
          (x < 50 ? 145 : 100) - phase,
          1,
          phase < 4 ? 2 : 1,
          phase < 6 ? const Color(0xffffd051) : const Color(0xfff96731),
        );
      }
    }
    // Pulsos nas antenas e nas máquinas do quadro branco.
    for (final x in [218, 241]) {
      final d = (tick ~/ 2) % 5;
      for (final side in [-1, 1]) {
        block(x + side * (d + 1), 145 - d ~/ 2, 1, 1 + d, light);
      }
    }
    for (final x in [170, 193]) {
      block(x, 149, 1 + (tick + x) % 4, 1, const Color(0xff3068da));
    }
    for (final (x, y) in const [
      (9, 128),
      (48, 138),
      (138, 124),
      (86, 104),
      (64, 104),
      (100, 140),
      (164, 172),
      (188, 172),
      (216, 172),
      (244, 172),
      (267, 172),
      (290, 172),
    ]) {
      final d = (tick + x) % 25;
      if (d > 5) continue;
      final a = 1 + (d < 3 ? d : 5 - d);
      block(x - a, y, 2 * a + 1, 1, white);
      block(x, y - a, 1, 2 * a + 1, white);
    }
    for (int i = 0; i < 3; i++) {
      final phase = tick * .08 + i * math.pi * 2 / 3;
      final x = 284 + math.cos(phase) * 12, y = 91 + math.sin(phase) * 6;
      block(x - 1, y - 1, 2, 2, [light, const Color(0xffff94cd), white][i]);
    }
    // Luzes do cinema, do terminal e do pórtico de leitura.
    for (int i = 0; i < 5; i++) {
      if ((i + tick ~/ 2).isEven) block(20 + i * 5, 36, 1, 1, white);
    }
    block(191 + (tick ~/ 10 % 3) * 3, 109, 2, 1, white);
    block(229, 29, 2, 1, tick % 16 < 8 ? white : light);
  }

  @override
  bool shouldRepaint(_WaterAndSparks old) =>
      tick != old.tick || dark != old.dark;
}

class Observatory extends StatelessWidget {
  const Observatory({super.key, required this.position});
  final Offset position;
  @override
  Widget build(BuildContext context) {
    final floor = insideTower(position) ? towerFloor(position) : -1;
    return Positioned(
      left: 1008,
      top: 388,
      width: 192,
      height: 176,
      child: IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _ObservatoryPainter(night(context), floor),
          ),
        ),
      ),
    );
  }
}

class _ObservatoryPainter extends CustomPainter {
  const _ObservatoryPainter(this.dark, this.floor);
  final bool dark;
  final int floor;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(4);
    final brush = Paint()..isAntiAlias = false;
    const edge = Color(0xff161733);
    final stone = dark ? const Color(0xff545da7) : const Color(0xff969acc);
    final cap = dark ? const Color(0xff838ddd) : const Color(0xffd5d9ff);
    final shade = dark ? const Color(0xff333767) : const Color(0xff666ba1);
    void rect(int x, int y, int w, int h, Color color) => canvas.drawRect(
      Rect.fromLTWH(x.toDouble(), y.toDouble(), w.toDouble(), h.toDouble()),
      brush..color = color,
    );
    rect(3, 2, 42, 41, edge);
    rect(4, 3, 40, 39, stone);
    for (int y = 8; y < 42; y += 3) {
      rect(4, y, 40, 1, shade);
      for (int x = 5 + y % 2 * 4; x < 44; x += 8) {
        rect(x, y - 2, 1, 2, shade);
      }
    }
    for (int x in [3, 41]) {
      rect(x, 3, 4, 39, edge);
      rect(x + 1, 3, 2, 39, cap);
    }
    rect(0, 1, 48, 6, edge);
    rect(1, 2, 46, 3, stone);
    rect(1, 2, 46, 1, cap);
    rect(12, 1, 12, 1, edge);
    for (int row = 0; row < 4; row++) {
      final y = 21 - row * 5;
      final lit = floor == row;
      for (final x in [9, 17, 25, 33]) {
        if (lit) rect(x - 2, y - 1, 8, 6, const Color(0x77ffaf48));
        rect(x - 1, y - 1, 6, 5, edge);
        rect(
          x,
          y,
          4,
          3,
          lit ? const Color(0xffffc246) : const Color(0xff22284e),
        );
        rect(x + 1, y, 1, 3, lit ? const Color(0xfffffdcc) : shade);
        rect(x - 1, y + 3, 6, 1, lit ? const Color(0xffffdc65) : cap);
      }
    }
    // Casa de escada no telhado, com a porta de cima.
    rect(8, -18, 20, 19, edge);
    rect(9, -17, 18, 18, stone);
    rect(7, -20, 22, 3, edge);
    rect(8, -19, 20, 1, cap);
    // Vãos das portas, do tamanho do personagem. As folhas ficam em TowerDoor.
    for (final top in [-15, 26]) {
      rect(10, top - 2, 16, 18, edge);
      rect(10, top - 1, 16, 1, cap);
      rect(11, top, 14, 16, const Color(0xff0c142f));
      rect(11, top + 13, 14, 1, shade);
    }
    rect(10, 42, 16, 1, cap);
    for (final x in [6, 27]) {
      rect(x, 31, 3, 5, edge);
      rect(x + 1, 32, 1, 3, const Color(0xffffd863));
    }
    rect(32, 30, 6, 9, edge);
    rect(33, 30, 4, 8, const Color(0xff913ab4));
    rect(34, 31, 2, 4, const Color(0xfffcce54));
  }

  @override
  bool shouldRepaint(_ObservatoryPainter old) =>
      old.floor != floor || old.dark != dark;
}

/// Folhas de correr de uma porta da torre, desenhadas sobre o vão.
class TowerDoor extends StatelessWidget {
  const TowerDoor({super.key, required this.door, required this.open});
  final Offset door;
  final double open;
  @override
  Widget build(BuildContext context) => Positioned(
    left: door.dx - 28,
    top: door.dy - 64,
    width: 56,
    height: 64,
    child: CustomPaint(painter: _DoorPainter(open)),
  );
}

class _DoorPainter extends CustomPainter {
  const _DoorPainter(this.open);
  final double open;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(4);
    final brush = Paint()..isAntiAlias = false;
    void rect(int x, int y, int w, int h, Color color) => canvas.drawRect(
      Rect.fromLTWH(x.toDouble(), y.toDouble(), w.toDouble(), h.toDouble()),
      brush..color = color,
    );
    final leaf = (7 * (1 - open)).round();
    if (leaf == 0) return;
    for (final (x, seam) in [(0, leaf - 1), (14 - leaf, 14 - leaf)]) {
      rect(x, 0, leaf, 16, const Color(0xff955534));
      rect(x, 0, leaf, 1, const Color(0xffc67833));
      rect(x, 8, leaf, 1, const Color(0xff633a2c));
      rect(seam, 0, 1, 16, const Color(0xff161733));
      if (leaf > 2) {
        rect(x == 0 ? leaf - 3 : x + 2, 9, 1, 2, const Color(0xffffd863));
      }
    }
  }

  @override
  bool shouldRepaint(_DoorPainter old) => old.open != open;
}
