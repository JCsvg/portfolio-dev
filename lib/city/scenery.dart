/// Chão, enfeites e o movimento de fundo da cidade.
library;

import 'dart:math' as math;
import 'dart:ui';

import 'brush.dart';
import 'buildings.dart';
import 'city_map.dart';

const _t = tileSize;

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

void _street(Brush b, int c, int l) {
  final x = c * _t, y = l * _t;
  _cobbles(b, x, y, c, l);
  final north = isStreet(c, l - 1), south = isStreet(c, l + 1);
  final west = c == 0 || isStreet(c - 1, l);
  final east = c == columns - 1 || isStreet(c + 1, l);
  void curb(int a, int d, int w, int h) {
    b.rect(a, d, w, h, 0xffddd2bb);
    if (w > h) {
      for (var i = 0; i < w; i += 16) {
        b.rect(a + i, d, 1, h, 0xffb2a285);
      }
    } else {
      for (var i = 0; i < h; i += 16) {
        b.rect(a, d + i, w, 1, 0xffb2a285);
      }
    }
  }

  if (!north) {
    curb(x, y, _t, 8);
    b.rect(x, y + 8, _t, 2, 0xff6f6468);
  }
  if (!south) {
    curb(x, y + _t - 8, _t, 8);
    b.rect(x, y + _t - 10, _t, 2, 0xff6f6468);
  }
  if (!west) {
    curb(x, y, 8, _t);
    b.rect(x + 8, y, 2, _t, 0xff6f6468);
  }
  if (!east) {
    curb(x + _t - 8, y, 8, _t);
    b.rect(x + _t - 10, y, 2, _t, 0xff6f6468);
  }
  final exits = [north, south, west, east].where((v) => v).length;
  if (exits > 2) {
    if (north) {
      for (var i = 12; i < 52; i += 10) {
        b.rect(x + i, y + 1, 6, 8, 0xfff3eee0);
      }
    }
    if (south) {
      for (var i = 12; i < 52; i += 10) {
        b.rect(x + i, y + 55, 6, 8, 0xfff3eee0);
      }
    }
  } else if (noise(c, l, 31) < .22 && west && east && !north && !south) {
    b.ball(x + 32, y + 32, 5, 0xff8d817c, 0xff6f6468);
    b.rect(x + 29, y + 31, 7, 1, 0xff6f6468);
    b.rect(x + 29, y + 34, 7, 1, 0xff6f6468);
  }
}

void _water(Brush b, int c, int l) {
  final x = c * _t, y = l * _t;
  b.rect(x, y, _t, _t, 0xff3f86c9);
  for (var i = 0; i < 9; i++) {
    final a = x + (noise(c, l, i) * 48).floor();
    final d = y + (noise(l, c, i + 9) * 60).floor();
    b.rect(a, d, 10 + (i % 3) * 3, 1, 0xff326fae);
    b.rect(a + 3, d + 2, 6, 1, 0xff5ba0dc);
  }
  if (l < rows - 1 && noise(c, l, 21) < .6) {
    final a = x + 16 + (noise(c, l, 22) * 26).floor();
    final d = y + 16 + (noise(l, c, 23) * 26).floor();
    b.disc(a, d, 6, 0xff2f7a45);
    b.disc(a - 1, d - 1, 4, 0xff4aa45a);
    b.rect(a, d - 1, 6, 2, 0xff3f86c9);
    if (noise(c, l, 24) < .5) {
      b.rect(a - 4, d - 4, 4, 3, 0xffff9ccb);
      b.rect(a - 3, d - 5, 2, 1, 0xffffd0e6);
    }
  }
  bool land(int a, int d) =>
      a >= 0 &&
      a < columns &&
      d >= 0 &&
      d < rows &&
      !isWater(a, d) &&
      !'=D'.contains(tileAt(a, d));
  void wall(int a, int d, int w, int h) {
    b.rect(a, d, w, h, 0xff9a93a8);
    for (var i = 0; i < _t; i += 11) {
      if (w > h) {
        b.rect(a + i, d, 1, h, 0xff6b6480);
      } else {
        b.rect(a, d + i, w, 1, 0xff6b6480);
      }
    }
  }

  if (land(c, l - 1) || tileAt(c, l - 1) == '#') {
    wall(x, y, _t, 7);
    b.rect(x, y + 7, _t, 3, 0xff245784);
  }
  if (land(c - 1, l)) {
    wall(x, y, 6, _t);
    b.rect(x + 6, y, 2, _t, 0xff245784);
  }
  if (land(c + 1, l)) {
    wall(x + _t - 6, y, 6, _t);
    b.rect(x + _t - 8, y, 2, _t, 0xff245784);
  }
}

void _bridge(Brush b, int c, int l) {
  final x = c * _t, y = l * _t;
  _water(b, c, l);
  b.rect(x, y + 52, _t, 8, 0xff245784);
  b.box(x, y + 8, _t, 46, 0xffb9824f);
  for (var i = 0; i < _t; i += 8) {
    b.rect(x + i, y + 8, 1, 46, 0xff7c5233);
    b.rect(x + i + 2, y + 12, 4, 1, 0xffcf9a63);
  }
  for (final d in [y + 4, y + 52]) {
    b.box(x, d, _t, 5, 0xffd8b07a);
    for (var i = 4; i < _t; i += 18) {
      b.box(x + i, d - 5, 5, 11, 0xff8a5c3a);
      b.rect(x + i, d - 5, 5, 2, 0xffe6c794);
    }
  }
}

void _pier(Brush b, int c, int l) {
  final x = c * _t, y = l * _t;
  _water(b, c, l);
  final west = tileAt(c - 1, l) == 'D', east = tileAt(c + 1, l) == 'D';
  final a = x + (west ? 0 : 10);
  final w = _t - (west ? 0 : 10) - (east ? 0 : 10);
  for (final p in const [14, 44]) {
    b.rect(x + p, y + 44, 6, 12, 0xff4d3322);
    b.rect(x + p - 2, y + 55, 10, 2, 0xff245784);
  }
  b.rect(
    a - (west ? 0 : 1),
    y,
    w + (west ? 0 : 1) + (east ? 0 : 1),
    48,
    outline,
  );
  b.rect(a, y, w, 46, 0xffb9824f);
  for (var j = 4; j < 46; j += 7) {
    b.rect(a, y + j, w, 1, 0xff7c5233);
    b.rect(x + (j % 14 != 0 ? 20 : 38), y + j - 6, 1, 6, 0xff7c5233);
    b.rect(x + 8, y + j + 2, 6, 1, 0xffcf9a63);
  }
  for (final p in const [12, 46]) {
    b.ball(x + p + 3, y + 42, 4, 0xff8a5c3a);
    b.rect(x + p + 1, y + 39, 4, 2, 0xffd8b07a);
  }
  if (c == 2 || c == 12) {
    b.box(x + 20, y + 12, 14, 14, 0xff8a5c3a);
    b.line(x + 20, y + 12, x + 33, y + 25, 0xff6e472c);
    b.line(x + 33, y + 12, x + 20, y + 25, 0xff6e472c);
  }
  if (c == 7 || c == 13) {
    b.ball(x + 34, y + 22, 8, 0xffa9391f);
    b.rect(x + 26, y + 19, 17, 2, 0xff3a3558);
    b.rect(x + 26, y + 25, 17, 2, 0xff3a3558);
  }
}

void _boat(Brush b, int c, int l) {
  final x = c * _t, y = l * _t;
  _water(b, c, l);
  b.rect(x + 10, y + 46, 46, 3, 0xff245784);
  for (var j = 0; j < 9; j++) {
    b.rect(
      x + 10 + j,
      y + 36 + j,
      44 - j * 2,
      1,
      j < 3 ? 0xffe2592b : 0xffa9391f,
    );
  }
  b.rect(x + 9, y + 34, 46, 2, 0xfff4efd8);
  b.rect(x + 31, y + 6, 2, 28, 0xff5a3b27);
  for (var j = 0; j < 22; j++) {
    b.rect(
      x + 34,
      y + 8 + j,
      round(j * .8) + 1,
      1,
      j % 7 < 4 ? 0xfff4efd8 : 0xffd9d2bd,
    );
  }
  b.rect(x + 24, y + 6, 7, 4, 0xffff6fae);
}

void _lighthouse(Brush b, int c, int l) {
  final x = c * _t, y = l * _t;
  _water(b, c, l);
  for (final (a, d, r) in const [(22, 50, 11), (40, 52, 11), (50, 48, 7)]) {
    b.ball(x + a, y + d, r, 0xff85809a);
  }
  for (var j = 0; j < 36; j++) {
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

void _windmill(Brush b, int x, int y) {
  b.shadow(x + 18, y + 55, 28);
  for (var j = 0; j < 36; j++) {
    final w = 12 + j ~/ 4;
    b.rect(x + 32 - (w >> 1) - 1, y + 22 + j, w + 2, 1, outline);
    b.rect(
      x + 32 - (w >> 1),
      y + 22 + j,
      w,
      1,
      j % 6 == 5 ? 0xffb9aa8c : 0xffe4d8bc,
    );
  }
  b.door(x + 28, y + 46, 8, 12);
  b.roof(x + 27, y + 13, 10, 9, 4, 0xff3d5aa8, 0xff2f477f);
  for (final (i, j) in const [(-1, -1), (1, -1), (-1, 1), (1, 1)]) {
    b.line(x + 32, y + 27, x + 32 + i * 19, y + 27 + j * 19, outline, 2);
    for (var k = 7; k < 19; k += 3) {
      b.line(
        x + 32 + i * k,
        y + 27 + j * k,
        x + 32 + i * (k - 4),
        y + 27 + j * (k + 2),
        0xfff4efd8,
        2,
      );
    }
  }
  b.ball(x + 32, y + 27, 3, 0xffe2592b);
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

void _statue(Brush b, int x, int y) {
  b.shadow(x + 14, y + 55, 36);
  b.box(x + 18, y + 46, 28, 11, 0xffaaa4bd);
  b.box(x + 23, y + 36, 18, 10, 0xffc3bdd2);
  b.rect(x + 26, y + 39, 12, 3, 0xff8a5c3a);
  b.box(x + 22, y + 14, 20, 20, 0xff8d879c);
  b.box(x + 26, y + 18, 12, 12, 0xffc9c4da);
  b.rect(x + 29, y + 21, 6, 6, 0xff4fc474);
  for (var i = 24; i < 42; i += 5) {
    b.rect(x + i, y + 10, 2, 4, 0xffc9c4da);
    b.rect(x + i, y + 34, 2, 3, 0xffc9c4da);
    b.rect(x + 18, y + i - 8, 4, 2, 0xffc9c4da);
    b.rect(x + 42, y + i - 8, 4, 2, 0xffc9c4da);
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

const Map<String, void Function(Brush, int, int)> _props = {
  'I': _ipe,
  'T': _tree,
  'A': _araucaria,
  'L': _lamp,
  'K': _bench,
  'F': _flowerBed,
  'R': _rock,
  'o': _fountain,
  'n': _windmill,
  'q': _kiosk,
  'c': _bandstand,
  'h': _garden,
  'e': _statue,
  's': _swing,
  'm': _hopscotch,
  'j': _roundGarden,
  'z': _bikes,
};

/// A cena parada, refeita ao trocar o tema.
void paintScene(Brush b) {
  for (var l = 0; l < rows; l++) {
    for (var c = 0; c < columns; c++) {
      final x = c * _t, y = l * _t;
      switch (tileAt(c, l)) {
        case '#':
          _street(b, c, l);
        case '=':
          _bridge(b, c, l);
        case 'W':
          _water(b, c, l);
        case 'D':
          _pier(b, c, l);
        case 'b':
          _boat(b, c, l);
        case 'f':
          _lighthouse(b, c, l);
        case 'P' || 'o':
          _sidewalk(b, x, y);
        default:
          _grass(b, x, y, c, l);
      }
    }
  }
  _hill(b);
  for (var l = 0; l < rows; l++) {
    for (var c = 0; c < columns; c++) {
      final x = c * _t, y = l * _t;
      final id = buildings[(c: c, l: l)];
      if (id == null) {
        _props[tileAt(c, l)]?.call(b, x, y);
      } else {
        b.shadow(x + 6, y + 60, 52, 4);
        b.canvas.save();
        b.canvas.translate(x.toDouble(), y.toDouble());
        buildingArt[id]!(b);
        b.canvas.restore();
      }
    }
  }
  // Ipês e bancos da praça.
  _ipe(b, 2 * _t, 3 * _t);
  _ipe(b, 4 * _t, 3 * _t);
  _bench(b, 2 * _t, 4 * _t);
  _bench(b, 4 * _t, 4 * _t);
  if (!b.night) return;
  // Luz dos postes, em degraus.
  b.blend = BlendMode.plus;
  for (var l = 0; l < rows; l++) {
    for (var c = 0; c < columns; c++) {
      if (tileAt(c, l) != 'L') continue;
      for (final r in const [26, 17, 11]) {
        b.disc(c * _t + 32, l * _t + 18, r, 0x4c46340c, b.lit);
      }
    }
  }
  for (final place in places.values) {
    final base = (place.l + 1) * _t + 4;
    for (final r in const [26, 17]) {
      b.disc(place.c * _t + 32, base, r, 0x383c280a, (x, y, w, h, color) {
        b.lit(x, base + round((y - base) * .45), w, 1, color);
      });
    }
  }
  b.blend = BlendMode.srcOver;
}

/// Movimento de fundo: água, fumaça, lâmpadas, ponteiros e antenas.
void paintAlive(Brush b, double t) {
  for (var l = 0; l < rows; l++) {
    for (var c = 0; c < columns; c++) {
      if (!'Wbf'.contains(tileAt(c, l))) continue;
      for (var i = 0; i < 3; i++) {
        final f = (t * .4 + noise(c, l, i)) % 1;
        if (f >= .45) continue;
        b.lit(
          c * _t + 10 + (noise(l, c, i) * 40).floor() + round(f * 8),
          l * _t + 12 + (noise(c, l, i + 3) * 42).floor(),
          round(8 - f * 10) + 2,
          1,
          b.night ? 0x80a0beff : 0xb3ffffff,
        );
      }
    }
  }
  void at(String id, void Function() draw) {
    final p = places[id]!;
    b.canvas.save();
    b.canvas.translate(p.c * _t + 0.0, p.l * _t + 0.0);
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
  if (b.night) {
    // Facho do farol.
    final a = math.sin(t * 1.4);
    const x = 15 * _t + 32.0, y = 9 * _t + 5.0;
    b.canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..lineTo(x + a * 96, y - 14)
        ..lineTo(x + a * 96, y + 16)
        ..close(),
      Paint()..color = const Color(0x1afff6cc),
    );
  }
  // Água do chafariz.
  final f = (t * 1.5) % 1;
  for (final s in const [-1, 1]) {
    b.lit(
      3 * _t + 32 + s * round(f * 12),
      4 * _t + 8 + round(f * f * 22),
      2,
      4,
      0xffbfe4ff,
    );
  }
}
