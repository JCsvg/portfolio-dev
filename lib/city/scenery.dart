/// Chão, ruas, água, enfeites e o movimento de fundo da cidade.
library;

import 'dart:math' as math;
import 'dart:ui';

import 'brush.dart';
import 'buildings.dart';
import 'city_map.dart';

const _t = 64;

void _grass(Brush b, int x, int y, int c, int l) {
  b.rect(x, y, _t, _t, 0xff67a84e);
  for (var i = 0; i < 34; i++) {
    final a = x + (noise(c, l, i) * 60).floor();
    final d = y + (noise(l, c, i + 50) * 60).floor();
    final k = noise(c + i, l, 3);
    if (k < .55) {
      b.rect(a, d, 1, 3, 0xff4d8c3f);
      b.rect(a + 2, d + 1, 1, 2, 0xff4d8c3f);
    } else if (k < .93) {
      b.rect(a, d, 3, 1, 0xff80bd5c);
    } else {
      final f = const [0xffff9ccb, 0xffffe27a, 0xfff4f1ff][i % 3];
      b.rect(a + 1, d, 1, 3, f);
      b.rect(a, d + 1, 3, 1, f);
      b.rect(a + 1, d + 1, 1, 1, 0xffe2592b);
    }
  }
}

void _sidewalk(Brush b, int x, int y) {
  b.rect(x, y, _t, _t, 0xffcdbfa3);
  for (var j = 0; j < _t; j += 8) {
    b.rect(x, y + j, _t, 1, 0xffb2a285);
    for (var i = (j % 16 != 0 ? 0 : 8); i < _t; i += 16) {
      b.rect(x + i, y + j, 1, 8, 0xffb2a285);
    }
  }
  for (var i = 0; i < 10; i++) {
    b.rect(
      x + (noise(x, y, i) * 58).floor() + 2,
      y + (noise(y, x, i) * 58).floor() + 2,
      3,
      1,
      0xffdfd3ba,
    );
  }
}

void _cobbles(Brush b, int x, int y, int c, int l) {
  b.rect(x, y, _t, _t, 0xffa89c92);
  for (var j = 0; j < _t; j += 8) {
    for (var i = (j % 16 != 0 ? -6 : 0); i < _t; i += 12) {
      final a = math.max(0, i), w = math.min(_t, i + 11) - a;
      if (w <= 1) continue;
      final k = noise(c * 7 + a, l * 5 + j);
      b.rect(
        x + a,
        y + j,
        w,
        7,
        k < .33
            ? 0xffb6aaa0
            : k < .66
            ? 0xffaea298
            : 0xffa3978e,
      );
      b.rect(x + a, y + j, w, 1, 0xffc4b9ae);
      b.rect(x + a, y + j + 7, w, 1, 0xff877b76);
    }
  }
}

void _ipe(Brush b, int x, int y) {
  b.shadow(x + 14, y + 55, 38);
  b.box(x + 29, y + 34, 6, 22, 0xff6b4a35);
  b.line(x + 31, y + 40, x + 20, y + 30, 0xff6b4a35, 3);
  b.line(x + 33, y + 38, x + 44, y + 28, 0xff6b4a35, 3);
  const crown = [
    (32, 18, 15),
    (18, 27, 11),
    (46, 26, 11),
    (30, 31, 11),
    (43, 36, 8),
  ];
  for (final (a, d, r) in crown) {
    b.ball(x + a, y + d, r, 0xffd3458c);
  }
  for (final (a, d, r) in crown) {
    b.disc(x + a - 1, y + d - 2, r - 2, 0xfff2679f);
  }
  for (final (a, d, r) in crown) {
    b.disc(x + a - 4, y + d - 5, math.max(3, r - 7), 0xffff9ccb);
  }
  for (var i = 0; i < 22; i++) {
    b.rect(
      x + 10 + (noise(x, y, i) * 42).floor(),
      y + 10 + (noise(y, x, i) * 30).floor(),
      2,
      2,
      i.isOdd ? 0xffffd0e6 : 0xffb02f73,
    );
  }
  for (var i = 0; i < 8; i++) {
    b.rect(
      x + 8 + (noise(x, i, 4) * 46).floor(),
      y + 52 + (noise(y, i, 5) * 9).floor(),
      2,
      2,
      0xffff9ccb,
    );
  }
}

void _tree(Brush b, int x, int y) {
  b.shadow(x + 14, y + 55, 36);
  b.box(x + 28, y + 38, 8, 18, 0xff6b4a35);
  for (final (a, d, r) in const [(32, 24, 17), (20, 34, 10), (44, 34, 10)]) {
    b.ball(x + a, y + d, r, 0xff2f7a45);
  }
  b.disc(x + 30, y + 21, 13, 0xff3f9b54);
  b.disc(x + 26, y + 17, 7, 0xff5cb864);
  for (var i = 0; i < 14; i++) {
    b.rect(
      x + 18 + (noise(x, y, i) * 28).floor(),
      y + 14 + (noise(y, x, i) * 26).floor(),
      2,
      2,
      i.isOdd ? 0xff7dd07a : 0xff23603a,
    );
  }
}

void _araucaria(Brush b, int x, int y) {
  b.shadow(x + 18, y + 56, 28);
  b.box(x + 29, y + 20, 6, 37, 0xff5d4030);
  for (final d in const [28, 38, 48]) {
    b.rect(x + 29, y + d, 6, 1, 0xff3d2a20);
  }
  for (final (d, w) in const [(12, 26), (22, 44), (33, 34)]) {
    final a = x + 32 - (w >> 1);
    b.box(a + 3, y + d, w - 6, 5, 0xff2a6b4a);
    b.rect(a, y + d - 4, 7, 5, 0xff3f8f5c);
    b.rect(a + w - 7, y + d - 4, 7, 5, 0xff3f8f5c);
    b.rect(a + 8, y + d - 2, w - 16, 2, 0xff4aa56a);
  }
  b.ball(x + 32, y + 7, 5, 0xff2f7a55);
}

void _lamp(Brush b, int x, int y) {
  b.shadow(x + 24, y + 55, 16, 4);
  b.box(x + 30, y + 18, 4, 38, 0xff3a3558);
  b.box(x + 27, y + 53, 10, 4, 0xff3a3558);
  b.box(x + 25, y + 10, 14, 10, 0xffffe9a8);
  b.box(x + 23, y + 7, 18, 3, 0xff3a3558);
  if (b.night) {
    b.lit(x + 26, y + 11, 12, 8, 0xffffe27a);
    b.lit(x + 29, y + 12, 6, 5, 0xfffff6cc);
  }
}

void _bench(Brush b, int x, int y) {
  b.shadow(x + 10, y + 50, 44, 4);
  for (final a in const [14, 46]) {
    b.box(x + a, y + 36, 4, 15, 0xff3a3558);
  }
  b.box(x + 10, y + 28, 44, 5, 0xffb9824f);
  b.box(x + 10, y + 35, 44, 5, 0xffb9824f);
  b.box(x + 10, y + 42, 44, 4, 0xff8a5c3a);
}

void _flowerBed(Brush b, int x, int y) {
  b.shadow(x + 9, y + 52, 46, 4);
  b.box(x + 9, y + 32, 46, 19, 0xff8d879c);
  b.rect(x + 12, y + 35, 40, 13, 0xff4a3426);
  for (var i = 0; i < 18; i++) {
    final a = x + 13 + (i % 6) * 7, d = y + 33 + (i ~/ 6) * 5;
    b.rect(a, d + 1, 5, 4, 0xff3f8f45);
    b.rect(
      a + 1,
      d - 1,
      3,
      3,
      const [0xffff6fae, 0xffffe27a, 0xfff4f1ff, 0xffe2592b][(i * 3 + i ~/ 6) %
          4],
    );
  }
}

void _rock(Brush b, int x, int y) {
  b.shadow(x + 14, y + 50, 38);
  b.ball(x + 28, y + 40, 12, 0xff8d879c);
  b.ball(x + 42, y + 46, 8, 0xff7b7590);
  b.disc(x + 25, y + 36, 6, 0xffaaa4b8);
}

/// O morro é uma peça só, atrás do observatório e do estacionamento.
void _hill(Brush b) {
  const width = 5 * _t;
  for (var x = 0; x < width; x++) {
    final fall = x > width - 56 ? math.pow((x - width + 56) / 56, 2) * 58 : 0.0;
    final top = round(
      12 + math.sin(x / 41 + 1) * 8 + math.sin(x / 13) * 3 + fall,
    );
    final face = round(top + 9 + math.sin(x / 23) * 3);
    final foot = round(58 + math.sin(x / 29 + 2) * 7 + math.sin(x / 7) * 2);
    b.rect(x, top - 1, 1, 1, 0xff2f5a34);
    b.rect(x, top, 1, face - top, x % 7 < 3 ? 0xff7fbb5c : 0xff74b253);
    if (foot > face) {
      b.rect(x, face, 1, 2, 0xff3f7a3f);
      b.rect(
        x,
        face + 2,
        1,
        foot - face - 2,
        (x + (x ~/ 19) * 7) % 23 < 2
            ? 0xff6d6184
            : x % 31 < 16
            ? 0xffa294ab
            : 0xff9385a0,
      );
      for (var y = face + 9; y < foot - 2; y += 9) {
        if (noise(x >> 4, y, 2) < .7) {
          b.rect(x, y + round(math.sin(x / 11) * 2), 1, 1, 0xff6d6184);
        }
      }
      b.rect(x, foot, 1, 3, 0xff4f7f45);
    }
  }
  for (final (a, d) in const [
    (14, 20),
    (52, 12),
    (98, 16),
    (150, 9),
    (196, 20),
    (236, 15),
  ]) {
    b.rect(a + 4, d + 12, 3, 5, 0xff5d4030);
    for (final (dy, w) in const [(0, 5), (4, 9), (8, 11)]) {
      b.rect(a + 5 - (w >> 1), d + dy, w + 1, 5, 0xff1f4a3a);
      b.rect(a + 6 - (w >> 1), d + dy + 1, w - 1, 3, 0xff2f7a55);
    }
  }
  for (var i = 0; i < 14; i++) {
    final a = 8 + (noise(i, 3, 1) * 250).floor();
    final d = 62 + (noise(i, 5, 2) * 52).floor();
    if ((a > 60 && a < 132) || (a > 188 && a < 260)) continue;
    b.disc(a, d, 5, 0xff6d6184);
    b.disc(a - 1, d - 1, 3, 0xffaa9fb8);
  }
}

void _kiosk(Brush b, int x, int y) {
  b.shadow(x + 10, y + 55, 44);
  b.wall(x + 16, y + 36, 32, 21, 0xfff2d7a8, 0xffddbd8c);
  b.box(x + 19, y + 39, 26, 9, 0xff2c3054);
  for (var i = 0; i < 5; i++) {
    b.rect(
      x + 21 + i * 5,
      y + 43,
      3,
      5,
      const [0xffe2592b, 0xffffd23f, 0xff4fc474, 0xff7cf0ff, 0xffff6fae][i],
    );
  }
  for (var i = 0; i < 6; i++) {
    final color = i.isOdd ? 0xfff4efd8 : 0xff2f8a58;
    b.rect(x + 11 + i * 7, y + 27, 7, 8, color);
    b.rect(x + 12 + i * 7, y + 35, 5, 2, color);
  }
  b.rect(x + 11, y + 26, 42, 1, outline);
  b.roof(x + 22, y + 17, 20, 9, 11, 0xff2f8a58, 0xff246b45);
  b.ball(x + 32, y + 13, 3, 0xffffd23f);
}

void _bandstand(Brush b, int x, int y) {
  b.shadow(x + 6, y + 55, 52);
  b.box(x + 9, y + 47, 46, 10, 0xffc9c4da);
  b.rect(x + 9, y + 51, 46, 1, 0xff8d879c);
  for (final a in const [11, 22, 39, 50]) {
    b.box(x + a, y + 28, 3, 19, 0xfffffaf0);
  }
  b.rect(x + 10, y + 40, 44, 2, 0xff8d879c);
  for (var i = 14; i < 52; i += 4) {
    b.rect(x + i, y + 42, 1, 5, 0xff8d879c);
  }
  b.roof(x + 28, y + 10, 8, 17, 21, 0xffc0473a, 0xff963327);
  b.rect(x + 31, y + 3, 2, 7, outline);
  b.rect(x + 33, y + 3, 7, 4, 0xffffd23f);
}

void _garden(Brush b, int x, int y) {
  b.disc(x + 18, y + 34, 13, 0xff8a5c3a);
  b.rect(x + 18, y + 21, 28, 26, 0xff8a5c3a);
  b.disc(x + 46, y + 34, 13, 0xff8a5c3a);
  for (var j = 0; j < 3; j++) {
    b.rect(x + 10, y + 26 + j * 8, 44, 2, 0xff6b4428);
  }
  for (final (a, d) in const [(15, 28), (26, 25), (37, 29)]) {
    b.disc(x + a, y + d, 4, 0xff3f8f45);
    b.disc(x + a - 1, y + d - 1, 2, 0xff8fd06a);
  }
  for (final (a, d) in const [(46, 27), (50, 36), (42, 37)]) {
    b.rect(x + a, y + d, 3, 4, 0xfff08a2a);
    b.rect(x + a - 1, y + d - 3, 5, 3, 0xff3f8f45);
  }
  for (final (a, d) in const [(16, 40), (25, 43), (33, 39)]) {
    b.disc(x + a, y + d, 3, 0xff3f8f45);
    b.rect(x + a - 1, y + d - 1, 3, 3, 0xffd8342f);
  }
  b.rect(x + 6, y + 52, 52, 2, 0xffb9824f);
  for (var i = 7; i < 58; i += 8) {
    b.rect(x + i, y + 46, 3, 11, outline);
    b.rect(x + i, y + 47, 2, 9, 0xffd8b07a);
  }
}

void _swing(Brush b, int x, int y) {
  b.shadow(x + 6, y + 54, 52, 4);
  for (final a in const [8, 54]) {
    b.line(x + a - 5, y + 56, x + a, y + 18, outline, 3);
    b.line(x + a + 5, y + 56, x + a, y + 18, outline, 3);
  }
  b.box(x + 8, y + 16, 48, 3, 0xffe2592b);
  for (final (a, c, d) in const [(19, 0xffffd23f, 0), (37, 0xff2f6bd8, 3)]) {
    b.rect(x + a, y + 19, 1, 24 + d, 0xff3a3558);
    b.rect(x + a + 8, y + 19, 1, 24 + d, 0xff3a3558);
    b.box(x + a - 1, y + 43 + d, 11, 3, c);
  }
}

void _hopscotch(Brush b, int x, int y) {
  b.rect(x + 14, y + 4, 36, 56, 0xffcdbfa3);
  void square(int a, int d, int color, String number) {
    b.box(x + a, y + d, 11, 9, color, 0xfff4f1ff);
    b.write(number, x + a + 4, y + d + 2, outline, b.rect);
  }

  square(27, 49, 0xffff9ccb, '1');
  square(27, 39, 0xffffe27a, '2');
  square(21, 29, 0xff7cc0ea, '3');
  square(33, 29, 0xff9be08a, '4');
  square(27, 19, 0xfff6a355, '5');
  b.disc(x + 32, y + 11, 7, 0xffc3a7f0);
}

void _roundGarden(Brush b, int x, int y) {
  b.disc(x + 32, y + 36, 24, 0xffd8ccae);
  b.disc(x + 32, y + 36, 18, 0xff67a84e);
  for (var i = 0; i < 22; i++) {
    final a = i / 22 * 6.283;
    final cx = x + 32 + round(math.cos(a) * 14);
    final cy = y + 36 + round(math.sin(a) * 14);
    b.rect(cx - 2, cy - 1, 5, 4, 0xff3f8f45);
    b.rect(
      cx - 1,
      cy - 2,
      3,
      3,
      const [0xffff6fae, 0xffffe27a, 0xfff4f1ff][i % 3],
    );
  }
  b.ball(x + 32, y + 36, 6, 0xff3f9b54);
  b.disc(x + 30, y + 34, 3, 0xff6cc25a);
}

void _bikes(Brush b, int x, int y) {
  b.shadow(x + 8, y + 52, 48, 4);
  b.box(x + 8, y + 49, 48, 3, 0xff8d879c);
  for (final (a, c) in const [(10, 0xffe2592b), (34, 0xff2f6bd8)]) {
    for (final r in [a + 4, a + 17]) {
      b.disc(x + r, y + 43, 7, outline);
      b.disc(x + r, y + 43, 5, 0xffc9c4da);
      b.disc(x + r, y + 43, 4, 0xff67a84e);
      b.rect(x + r - 1, y + 42, 2, 2, outline);
    }
    b.line(x + a + 4, y + 43, x + a + 8, y + 33, c, 2);
    b.line(x + a + 8, y + 33, x + a + 15, y + 33, c, 2);
    b.line(x + a + 15, y + 33, x + a + 17, y + 43, c, 2);
    b.line(x + a + 8, y + 33, x + a + 11, y + 43, c, 2);
    b.line(x + a + 11, y + 43, x + a + 15, y + 33, c, 2);
    b.rect(x + a + 6, y + 30, 5, 2, outline);
    b.rect(x + a + 14, y + 28, 2, 5, outline);
    b.rect(x + a + 13, y + 28, 5, 2, outline);
  }
}

void _fountain(Brush b, int x, int y) {
  b.shadow(x + 4, y + 54, 56, 6);
  b.disc(x + 32, y + 38, 26, outline);
  b.disc(x + 32, y + 38, 25, 0xffaaa4bd);
  b.disc(x + 32, y + 38, 20, 0xff6b6480);
  b.disc(x + 32, y + 38, 18, 0xff4a97d8);
  b.box(x + 28, y + 20, 8, 20, 0xffc3bdd2);
  b.disc(x + 32, y + 20, 10, outline);
  b.disc(x + 32, y + 20, 9, 0xffc3bdd2);
  b.disc(x + 32, y + 19, 6, 0xff4a97d8);
  b.box(x + 30, y + 8, 4, 10, 0xffc3bdd2);
}

void paintIpe(Brush b, int x, int y) => _ipe(b, x, y);
void paintTree(Brush b, int x, int y) => _tree(b, x, y);
void paintAraucaria(Brush b, int x, int y) => _araucaria(b, x, y);
void paintLamp(Brush b, int x, int y) => _lamp(b, x, y);
void paintBench(Brush b, int x, int y) => _bench(b, x, y);

void _clipped(Brush b, num x, num y, num w, num h, void Function() draw) {
  b.canvas.save();
  b.canvas.clipRect(
    Rect.fromLTWH(x + 0.0, y + 0.0, w + 0.0, h + 0.0),
    doAntiAlias: false,
  );
  draw();
  b.canvas.restore();
}

/// Cobre a área com blocos de 64, na grade, cortando o que sobra.
void _tiles(
  Brush b,
  num x,
  num y,
  num w,
  num h,
  void Function(int x, int y, int c, int l) tile,
) => _clipped(b, x, y, w, h, () {
  for (var l = y ~/ _t; l * _t < y + h; l++) {
    for (var c = x ~/ _t; c * _t < x + w; c++) {
      tile(c * _t, l * _t, c, l);
    }
  }
});

void _dataFloor(Brush b, int x, int y, int c, int l) {
  b.rect(x, y, _t, _t, 0xff7f93a8);
  for (var i = 0; i < _t; i += 16) {
    b.rect(x + i, y, 1, _t, 0xff6c7f96);
    b.rect(x, y + i, _t, 1, 0xff6c7f96);
  }
  for (var i = 0; i < 5; i++) {
    final u = x + (noise(x, y, i) * 4).floor() * 16 + 6;
    final v = y + (noise(y, x, i) * 4).floor() * 16 + 6;
    b.rect(u, v, 4, 4, i.isOdd ? 0xff4fd6e8 : 0xffa9bdd0);
  }
}

void _planks(Brush b, int x, int y, int c, int l) {
  b.rect(x, y, _t, _t, 0xffd8c394);
  for (var j = 0; j < _t; j += 8) {
    b.rect(x, y + j + 7, _t, 1, 0xffc0a872);
    b.rect(x + (j * 3) % 40, y + j + 3, 7, 1, 0xffead9ac);
  }
}

void _ground(Brush b, Block block) {
  final r = block.area;
  final x = r.left.toInt(), y = r.top.toInt();
  final w = r.width.toInt(), h = r.height.toInt();
  switch (block.district) {
    case District.center:
      _tiles(b, x, y, w, h, (a, d, c, l) => _sidewalk(b, a, d));
    case District.data:
      _tiles(b, x, y, w, h, (a, d, c, l) => _dataFloor(b, a, d, c, l));
    case District.docks:
      _tiles(b, x, y, w, h, (a, d, c, l) => _planks(b, a, d, c, l));
    case District.hill || District.village || District.games:
      _tiles(b, x, y, w, h, (a, d, c, l) => _grass(b, a, d, c, l));
      if (block.district != District.games) break;
      _tiles(b, x, y, w, h, (a, d, c, l) {
        for (var j = 0; j < _t; j += 16) {
          for (var i = 0; i < _t; i += 16) {
            if ((i + j) % 32 == 0 && noise(a + i, d + j, 3) < .3) {
              b.rect(
                a + i + 5,
                d + j + 5,
                6,
                6,
                const [0xffff6fae, 0xffffd23f, 0xff7cc0ea][(i + j) % 3],
              );
            }
          }
        }
      });
  }
}

/// Rua deitada de 32, com meio-fio.
void _street(Brush b, CityPlan plan, int y) {
  final w = plan.width;
  _tiles(b, 0, y, w, 32, (a, d, c, l) => _cobbles(b, a, d, c, l));
  b.rect(0, y, w, 4, 0xffddd2bb);
  b.rect(0, y + 4, w, 1, 0xff6f6468);
  b.rect(0, y + 28, w, 4, 0xffddd2bb);
  b.rect(0, y + 27, w, 1, 0xff6f6468);
  for (var i = 0; i < w; i += 20) {
    b.rect(i, y, 1, 4, 0xffb2a285);
    b.rect(i, y + 28, 1, 4, 0xffb2a285);
  }
}

/// Via em pé, com faixa de pedestre em cada cruzamento.
void _lane(Brush b, CityPlan plan, int cx) {
  final top = plan.streets.first, bottom = plan.streets.last + 32;
  final m = plan.narrow ? 15 : 20;
  _tiles(
    b,
    cx - m,
    top,
    m * 2,
    bottom - top,
    (a, d, c, l) => _cobbles(b, a, d, c, l),
  );
  for (final s in const [-1, 1]) {
    b.rect(s < 0 ? cx - m : cx + m - 4, top, 4, bottom - top, 0xffddd2bb);
    b.rect(s < 0 ? cx - m + 4 : cx + m - 5, top, 1, bottom - top, 0xff6f6468);
  }
  for (final y in plan.streets) {
    _tiles(
      b,
      cx - m,
      y + 4,
      m * 2,
      24,
      (a, d, c, l) => _cobbles(b, a, d, c, l),
    );
    for (var i = cx - m + 3; i < cx + m - 4; i += 8) {
      if (y > top) b.rect(i, y - 9, 5, 8, 0xfff3eee0);
      if (y < bottom - 32) b.rect(i, y + 33, 5, 8, 0xfff3eee0);
    }
  }
}

void _water(Brush b, CityPlan plan) {
  final y = plan.water, w = plan.width, h = plan.height - y;
  b.rect(0, y, w, h, 0xff3f86c9);
  b.rect(0, y, w, 6, 0xff9a93a8);
  b.rect(0, y + 6, w, 3, 0xff245784);
  for (var i = 0; i < w; i += 11) {
    b.rect(i, y, 1, 6, 0xff6b6480);
  }
  for (var i = 0; i < w / 6; i++) {
    final a = (noise(i, 7, 1) * w).floor();
    final d = y + 12 + (noise(i, 3, 2) * (h - 18)).floor();
    b.rect(a, d, 10 + i % 3 * 3, 1, 0xff326fae);
    b.rect(a + 3, d + 2, 6, 1, 0xff5ba0dc);
  }
}

void _pier(Brush b, int x, int y, int w, int h) {
  b.rect(x - 1, y, w + 2, h + 1, outline);
  b.rect(x, y, w, h, 0xffb9824f);
  for (var j = 4; j < h; j += 7) {
    b.rect(x, y + j, w, 1, 0xff7c5233);
    b.rect(x + 8, y + j + 2, 6, 1, 0xffcf9a63);
  }
  for (final a in [x + 2, x + w - 8]) {
    b.disc(a + 3, y + h - 4, 4, 0xff8a5c3a);
    b.rect(a + 1, y + h - 7, 4, 2, 0xffd8b07a);
    b.rect(a, y + h, 6, 6, 0xff4d3322);
  }
}

void _boat(Brush b, int x, int y) {
  b.rect(x + 4, y + 30, 46, 3, 0xff245784);
  for (var j = 0; j < 9; j++) {
    b.rect(
      x + 4 + j,
      y + 21 + j,
      44 - j * 2,
      1,
      j < 3 ? 0xffe2592b : 0xffa9391f,
    );
  }
  b.rect(x + 3, y + 19, 46, 2, 0xfff4efd8);
  b.rect(x + 25, y - 6, 2, 26, 0xff5a3b27);
  for (var j = 0; j < 20; j++) {
    b.rect(
      x + 28,
      y - 4 + j,
      round(j * .8) + 1,
      1,
      j % 7 < 4 ? 0xfff4efd8 : 0xffd9d2bd,
    );
  }
  b.rect(x + 18, y - 6, 7, 4, 0xffff6fae);
}

void _lighthouse(Brush b, int x, int y) {
  for (final (a, d, r) in const [(22, 46, 11), (40, 48, 11), (50, 44, 7)]) {
    b.ball(x + a, y + d, r, 0xff85809a);
  }
  for (var j = 0; j < 34; j++) {
    final w = 16 + j ~/ 6;
    b.rect(x + 32 - (w >> 1) - 1, y + 10 + j, w + 2, 1, outline);
    b.rect(
      x + 32 - (w >> 1),
      y + 10 + j,
      w,
      1,
      (j ~/ 9).isOdd ? 0xffe2592b : 0xfff4efd8,
    );
  }
  b.box(x + 23, y + 9, 18, 2, 0xff3c3660);
  b.box(x + 26, y + 3, 12, 5, 0xff8fd0ee);
  if (b.night) b.lit(x + 27, y + 4, 10, 3, 0xffffe27a);
  b.roof(x + 29, y, 6, 3, 4, 0xffe2592b, 0xffa9391f);
}

void _props(Brush b, CityPlan plan) {
  if (plan.narrow) {
    final y = plan.water;
    _pier(b, 30, y, 96, 20);
    _boat(b, 150, y + 2);
    _lighthouse(b, 290, y - 12);
    return;
  }
  _hill(b);
  _araucaria(b, 4, 176);
  _rock(b, 62, 190);
  _araucaria(b, 126, 182);
  _bench(b, 190, 192);
  _tree(b, 4, 70);
  _bandstand(b, 704, 186);
  _garden(b, 786, 190);
  _ipe(b, 872, 180);
  _tree(b, 890, 62);
  _fountain(b, 448, 196);
  _lamp(b, 306, 62);
  _lamp(b, 590, 62);
  _bench(b, 8, 510);
  _flowerBed(b, 186, 508);
  _ipe(b, 326, 342);
  _bench(b, 398, 368);
  _kiosk(b, 450, 348);
  _bench(b, 514, 368);
  _ipe(b, 586, 342);
  _lamp(b, 312, 500);
  _swing(b, 696, 366);
  _hopscotch(b, 884, 364);
  _bikes(b, 696, 504);
  _roundGarden(b, 884, 500);
  _pier(b, 20, 604, 88, 26);
  _pier(b, 150, 604, 70, 22);
  _boat(b, 236, 606);
  _pier(b, 346, 604, 270, 20);
  _boat(b, 700, 608);
  _pier(b, 790, 604, 80, 24);
  _lighthouse(b, 890, 592);
}

/// A cena parada, refeita ao trocar o tema ou a planta.
void paintScene(Brush b, CityPlan plan) {
  _tiles(
    b,
    0,
    0,
    plan.width,
    plan.height,
    (x, y, c, l) => _grass(b, x, y, c, l),
  );
  for (final block in plan.blocks) {
    _ground(b, block);
  }
  _water(b, plan);
  // O morro fica atrás dos prédios e as ruas passam por cima.
  _props(b, plan);
  for (final y in plan.streets) {
    _street(b, plan, y);
  }
  for (final x in plan.lanes) {
    _lane(b, plan, x);
  }
  for (final MapEntry(key: id, value: spot) in plan.spots.entries) {
    final r = spot.building;
    b.shadow(r.left + 6, r.top + 60, 52, 4);
    b.canvas.save();
    b.canvas.translate(r.left, r.top);
    buildingArt[id]!(b);
    b.canvas.restore();
  }
  if (!b.night) return;
  // Luz na porta de cada prédio, em degraus.
  b.blend = BlendMode.plus;
  for (final spot in plan.spots.values) {
    final base = spot.top + 70;
    for (final r in const [26, 17]) {
      b.disc(spot.center, base, r, 0x333c280a, (x, y, w, h, color) {
        b.lit(x, base + round((y - base) * .4), w, 1, color);
      });
    }
  }
  b.blend = BlendMode.srcOver;
}

/// Movimento de fundo: água, fumaça, lâmpadas, ponteiros e antenas.
void paintAlive(Brush b, CityPlan plan, double t) {
  for (var i = 0; i < plan.width / 12; i++) {
    final f = (t * .4 + noise(i, 2, 4)) % 1;
    if (f >= .45) continue;
    b.lit(
      (noise(i, 9, 1) * plan.width).floor() + round(f * 8),
      plan.water +
          12 +
          (noise(i, 4, 7) * (plan.height - plan.water - 16)).floor(),
      round(8 - f * 10) + 2,
      1,
      b.night ? 0x80a0beff : 0xb3ffffff,
    );
  }
  void at(String id, void Function() draw) {
    final r = plan.spots[id]!.building;
    b.canvas.save();
    b.canvas.translate(r.left, r.top);
    draw();
    b.canvas.restore();
  }

  at('cinetela', () {
    for (var i = 0; i < 14; i++) {
      final on = (i + (t * 5).floor()) % 3 == 0;
      b.lit(5 + i * 4, 34, 2, 2, on ? 0xffffffff : 0xfff08a2a);
      b.lit(5 + i * 4, 42, 2, 2, on ? 0xfff08a2a : 0xffffffff);
    }
  });
  at('pizzaria', () {
    for (var i = 0; i < 3; i++) {
      final f = (t * .35 + i / 3) % 1;
      b.opacity = 1 - f;
      b.disc(
        50 + round(math.sin(f * 6 + i) * 3),
        3 - round(f * 26),
        2 + round(f * 4),
        0xffeef0fb,
        b.lit,
      );
    }
    b.opacity = 1;
  });
  at('gerenciador-de-tarefas', () {
    final a = t * .8;
    b.line(
      32,
      26,
      32 + round(math.sin(a) * 8),
      26 - round(math.cos(a) * 8),
      outline,
      1,
      b.lit,
    );
    b.line(
      32,
      26,
      32 + round(math.sin(a / 12 + 1) * 5),
      26 - round(math.cos(a / 12 + 1) * 5),
      0xffd8342f,
      2,
      b.lit,
    );
  });
  at('spark-clima', () {
    final a = t * 5;
    for (var i = 0; i < 3; i++) {
      final d = a + i * 2.09;
      b.line(
        53,
        13,
        53 + round(math.cos(d) * 9),
        13 + round(math.sin(d) * 9),
        0xfff4f1ff,
        1,
        b.lit,
      );
    }
    b.lit(52, 12, 3, 3, 0xffd8342f);
  });
  at('chat-online-tcp-udp', () {
    final f = (t * .7) % 1;
    final r = 8 + round(f * 7);
    b.opacity = 1 - f;
    for (final s in const [-1, 1]) {
      b.lit(32 + s * r, 15, 2, 9, 0xff7cf0ff);
      b.lit(32 + s * r - s * 2, 13, 2, 2, 0xff7cf0ff);
      b.lit(32 + s * r - s * 2, 24, 2, 2, 0xff7cf0ff);
    }
    b.opacity = 1;
  });
  at('omarchy', () {
    if ((t * 2).floor().isOdd) b.lit(12, 44, 3, 1, 0xffffffff);
  });
  at('sistema-solar', () {
    final a = t * .6;
    b.disc(
      32 + round(math.cos(a) * 29),
      16 + round(math.sin(a) * 7),
      3,
      0xfff6c453,
      b.lit,
    );
    b.disc(
      32 + round(math.cos(a + 2.6) * 26),
      16 + round(math.sin(a + 2.6) * 10),
      2,
      0xff7cf0ff,
      b.lit,
    );
  });
  if (plan.narrow) return;
  // Água do chafariz.
  final f = (t * 1.5) % 1;
  for (final s in const [-1, 1]) {
    b.lit(
      480 + s * round(f * 12),
      204 + round(f * f * 22),
      2,
      4,
      0xffbfe4ff,
    );
  }
}
