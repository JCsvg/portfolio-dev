/// O personagem de cabelo rosa, em quadros de 32 x 44 com contorno automático.
library;

import 'dart:typed_data';
import 'dart:ui';

import 'city_map.dart';

const heroWidth = 32, heroHeight = 44;

// Cor da jaqueta e da sombra. A loja de roupas troca entre elas.
const jackets = [
  (0xff4890ff, 0xff254bb8),
  (0xffe2592b, 0xffa93a17),
  (0xff2f9a58, 0xff1f6e3d),
  (0xffe8b72a, 0xffa87f10),
  (0xff9a5fd0, 0xff6d3fa0),
];

typedef _Run = (Rect, int);

final _cache = <(Facing, int, int), List<_Run>>{};

List<_Run> _frame(Facing facing, int step, int jacket) {
  final pixels = Uint32List(heroWidth * heroHeight);
  void r(int x, int y, int w, int h, int color) {
    for (var j = y; j < y + h; j++) {
      for (var i = x; i < x + w; i++) {
        if (i >= 0 && j >= 0 && i < heroWidth && j < heroHeight) {
          pixels[j * heroWidth + i] = color;
        }
      }
    }
  }

  void spans(int y, List<(int, int)> list, int color) {
    for (var i = 0; i < list.length; i++) {
      final (a, b) = list[i];
      r(a, y + i, b - a + 1, 1, color);
    }
  }

  final (blue, shade) = jackets[jacket];
  const skin = 0xff8f4a2f, light = 0xffc57746, dark = 0xff63303f;
  const eye = 0xff1f142e, white = 0xffffffff, mouth = 0xff5d2a1e;
  final side = facing == Facing.side, back = facing == Facing.back;
  final front = facing == Facing.front;
  final swing = step == 1
      ? 1
      : step == 2
      ? -1
      : 0;
  // Pernas e tênis.
  void leg(int a, int lift) {
    r(a, 33, 5, 7 - lift, 0xff363664);
    r(a + 3, 33, 2, 7 - lift, 0xff2a2a52);
    r(a - 1, 40 - lift, 7, 2, 0xfffff9e2);
    r(a - 1, 42 - lift, 7, 1, 0xff8d879c);
  }

  if (side) {
    if (step == 1) {
      leg(9, 0);
      leg(19, 1);
    } else if (step == 2) {
      leg(12, 1);
      leg(17, 0);
    } else {
      leg(11, 0);
      leg(17, 0);
    }
  } else {
    leg(9, step == 1 ? 2 : 0);
    leg(18, step == 2 ? 2 : 0);
  }
  r(9, 32, 14, 2, 0xff363664);
  // Tronco.
  r(side ? 10 : 8, 23, side ? 12 : 16, 10, blue);
  r(side ? 19 : 21, 23, 3, 10, shade);
  r(side ? 10 : 8, 31, side ? 12 : 16, 2, shade);
  if (front) {
    r(13, 23, 6, 9, 0xfffff9e2);
    r(12, 23, 1, 9, shade);
    r(19, 23, 1, 9, shade);
    r(15, 26, 1, 1, 0xff254bb8);
    r(15, 29, 1, 1, 0xff254bb8);
  }
  if (back) {
    r(10, 25, 12, 1, 0xff47e3f2);
    r(10, 28, 12, 2, 0xff47e3f2);
  }
  // Braços.
  if (side) {
    r(13 + swing * 2, 24, 5, 7, shade);
    r(13 + swing * 2, 24, 3, 6, 0xff6aa6ff);
    r(14 + swing * 2, 31, 4, 3, skin);
  } else {
    r(5, 24 + swing, 3, 7, blue);
    r(24, 24 - swing, 3, 7, shade);
    r(5, 31 + swing, 3, 3, skin);
    r(24, 31 - swing, 3, 3, skin);
  }
  // Cabeça.
  r(13, 20, 6, 3, dark);
  if (side) {
    r(12, 10, 13, 10, skin);
    r(24, 14, 3, 3, light);
    r(14, 9, 11, 3, light);
    r(20, 12, 3, 4, eye);
    r(21, 12, 1, 1, white);
    r(21, 18, 3, 1, mouth);
    r(12, 13, 3, 4, light);
    r(13, 14, 1, 2, dark);
    r(14, 19, 8, 1, dark);
  } else if (front) {
    r(8, 10, 16, 10, skin);
    r(7, 13, 1, 4, skin);
    r(24, 13, 1, 4, skin);
    r(12, 9, 8, 3, light);
    r(15, 13, 2, 4, light);
    for (final a in const [10, 19]) {
      r(a, 12, 3, 4, eye);
      r(a, 12, 1, 1, white);
    }
    r(13, 18, 6, 1, mouth);
    r(14, 19, 4, 1, light);
    r(9, 19, 3, 1, dark);
    r(20, 19, 3, 1, dark);
  }
  // Cabelo.
  const pink = 0xffff55a3, deep = 0xffd1277d, shine = 0xffffaed6;
  spans(1, const [
    (10, 13),
    (8, 22),
    (6, 24),
    (5, 26),
    (4, 27),
    (4, 27),
    (3, 27),
    (3, 28),
    (3, 28),
  ], pink);
  r(17, 1, 4, 1, pink);
  if (back) {
    spans(10, const [
      (3, 28),
      (3, 28),
      (4, 28),
      (4, 27),
      (4, 27),
      (5, 27),
      (6, 26),
      (6, 25),
      (8, 24),
      (10, 22),
    ], pink);
    r(6, 17, 20, 2, deep);
    r(9, 19, 14, 1, deep);
    r(8, 11, 5, 2, deep);
    r(19, 13, 6, 2, deep);
    r(12, 15, 5, 2, deep);
    r(5, 13, 2, 3, deep);
  } else if (side) {
    spans(10, const [
      (3, 14),
      (3, 13),
      (3, 11),
      (4, 11),
      (4, 11),
      (5, 11),
      (6, 12),
      (7, 12),
      (9, 12),
    ], pink);
    r(14, 10, 4, 2, pink);
    r(25, 10, 3, 1, pink);
    r(5, 14, 4, 3, deep);
    r(8, 17, 4, 2, deep);
    r(12, 9, 6, 1, deep);
    r(21, 8, 5, 2, deep);
  } else {
    spans(10, const [
      (3, 9),
      (3, 8),
      (3, 7),
      (4, 7),
      (4, 7),
      (5, 7),
      (5, 8),
    ], pink);
    spans(10, const [
      (23, 28),
      (24, 28),
      (25, 28),
      (25, 27),
      (25, 27),
      (25, 26),
      (24, 26),
    ], pink);
    r(10, 10, 3, 1, pink);
    r(17, 10, 4, 1, pink);
    r(5, 14, 3, 3, deep);
    r(24, 14, 3, 3, deep);
    r(8, 9, 6, 1, deep);
    r(19, 8, 5, 2, deep);
  }
  r(8, 4, 4, 1, shine);
  r(7, 5, 2, 2, shine);
  r(19, 4, 2, 2, shine);
  r(13, 3, 2, 1, shine);
  r(23, 8, 2, 1, deep);
  r(12, 7, 3, 1, deep);
  r(21, 6, 2, 1, deep);
  r(5, 10, 3, 1, deep);
  r(16, 5, 2, 1, deep);
  // Contorno: pinta o vazio que encosta em cor.
  bool full(int x, int y) =>
      x >= 0 &&
      y >= 0 &&
      x < heroWidth &&
      y < heroHeight &&
      pixels[y * heroWidth + x] != 0;
  final edge = <(int, int)>[
    for (var y = 0; y < heroHeight; y++)
      for (var x = 0; x < heroWidth; x++)
        if (!full(x, y) &&
            (full(x + 1, y) ||
                full(x - 1, y) ||
                full(x, y + 1) ||
                full(x, y - 1)))
          (x, y),
  ];
  for (final (x, y) in edge) {
    pixels[y * heroWidth + x] = eye;
  }
  // Junta pontos vizinhos da mesma cor para desenhar menos.
  final runs = <_Run>[];
  for (var y = 0; y < heroHeight; y++) {
    var x = 0;
    while (x < heroWidth) {
      final color = pixels[y * heroWidth + x];
      var end = x + 1;
      while (end < heroWidth && pixels[y * heroWidth + end] == color) {
        end++;
      }
      if (color != 0) {
        runs.add((Rect.fromLTWH(x + 0.0, y + 0.0, (end - x) + 0.0, 1), color));
      }
      x = end;
    }
  }
  return runs;
}

/// Desenha o personagem com o canto superior esquerdo na origem.
void paintHeroFrame(
  Canvas canvas, {
  Facing facing = Facing.front,
  int step = 0,
  int jacket = 0,
}) {
  final paint = Paint()..isAntiAlias = false;
  for (final (rect, color) in _cache[(facing, step, jacket)] ??= _frame(
    facing,
    step,
    jacket,
  )) {
    canvas.drawRect(rect, paint..color = Color(color));
  }
}

/// Desenha o personagem com os pés em ([x], [y]). [side] -1 espelha o perfil.
void paintHero(
  Canvas canvas,
  num x,
  num y, {
  Facing facing = Facing.front,
  int step = 0,
  int side = 1,
  int jacket = 0,
}) {
  canvas.save();
  canvas.translate(x.toDouble(), y - 43);
  if (side < 0) canvas.scale(-1, 1);
  canvas.translate(-16, 0);
  paintHeroFrame(canvas, facing: facing, step: step, jacket: jacket);
  canvas.restore();
}
