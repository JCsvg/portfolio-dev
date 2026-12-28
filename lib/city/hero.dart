/// O personagem de tranças com contas, em quadros de 64 x 64 com contorno
/// automático. Os pés ficam em (32, 61).
library;

import 'dart:typed_data';
import 'dart:ui';

import 'city_map.dart';

const heroWidth = 64, heroHeight = 64;

/// Recorte do quadro com a cabeça, para o canto da página.
const heroHead = Rect.fromLTWH(10, 4, 44, 44);

// O corpo é desenhado em 32 x 44 e posto aqui dentro do quadro, com espaço
// para o cabelo.
const _dx = 16, _dy = 18;

// Cor da jaqueta e da sombra. A loja de roupas troca entre elas.
const jackets = [
  (0xff4890ff, 0xff254bb8),
  (0xffe2592b, 0xffa93a17),
  (0xff2f9a58, 0xff1f6e3d),
  (0xffe8b72a, 0xffa87f10),
  (0xff9a5fd0, 0xff6d3fa0),
];

const _ink = 0xff1f142e, _white = 0xffffffff, _mouth = 0xff5d2a1e;
const _skin = 0xff8f4a2f, _light = 0xffc57746, _dark = 0xff63303f;

// Cabelo castanho.
const _deepHair = 0xff21100c, _shadeHair = 0xff3a1e14, _baseHair = 0xff5a3220;
const _lightHair = 0xff8a5533, _partHair = 0xff7a3f34;
// Contas douradas.
const _bead = 0xffffcf4a, _beadShade = 0xffc98a1e, _beadShine = 0xfffff0b0;

/// Camada de pontos nas coordenadas do corpo. Zero é vazio.
class _Layer {
  _Layer([Uint32List? source])
    : d = source == null
          ? Uint32List(heroWidth * heroHeight)
          : Uint32List.fromList(source);
  final Uint32List d;

  bool _inside(int x, int y) =>
      x + _dx >= 0 &&
      y + _dy >= 0 &&
      x + _dx < heroWidth &&
      y + _dy < heroHeight;

  void px(int x, int y, int color) {
    if (_inside(x, y)) d[(y + _dy) * heroWidth + x + _dx] = color;
  }

  int read(int x, int y) =>
      _inside(x, y) ? d[(y + _dy) * heroWidth + x + _dx] : 0;

  void r(int x, int y, int w, int h, int color) {
    for (var j = y; j < y + h; j++) {
      for (var i = x; i < x + w; i++) {
        px(i, j, color);
      }
    }
  }

  void spans(int y, List<(int, int)> list, int color) {
    for (var i = 0; i < list.length; i++) {
      final (a, b) = list[i];
      r(a, y + i, b - a + 1, 1, color);
    }
  }
}

/// Corpo, roupa, pele e rosto. O alto da cabeça fica sob o cabelo.
void _body(_Layer c, Facing facing, int step, int jacket) {
  final r = c.r;
  final side = facing == Facing.side, back = facing == Facing.back;
  final front = facing == Facing.front;
  final (blue, shade) = jackets[jacket];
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
    r(14 + swing * 2, 31, 4, 3, _skin);
  } else {
    r(5, 24 + swing, 3, 7, blue);
    r(24, 24 - swing, 3, 7, shade);
    r(5, 31 + swing, 3, 3, _skin);
    r(24, 31 - swing, 3, 3, _skin);
  }
  // Pescoço e alto da cabeça.
  r(13, 20, 6, 3, _dark);
  c.spans(
    4,
    side
        ? const [(14, 20), (13, 22), (12, 23), (12, 23), (12, 24), (12, 24)]
        : const [(11, 20), (10, 21), (9, 22), (9, 22), (8, 23), (8, 23)],
    _skin,
  );
  if (back) {
    r(8, 10, 16, 9, _skin);
    c.spans(19, const [(10, 21)], _skin);
    r(7, 13, 1, 4, _skin);
    r(24, 13, 1, 4, _skin);
    r(21, 7, 2, 12, _dark);
    r(10, 19, 12, 1, _dark);
    r(11, 6, 4, 2, _light);
    r(8, 14, 1, 2, _dark);
    r(23, 14, 1, 2, _dark);
    return;
  }
  if (side) {
    r(12, 10, 13, 10, _skin);
    r(24, 14, 3, 3, _light);
    r(14, 9, 11, 3, _light);
    r(20, 12, 3, 4, _ink);
    r(21, 12, 1, 1, _white);
    r(21, 18, 3, 1, _mouth);
    r(12, 13, 3, 4, _light);
    r(13, 14, 1, 2, _dark);
    r(14, 19, 8, 1, _dark);
  } else {
    r(8, 10, 16, 10, _skin);
    r(7, 13, 1, 4, _skin);
    r(24, 13, 1, 4, _skin);
    r(12, 9, 8, 3, _light);
    r(15, 13, 2, 4, _light);
    for (final a in const [10, 19]) {
      r(a, 12, 3, 4, _ink);
      r(a, 12, 1, 1, _white);
    }
    r(13, 18, 6, 1, _mouth);
    r(14, 19, 4, 1, _light);
    r(9, 19, 3, 1, _dark);
    r(20, 19, 3, 1, _dark);
  }
}

/// Uma trança de (x0, y0) até (x1, y1), com a conta na ponta.
void _braid(_Layer lay, int x0, int y0, int x1, int y1) {
  for (var y = y0; y <= y1; y++) {
    final t = (y - y0) / (y1 - y0 < 1 ? 1 : y1 - y0);
    final x = (x0 + (x1 - x0) * t + .5).floor(), k = (y - y0) % 3;
    lay.px(x, y, const [_baseHair, _lightHair, _shadeHair][k]);
    lay.px(x + 1, y, const [_lightHair, _baseHair, _shadeHair][k]);
    lay.px(x + 2, y, _deepHair);
  }
  lay.r(x1, y1 + 1, 3, 2, _bead);
  lay.px(x1 + 2, y1 + 1, _beadShade);
  lay.px(x1 + 2, y1 + 2, _beadShade);
  lay.px(x1, y1 + 1, _beadShine);
  lay.px(x1 + 1, y1 + 3, _shadeHair);
}

/// Couro cabeludo: luz de cima e da esquerda, borda escura embaixo.
void _cap(_Layer c, List<List<(int, int)>> rows, int cx) {
  final mask = <(int, int)>{
    for (var i = 0; i < rows.length; i++)
      for (final (a, b) in rows[i])
        for (var x = a; x <= b; x++) (x, 1 + i),
  };
  for (final (x, y) in mask) {
    final v = (x + .5 - cx) / 10 * .55 + (y + .5 - 5) / 7 * .85;
    var color = v < -.6
        ? _lightHair
        : v > .42
        ? _shadeHair
        : _baseHair;
    if (!mask.contains((x + 1, y + 1)) || !mask.contains((x, y + 1))) {
      color = v > .1 ? _deepHair : _shadeHair;
    } else if (!mask.contains((x, y - 1)) && v < .1) {
      color = _lightHair;
    }
    c.px(x, y, color);
  }
}

/// Tranças com contas. [back] recebe o que fica atrás do corpo.
void _hair(_Layer c, _Layer back, Facing facing) {
  // Riscas entre as tranças, só onde já há o que riscar.
  void part(List<(int, int)> points) {
    for (final (x, y) in points) {
      if (c.read(x, y) != 0) c.px(x, y, _partHair);
    }
  }

  switch (facing) {
    case Facing.front:
      for (final (x0, x1, y1) in const [
        (5, -1, 22),
        (23, 30, 22),
        (6, 2, 27),
        (23, 27, 27),
      ]) {
        _braid(back, x0, 8, x1, y1);
      }
      _cap(c, const [
        [(12, 19)],
        [(10, 21)],
        [(8, 23)],
        [(7, 24)],
        [(6, 25)],
        [(6, 25)],
        [(6, 25)],
        [(6, 25)],
        [(6, 11), (20, 25)],
        [(6, 8), (23, 25)],
        [(6, 7), (24, 25)],
      ], 16);
      for (var y = 2; y < 8; y++) {
        part([(11 - y ~/ 4, y), (16, y), (20 + y ~/ 4, y)]);
      }
      part([
        for (final x in const [8, 9, 10, 13, 14, 18, 19, 22, 23]) (x, 5),
      ]);
      for (final (x0, y0, x1, y1) in const [
        (5, 9, 3, 24),
        (24, 9, 26, 24),
        (7, 10, 6, 29),
        (22, 10, 23, 29),
      ]) {
        _braid(c, x0, y0, x1, y1);
      }
    case Facing.side:
      for (final (x0, x1, y1) in const [(10, 2, 26), (11, 5, 30)]) {
        _braid(back, x0, 8, x1, y1);
      }
      _cap(c, const [
        [(13, 19)],
        [(11, 22)],
        [(10, 23)],
        [(9, 24)],
        [(8, 25)],
        [(8, 25)],
        [(8, 25)],
        [(8, 23)],
        [(8, 19)],
        [(8, 16)],
        [(8, 15)],
        [(8, 12)],
        [(8, 12)],
        [(9, 12)],
        [(9, 12)],
        [(10, 12)],
      ], 15);
      for (var y = 2; y < 9; y++) {
        part([(14 - y ~/ 3, y), (19 - y ~/ 4, y)]);
      }
      part([
        for (final x in const [10, 11, 16, 17, 21, 22]) (x, 5),
      ]);
      for (final (x0, y0, x1, y1) in const [
        (8, 9, 5, 25),
        (11, 11, 9, 28),
        (14, 10, 13, 22),
      ]) {
        _braid(c, x0, y0, x1, y1);
      }
    case Facing.back:
      _cap(c, const [
        [(12, 19)],
        [(10, 21)],
        [(8, 23)],
        [(7, 24)],
        [(6, 25)],
        [(6, 25)],
        [(6, 25)],
        [(6, 25)],
        [(6, 25)],
        [(6, 25)],
      ], 16);
      for (var y = 2; y < 9; y++) {
        part([(11 - y ~/ 4, y), (16, y), (20 + y ~/ 4, y)]);
      }
      part([
        for (final x in const [8, 9, 13, 14, 18, 19, 22, 23]) (x, 5),
      ]);
      for (final (x0, x1, y1) in const [
        (4, 2, 23),
        (25, 27, 23),
        (7, 5, 28),
        (22, 24, 28),
        (10, 9, 30),
        (19, 20, 30),
        (13, 13, 27),
        (16, 16, 29),
      ]) {
        _braid(c, x0, 8 + (x0 - 14).abs() % 3, x1, y1);
      }
  }
}

/// Os 64 x 64 pontos de um quadro, linha a linha, em ARGB.
Uint32List heroPixels(Facing facing, [int step = 0, int jacket = 0]) {
  final body = _Layer();
  _body(body, facing, step, jacket);
  // O cabelo se desenha sobre uma cópia do corpo, para ler a pele.
  final over = _Layer(body.d), back = _Layer();
  _hair(over, back, facing);
  final d = body.d;
  final hair = Uint32List(d.length);
  for (var i = 0; i < d.length; i++) {
    if (over.d[i] != d[i]) hair[i] = over.d[i];
  }
  // Sombra do cabelo na pele.
  for (var i = heroWidth; i < d.length; i++) {
    final covered = hair[i] != 0 || (back.d[i] != 0 && d[i] == 0);
    if (!covered &&
        (d[i] == _skin || d[i] == _light) &&
        hair[i - heroWidth] != 0) {
      d[i] = _dark;
    }
  }
  for (var i = 0; i < d.length; i++) {
    if (hair[i] != 0) {
      d[i] = hair[i];
    } else if (d[i] == 0 && back.d[i] != 0) {
      d[i] = back.d[i];
    }
  }
  // Contorno: pinta o vazio que encosta em cor.
  bool full(int x, int y) =>
      x >= 0 &&
      y >= 0 &&
      x < heroWidth &&
      y < heroHeight &&
      d[y * heroWidth + x] != 0;
  final edge = <int>[
    for (var y = 0; y < heroHeight; y++)
      for (var x = 0; x < heroWidth; x++)
        if (!full(x, y) &&
            (full(x + 1, y) ||
                full(x - 1, y) ||
                full(x, y + 1) ||
                full(x, y - 1)))
          y * heroWidth + x,
  ];
  for (final i in edge) {
    d[i] = _ink;
  }
  return d;
}

typedef _Run = (Rect, int);

final _cache = <(Facing, int, int), List<_Run>>{};

/// Junta pontos vizinhos da mesma cor para desenhar menos.
List<_Run> _frame(Facing facing, int step, int jacket) {
  final pixels = heroPixels(facing, step, jacket);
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

/// Desenha o quadro do personagem com o canto superior esquerdo na origem.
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
  canvas.translate(x.toDouble(), y - 61);
  if (side < 0) canvas.scale(-1, 1);
  canvas.translate(-32, 0);
  paintHeroFrame(canvas, facing: facing, step: step, jacket: jacket);
  canvas.restore();
}
