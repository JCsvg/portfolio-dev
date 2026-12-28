/// O que o personagem faz ao chegar em cada lugar. `t` em segundos, pés em
/// `x, y`. Só há objetos em volta: ele é o único na cidade.
library;

import 'dart:math' as math;

import 'brush.dart';
import 'city_map.dart';
import 'hero.dart';

typedef Action = void Function(Brush b, double t, int x, int y);

const _cubeColors = [
  0xffd8342f,
  0xfff4f1ff,
  0xff2f8a58,
  0xffffd23f,
  0xff2f6bd8,
  0xfff08a2a,
];

/// Braço esticado, com [s] 1 para a direita e -1 para a esquerda.
void _arm(Brush b, num x, num y, int s, [int n = 9]) {
  for (var i = 0; i < n; i++) {
    b.lit(x + s * i, y, 1, 4, 0xff4890ff);
  }
  b.card(x + s * n - (s < 0 ? 3 : 0), y, 4, 4, 0xff8f4a2f);
}

void _sparkle(Brush b, num x, num y, [int color = 0xfffff6cc]) {
  b.lit(x, y - 3, 1, 7, color);
  b.lit(x - 3, y, 7, 1, color);
}

double _phase(double t, double period) => (t % period) / period;

void _profile(Brush b, num x, num y, [int step = 0]) =>
    paintHero(b.canvas, x, y, facing: Facing.side, step: step);

void _facing(Brush b, num x, num y) => paintHero(b.canvas, x, y);

void _solar(Brush b, double t, int x, int y) {
  _profile(b, x - 10, y);
  _arm(b, x - 4, y - 19, 1, 8);
  b.line(x + 14, y - 20, x + 8, y, outline, 2, b.lit);
  b.line(x + 15, y - 20, x + 22, y, outline, 2, b.lit);
  b.line(x + 14, y - 20, x + 15, y, 0xff6b6480, 2, b.lit);
  b.line(x + 6, y - 19, x + 25, y - 32, outline, 8, b.lit);
  b.line(x + 7, y - 19, x + 24, y - 31, 0xffc9d4f5, 5, b.lit);
  b.card(x + 25, y - 35, 4, 8, 0xff8fd0ee);
  final a = t * 2;
  b.disc(x + 20, y - 44, 5, 0xfff6c453, b.lit);
  b.lit(x + 11, y - 45, 19, 2, 0xffe2592b);
  b.disc(
    x + 20 + round(math.cos(a) * 11),
    y - 44 + round(math.sin(a) * 5),
    2,
    0xff7cf0ff,
    b.lit,
  );
  if (_phase(t, 1) < .5) _sparkle(b, x + 2, y - 44);
  _sparkle(b, x + 29, y - 52, 0xff8fd0ee);
}

void _alpr(Brush b, double t, int x, int y) {
  _profile(b, x - 15, y);
  _arm(b, x - 9, y - 19, 1, 6);
  b.card(x - 3, y - 24, 11, 8, 0xff3a3558);
  b.card(x + 3, y - 22, 4, 4, 0xff8fd0ee);
  b.card(x + 11, y - 14, 20, 9, 0xffe2592b);
  b.card(x + 14, y - 21, 13, 7, 0xffe2592b);
  b.lit(x + 16, y - 20, 9, 4, 0xff8fd0ee);
  b.card(x + 13, y - 6, 5, 5, 0xff14142a);
  b.card(x + 24, y - 6, 5, 5, 0xff14142a);
  b.card(x + 13, y - 12, 17, 7, 0xfff4f1ff);
  b.write('JC27', x + 14, y - 11, outline);
  final f = _phase(t, 2.4);
  if (f > .35 && f < .45) {
    _sparkle(b, x + 10, y - 28);
    b.lit(x + 8, y - 30, 5, 5, 0xffffffff);
  }
  if (f > .45) {
    const c = 0xff4fff8a;
    b.lit(x + 10, y - 15, 23, 2, c);
    b.lit(x + 10, y - 5, 23, 2, c);
    b.lit(x + 10, y - 15, 2, 12, c);
    b.lit(x + 31, y - 15, 2, 12, c);
    b.lit(x + 9, y - 35, 21, 9, 0xff14142a);
    b.write('JC27', x + 12, y - 33, c);
  }
}

void _campus(Brush b, double t, int x, int y) {
  _profile(b, x - 13, y);
  _arm(b, x - 7, y - 20, 1, 7);
  b.card(x + 3, y - 36, 26, 26, 0xfffbfaf4);
  b.lit(x + 3, y - 36, 26, 5, 0xff3d5aa8);
  final n = (_phase(t, 4) * 11).floor();
  const colors = [0xffe2592b, 0xffffd23f, 0xff4fc474, 0xff8d6fc4];
  for (var i = 0; i < 9; i++) {
    final a = x + 5 + (i % 3) * 8, d = y - 29 + (i ~/ 3) * 6;
    b.lit(a, d, 6, 4, 0xffd9d4e6);
    if (i < n) b.lit(a, d, 6, 4, colors[(i * 5 + 1) % 4]);
  }
  if (n > 9) {
    b.line(x + 9, y - 22, x + 13, y - 18, 0xff1f6e3d, 3, b.lit);
    b.line(x + 13, y - 18, x + 23, y - 29, 0xff1f6e3d, 3, b.lit);
  }
}

void _cinema(Brush b, double t, int x, int y) {
  final f = _phase(t, 3.2);
  final py = f < .35 ? y - 52 + round(f / .35 * 24) : y - 28;
  _facing(b, x, y);
  _arm(b, x + 7, y - 21, 1, 6);
  b.card(x + 10, py, 19, 11, 0xffffd23f);
  b.lit(x + 10, py + 4, 2, 3, 0xffa92f45);
  b.lit(x + 27, py + 4, 2, 3, 0xffa92f45);
  b.write('CINE', x + 12, py + 3, 0xffa92f45);
  if (f > .45) {
    b.card(x - 25, y - 19, 12, 13, 0xfff4f1ff);
    b.lit(x - 22, y - 19, 3, 13, 0xffd8342f);
    b.lit(x - 16, y - 19, 3, 13, 0xffd8342f);
    for (final (a, d) in const [
      (-25, -22),
      (-21, -25),
      (-17, -22),
      (-19, -22),
      (-23, -20),
      (-15, -21),
    ]) {
      b.card(x + a, y + d, 3, 3, 0xffffe9a8);
    }
    _arm(b, x - 7, y - 17, -1, 6);
  }
}

void _pizzeria(Brush b, double t, int x, int y) {
  final f = _phase(t, 3.6);
  final py = f < .3 ? y - 50 + round(f / .3 * 37) : y - 13;
  _facing(b, x, y);
  if (f >= .55) {
    b.card(x - 15, py - 8, 30, 6, 0xffc98a4a);
    b.lit(x - 12, py - 7, 24, 4, 0xffe8b879);
    b.card(x - 15, py, 30, 9, 0xffe8b879);
    for (var j = -4; j <= 4; j++) {
      final w = round(12 * math.sqrt(1 - math.pow(j / 5, 2)));
      b.lit(
        x - w,
        py + 2 + j,
        w * 2,
        1,
        j.abs() == 4 ? 0xffe3a14c : 0xffffd36a,
      );
      b.lit(x - w, py + 2 + j, 2, 1, 0xffe3a14c);
      b.lit(x + w - 2, py + 2 + j, 2, 1, 0xffe3a14c);
    }
    for (final (a, d) in const [(-7, 0), (-1, 2), (5, -1)]) {
      b.lit(x + a, py + d, 3, 2, 0xffc5352f);
    }
    final v = (t * 4).floor() % 3;
    for (final a in const [-8, 0, 8]) {
      b.lit(x + a * 2.6 + v - 1, py - 12 + ((a + v + 8) & 3), 2, 5, 0xbfffffff);
    }
  } else {
    b.card(x - 15, py, 30, 9, 0xffe8b879);
    b.lit(x - 15, py + 1, 30, 1, 0xffc98a4a);
    b.write('PIZZA', x - 9, py + 3, 0xffa9391f);
  }
  if (f >= .3) {
    _arm(b, x - 10, py + 4, -1, 6);
    _arm(b, x + 10, py + 4, 1, 6);
  }
}

void _rhythm(Brush b, double t, int x, int y) {
  _profile(b, x - 8, y);
  _arm(b, x - 2, y - 20, 1, 6);
  final f = _phase(t, 4);
  b.disc(x + 16, y - 22, 13, outline, b.lit);
  b.disc(x + 16, y - 22, 12, 0xfff4efd8, b.lit);
  for (var i = 0; i < 40 * f; i++) {
    final a = i / 40 * math.pi * 2 - math.pi / 2;
    b.lit(
      x + 15 + round(math.cos(a) * 11),
      y - 23 + round(math.sin(a) * 11),
      2,
      2,
      0xff2f8a58,
    );
  }
  b.disc(x + 16, y - 21, 7, 0xffd8342f, b.lit);
  b.lit(x + 14, y - 30, 5, 2, 0xff2f8a58);
  b.lit(x + 16, y - 32, 1, 3, 0xff2f8a58);
  b.lit(x + 13, y - 24, 2, 2, 0xffff9a8a);
  for (var i = 0; i < 3; i++) {
    if (f <= (i + 1) * .25) continue;
    final a = x - 2 + i * 10, d = y - 48;
    b.card(a, d, 7, 7, 0xfff4f1ff);
    b.line(a + 1, d + 3, a + 3, d + 5, 0xff1f6e3d, 2, b.lit);
    b.line(a + 3, d + 5, a + 5, d + 1, 0xff1f6e3d, 2, b.lit);
  }
}

void _clothing(Brush b, double t, int x, int y) {
  final n = (t / 1.5).floor();
  final f = _phase(t, 1.5);
  final spin = f < .32;
  const turns = [Facing.front, Facing.side, Facing.back, Facing.side];
  final i = spin ? (f / .08).floor() % 4 : 0;
  paintHero(
    b.canvas,
    x - 8,
    y,
    facing: turns[i],
    side: i == 3 ? -1 : 1,
    jacket: n % 5,
  );
  final (main, shade) = jackets[(n + 1) % 5];
  b.line(x + 19, y - 38, x + 19, y - 34, 0xffc9c4da, 1, b.lit);
  b.line(x + 19, y - 34, x + 11, y - 29, 0xffc9c4da, 1, b.lit);
  b.line(x + 19, y - 34, x + 27, y - 29, 0xffc9c4da, 1, b.lit);
  b.card(x + 12, y - 28, 15, 17, main);
  b.card(x + 8, y - 28, 3, 8, shade);
  b.card(x + 28, y - 28, 3, 8, shade);
  b.lit(x + 17, y - 28, 5, 3, 0xfff4f1ff);
  b.lit(x + 19, y - 25, 1, 13, shade);
  if (spin) {
    _sparkle(b, x - 22, y - 36);
    _sparkle(b, x + 6, y - 10, 0xffffd23f);
  }
}

void _bus(Brush b, double t, int x, int y) {
  final f = _phase(t, 5);
  final bx = f < .25 ? x - 64 + round(f / .25 * 44) : x - 20;
  final a = math.max(x - 32, bx), w = bx + 40 - a;
  if (w > 0) {
    b.card(a, y - 34, w, 24, 0xfff08a2a);
    b.lit(a, y - 19, w, 4, 0xfff4efd8);
    for (var i = bx + 4; i < bx + 36; i += 11) {
      if (i >= a) b.card(i, y - 30, 8, 9, 0xff8fd0ee);
    }
    for (final i in [bx + 5, bx + 28]) {
      if (i >= a) {
        b.card(i, y - 10, 8, 7, 0xff14142a);
        b.lit(i + 2, y - 8, 4, 3, 0xffc9c4da);
      }
    }
  }
  _facing(b, x + 6, y);
  _arm(b, x + 13, y - 20, 1, 4);
  b.card(x + 17, y - 28, 10, 16, 0xff14142a);
  b.lit(x + 18, y - 26, 8, 12, 0xffd9f4ff);
  b.line(x + 19, y - 16, x + 24, y - 24, 0xff2f6bd8, 2, b.lit);
  if (_phase(t, .8) < .5) b.disc(x + 22, y - 20, 2, 0xffe2592b, b.lit);
  if (f > .25) {
    b.card(x + 9, y - 49, 21, 9, 0xfff4f1ff);
    b.write('1MIN', x + 12, y - 47, outline);
    b.lit(x + 18, y - 40, 3, 3, 0xfff4f1ff);
  }
}

void _volunteer(Brush b, double t, int x, int y) {
  final f = _phase(t, 3);
  final dx = f < .6 ? round(f / .6 * 15) : 15;
  final fall = f > .6 ? math.min(9, round((f - .6) * 40)) : 0;
  _profile(b, x - 12, y);
  b.card(x + 9, y - 15, 20, 15, 0xff8a5c3a);
  b.lit(x + 9, y - 15, 20, 3, 0xff6e472c);
  b.lit(x + 13, y - 14, 12, 2, outline);
  b.write('ONG', x + 14, y - 9, 0xfff4efd8);
  if (f < .75) {
    final a = x - 4 + dx, d = y - 25 + fall;
    b.card(a, d, 11, 9, 0xffe8b879);
    b.lit(a + 4, d, 3, 9, 0xffd8342f);
    _arm(b, x - 6, d + 4, 1, math.max(2, dx));
  }
  for (var i = 0; i < 3; i++) {
    final h = _phase(t + i, 3);
    final a = x + 10 + i * 7, d = y - 18 - round(h * 30);
    if (f <= .6 && i != 0) continue;
    const c = 0xffff5c8a;
    b.lit(a, d, 2, 2, c);
    b.lit(a + 3, d, 2, 2, c);
    b.lit(a, d + 1, 5, 2, c);
    b.lit(a + 1, d + 3, 3, 1, c);
    b.lit(a + 2, d + 4, 1, 1, c);
  }
}

void _guess(Brush b, double t, int x, int y) {
  _facing(b, x, y);
  // Três pistas nas cores do jogo: chute errado, quase e certo.
  final n = (_phase(t, 4) * 8).floor();
  const tries = [
    [0xffa86b0a, 0xffb32d27, 0xffb32d27],
    [0xff1f7a43, 0xffa86b0a, 0xffb32d27],
    [0xff1f7a43, 0xff1f7a43, 0xff1f7a43],
  ];
  final v = math.min(2, math.max(0, (n - 2) >> 1));
  _arm(b, x - 7, y - 21, -1, 7);
  _arm(b, x + 7, y - 21, 1, 7);
  for (var i = 0; i < 3; i++) {
    final a = x - 23 + i * 17;
    b.card(a, y - 60, 13, 13, i <= n ? tries[v][i] : 0xfff4f1ff);
    if (i > n) b.write('?', a + 5, y - 56, outline);
  }
  b.line(x - 24, y - 24, x - 22, y - 34, 0xffe8e2f4, 1, b.lit);
  b.line(x + 24, y - 24, x + 22, y - 34, 0xffe8e2f4, 1, b.lit);
  const nodes = [(-24, -24), (-22, -34), (22, -34), (24, -24)];
  const colors = [0xffff6fae, 0xff7cf0ff, 0xffffd23f, 0xff4fc474];
  for (var i = 0; i < 4; i++) {
    final (a, d) = nodes[i];
    b.disc(x + a, y + d, 4, outline, b.lit);
    b.disc(x + a, y + d, 3, colors[i], b.lit);
  }
  if (v == 2) {
    _sparkle(b, x - 29, y - 56, 0xffffd23f);
    _sparkle(b, x + 29, y - 56, 0xffffd23f);
  }
}

void _chart(Brush b, double t, int x, int y) {
  _profile(b, x - 14, y);
  _arm(b, x - 8, y - 22, 1, 9);
  b.card(x + 4, y - 36, 27, 32, 0xff1d2147);
  final f = math.min(1.0, _phase(t, 3.5) * 1.7);
  const colors = [0xffff6fae, 0xffffd23f, 0xff4fc474, 0xff7cf0ff];
  for (final (i, h) in const [14, 22, 18, 27].indexed) {
    final v = math.max(
      2,
      round(h * math.max(0, math.min(1, f * 1.6 - i * .2))),
    );
    b.lit(x + 7 + i * 6, y - 7 - v, 4, v, colors[i]);
  }
  b.lit(x + 6, y - 6, 23, 1, 0xffc9c4da);
  b.card(x, y - 49, 23, 9, 0xfff4f1ff);
  b.write(f < 1 ? '2023' : '2025', x + 4, y - 47, outline);
}

void _thermometer(Brush b, double t, int x, int y) {
  _profile(b, x - 9, y);
  _arm(b, x - 3, y - 20, 1, 8);
  final f = _phase(t, 3);
  final h = round(6 + f * 24);
  b.card(x + 12, y - 40, 6, 32, 0xfff4f1ff);
  b.disc(x + 15, y - 7, 6, outline, b.lit);
  b.disc(x + 15, y - 7, 5, 0xffd8342f, b.lit);
  b.lit(x + 13, y - 9 - h, 4, h, 0xffd8342f);
  for (var j = y - 36; j < y - 12; j += 5) {
    b.lit(x + 19, j, 3, 1, 0xfff4f1ff);
  }
  if (_phase(t, .7) < .55) {
    final a = x + 22, d = y - 46;
    const c = 0xffffd23f;
    b.lit(a + 4, d, 5, 4, c);
    b.lit(a + 2, d + 4, 5, 3, c);
    b.lit(a, d + 7, 10, 3, c);
    b.lit(a + 4, d + 10, 4, 3, c);
    b.lit(a + 2, d + 13, 3, 3, c);
  }
  b.card(x - 4, y - 52, 19, 9, 0xfff4f1ff);
  b.write('CO2', x, y - 50, outline);
}

void _drawing(Brush b, double t, int x, int y) {
  _profile(b, x - 13, y);
  b.line(x + 6, y - 12, x + 2, y, 0xff6e472c, 2, b.lit);
  b.line(x + 26, y - 12, x + 30, y, 0xff6e472c, 2, b.lit);
  b.card(x + 1, y - 42, 30, 30, 0xfffbfaf4);
  const points = [
    (5, -18),
    (5, -28),
    (15, -37),
    (26, -28),
    (26, -18),
    (5, -18),
    (26, -28),
    (5, -28),
  ];
  final n = _phase(t, 4) * 9;
  var (px, py) = points[0];
  for (var i = 1; i < points.length; i++) {
    final k = math.max(0.0, math.min(1.0, n - (i - 1)));
    if (k <= 0) break;
    final (ax, ay) = points[i - 1];
    final (bx, by) = points[i];
    px = round(ax + (bx - ax) * k);
    py = round(ay + (by - ay) * k);
    b.line(
      x + ax,
      y + ay,
      x + px,
      y + py,
      i < 6 ? 0xff2f6bd8 : 0xffe2592b,
      2,
      b.lit,
    );
  }
  b.line(x - 6, y - 20, x + px, y + py, 0xff4890ff, 3, b.lit);
  b.card(x + px - 1, y + py - 1, 4, 4, 0xff8f4a2f);
  b.lit(x + px + 2, y + py, 2, 2, 0xffd8342f);
}

void _tiling(Brush b, double t, int x, int y) {
  _facing(b, x, y);
  final n = (_phase(t, 5) * 5).floor();
  b.card(x - 24, y - 69, 48, 23, 0xff14142a);
  void window(int a, int d, int w, int h, int color) {
    b.lit(x + a, y + d, w, h, color);
    b.lit(x + a + 1, y + d + 1, w - 2, h - 2, 0xff22264a);
    for (var j = 3; j < h - 2; j += 3) {
      b.lit(
        x + a + 3,
        y + d + j,
        math.max(4, (w - 7) - ((j * 5 + a + 40) % 9)),
        1,
        color,
      );
    }
  }

  const blue = 0xff7aa2f7, green = 0xff9ece6a;
  const yellow = 0xffe0af68, purple = 0xffbb9af7;
  if (n <= 0) {
    window(-23, -68, 46, 21, blue);
  } else if (n == 1) {
    window(-23, -68, 23, 21, blue);
    window(0, -68, 23, 21, green);
  } else if (n == 2) {
    window(-23, -68, 23, 21, blue);
    window(0, -68, 23, 11, green);
    window(0, -57, 23, 10, yellow);
  } else {
    window(-23, -68, 23, 11, blue);
    window(-23, -57, 23, 10, purple);
    window(0, -68, 23, 11, green);
    window(0, -57, 23, 10, yellow);
  }
  _arm(b, x - 9, y - 17, -1, 3);
  _arm(b, x + 9, y - 17, 1, 3);
  b.card(x - 13, y - 19, 26, 13, 0xffc9c4da);
  b.lit(x - 2, y - 15, 5, 5, blue);
  b.card(x - 16, y - 6, 32, 3, 0xff8d879c);
}

void _radio(Brush b, double t, int x, int y) {
  _facing(b, x - 6, y);
  _arm(b, x + 1, y - 20, 1, 6);
  b.card(x + 9, y - 27, 8, 16, 0xff3a3558);
  b.lit(x + 14, y - 35, 2, 8, 0xffc9c4da);
  b.lit(x + 11, y - 24, 4, 4, 0xff8fd0ee);
  for (var j = y - 18; j < y - 13; j += 2) {
    b.lit(x + 11, j, 4, 1, 0xffc9c4da);
  }
  final out = _phase(t, 2.4) < .5;
  final k = _phase(t, 1.2);
  final color = out ? 0xff7cf0ff : 0xffffd23f;
  b.card(out ? x - 28 : x + 6, y - 53, 21, 10, color);
  b.write(out ? 'TCP' : 'UDP', out ? x - 23 : x + 11, y - 50, outline);
  b.lit(out ? x - 12 : x + 10, y - 43, 3, 3, color);
  for (var i = 0; i < 4; i++) {
    final h = (k + i / 4) % 1;
    final a = out ? x + 15 + h * 14 : x + 29 - h * 14;
    final d = out ? y - 35 - h * 14 : y - 49 + h * 14;
    if (out || i % 3 != 0) b.lit(round(a), round(d), 3, 3, color);
  }
}

void _duel(Brush b, double t, int x, int y) {
  final f = (_phase(t, 1.2) * 4).floor();
  _profile(b, x - 8, y, f == 2 ? 1 : 0);
  // Alvo de palha num poste.
  b.card(x + 22, y - 20, 3, 20, 0xff6e472c);
  b.card(x + 18, y - 3, 11, 3, 0xff6e472c);
  b.disc(x + 23, y - 28, 10, outline, b.lit);
  b.disc(x + 23, y - 28, 9, 0xffdcb65c, b.lit);
  b.disc(x + 23, y - 28, 6, 0xffb8423a, b.lit);
  b.disc(x + 23, y - 28, 4, 0xfff0d98c, b.lit);
  b.disc(x + 23, y - 28, 1, 0xffb8423a, b.lit);
  for (final (sx, sy) in const [(13, -37), (32, -36), (33, -22), (19, -40)]) {
    b.lit(x + sx, y + sy, 2, 1, 0xffdcb65c);
    b.lit(x + sx + 1, y + sy - 1, 1, 1, 0xfff0d98c);
  }
  final (ax, ay) = const [(0, -18), (10, -13), (14, 0), (10, 8)][f];
  final hx = x + 1, hy = y - 20;
  final tx = hx + ax, ty = hy + ay;
  _arm(b, x - 4, y - 20, 1, 4);
  b.line(hx, hy, tx, ty, outline, 5, b.lit);
  b.line(hx + 1, hy + 1, tx + 1, ty + 1, 0xffe8e8f2, 2, b.lit);
  b.card(hx - 2, hy - 2, 5, 5, 0xffffd23f);
  if (f == 2) {
    b.line(x + 8, y - 42, x + 18, y - 34, 0xffffffff, 2, b.lit);
    b.line(x + 18, y - 34, x + 21, y - 22, 0xffffffff, 2, b.lit);
    _sparkle(b, x + 17, y - 20, 0xffffd23f);
  }
}

void _cube(Brush b, double t, int x, int y) {
  _facing(b, x, y);
  final n = (t * 3).floor() % 12;
  _arm(b, x - 6, y - 14, -1, 6);
  _arm(b, x + 6, y - 14, 1, 6);
  b.lit(x - 10, y - 20, 20, 19, outline);
  for (var i = 0; i < 9; i++) {
    final row = i ~/ 3;
    final color = n > 8
        ? 0xff2f8a58
        : _cubeColors[(noise(i % 3, row, row == n % 3 ? n : row) * 6).floor()];
    b.lit(x - 8 + (i % 3) * 6, y - 18 + row * 6, 5, 5, color);
  }
  if (n > 8) {
    _sparkle(b, x - 18, y - 28, 0xffffd23f);
    _sparkle(b, x + 19, y - 16, 0xffffd23f);
    _sparkle(b, x + 14, y - 42);
  }
}

const Map<String, Action> arrivalActions = {
  'cinetela': _cinema,
  'pizzaria': _pizzeria,
  'ensalamento': _campus,
  'gerenciador-de-tarefas': _rhythm,
  'controle-estoque': _clothing,
  'sistema-solar': _solar,
  'alpr': _alpr,
  'surveys-so': _chart,
  'spark-clima': _thermometer,
  'catalogo-neo4j': _guess,
  'mobicode': _bus,
  'mao-amiga': _volunteer,
  'sdwb': _drawing,
  'omarchy': _tiling,
  'chat-online-tcp-udp': _radio,
  'medieval-fighters': _duel,
  'cubix': _cube,
};
