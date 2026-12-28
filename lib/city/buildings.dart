/// Os 17 prédios, cada um em um quadro de 64 x 64 com a porta embaixo.
library;

import 'dart:math' as math;

import 'brush.dart';

/// Observatório no alto de uma pedra, com escada.
void _solar(Brush b) {
  for (var j = 0; j < 20; j++) {
    final w = 44 + j;
    b.rect(32 - (w >> 1) - 1, 44 + j, w + 2, 1, 0xff3f3858);
    b.rect(32 - (w >> 1), 44 + j, w, 1, j < 4 ? 0xffa99bb0 : 0xff847491);
  }
  for (var j = 0; j < 5; j++) {
    b.box(24 - j, 45 + j * 4, 16 + j * 2, 3, 0xffd6cfdf);
  }
  b.wall(12, 27, 40, 18, 0xffe6e2f2, 0xffc6c0da);
  b.door(27, 32, 10, 13, 0xff4b4f86);
  b.window(15, 31, 7, 7);
  b.window(42, 31, 7, 7);
  void dome(num x, num y, num w, num h, int color) {
    if (y < 26) b.rect(x, y, w, h, color);
  }

  b.disc(32, 26, 23, outline, dome);
  b.disc(32, 26, 22, 0xff8b98d6, dome);
  b.disc(27, 23, 13, 0xffa9b6ee, dome);
  b.rect(29, 4, 7, 22, 0xff262a55);
  b.line(32, 19, 46, 6, outline, 7);
  b.line(33, 19, 46, 7, 0xffcfd6f7, 5);
  b.rect(46, 4, 7, 7, outline);
  b.rect(47, 5, 5, 5, 0xff8fd0ee);
  b.rect(9, 25, 46, 3, 0xff5a5f9c);
}

/// Estacionamento com cancela, câmera e carro com placa.
void _alpr(Brush b) {
  b.wall(4, 14, 56, 34, 0xff7d86a8);
  b.rect(4, 14, 56, 7, 0xff5a6288);
  b.write('PARE', 7, 15, 0xffffd23f, b.rect);
  b.box(9, 24, 46, 24, 0xff2c3054);
  for (var j = 26; j < 46; j += 5) {
    b.rect(9, j, 46, 1, 0xff464b7c);
  }
  b.roof(8, 8, 48, 6, 4, 0xff4b5480, 0xff3c4470);
  b.box(14, 36, 34, 13, 0xffe2592b);
  b.box(19, 29, 23, 9, 0xffe2592b);
  b.glass(21, 31, 9, 6);
  b.glass(32, 31, 8, 6);
  b.box(16, 45, 8, 7, 0xff14142a);
  b.box(38, 45, 8, 7, 0xff14142a);
  b.lit(15, 39, 4, 3, 0xffffe9a8);
  b.lit(43, 39, 4, 3, 0xffffe9a8);
  b.box(23, 40, 17, 7, 0xfff4f1ff);
  b.write('JC27', 24, 41, outline, b.rect);
  b.box(3, 44, 6, 18, 0xfff6c453);
  b.rect(3, 50, 6, 3, outline);
  b.box(9, 52, 50, 4, 0xfff4f1ff);
  for (var i = 14; i < 58; i += 12) {
    b.rect(i, 52, 6, 4, 0xffd8342f);
  }
  b.box(56, 2, 3, 14, 0xff3a3558);
  b.box(50, 2, 10, 6, 0xffc9c4da);
  b.lit(50, 4, 3, 3, 0xffff3b4e);
}

/// Universidade com frontão, colunas e bandeira.
void _campus(Brush b) {
  b.box(2, 52, 60, 10, 0xffb9b3c8);
  b.rect(2, 56, 60, 1, 0xff8d879c);
  b.rect(2, 59, 60, 1, 0xff8d879c);
  b.wall(7, 26, 50, 26, 0xffefe6d2);
  for (final x in const [10, 19, 42, 51]) {
    b.box(x, 29, 4, 23, 0xfffffaf0);
    b.rect(x + 2, 29, 2, 23, 0xffd5cab0);
  }
  for (final x in const [14, 46]) {
    b.window(x, 31, 4, 7);
    b.window(x, 42, 4, 7);
  }
  b.door(27, 36, 10, 16, 0xff3d5aa8);
  for (var j = 0; j < 13; j++) {
    final w = 8 + j * 4;
    b.rect(32 - (w >> 1) - 1, 12 + j, w + 2, 1, outline);
    b.rect(32 - (w >> 1), 12 + j, w, 1, 0xff3d5aa8);
  }
  b.box(4, 25, 56, 3, 0xffd9d0ba);
  b.ball(32, 20, 4, 0xfffffaf0);
  b.rect(32, 17, 1, 4, outline);
  b.rect(32, 20, 3, 1, outline);
  b.rect(32, 0, 2, 12, 0xff6b6480);
  b.rect(34, 1, 11, 7, 0xffffd23f);
  b.rect(34, 4, 11, 2, 0xff2f8a58);
}

/// Cinema: fachada vermelha, letreiro vertical e marquise de lâmpadas.
void _cinema(Brush b) {
  b.wall(6, 16, 52, 46, 0xffa92f45, 0xff8a2438);
  b.roof(10, 11, 44, 5, 3, 0xffe2592b, 0xffb9431f);
  b.box(27, 1, 11, 32, 0xff14142a);
  for (var i = 0; i < 4; i++) {
    b.write('CINE'[i], 31, 4 + i * 7, 0xffffe27a);
  }
  b.box(3, 34, 58, 10, 0xfffff1c9);
  b.write('CINETELA', 17, 37, 0xffa92f45);
  b.door(25, 48, 14, 14, 0xff3a2440);
  b.rect(31, 48, 1, 14, outline);
  for (final x in const [9, 44]) {
    b.box(x, 47, 11, 13, 0xff14142a);
    b.lit(x + 1, 48, 9, 11, x < 20 ? 0xff3d5aa8 : 0xff2f8a58);
    b.lit(x + 3, 50, 4, 4, 0xfff6c453);
    b.lit(x + 2, 56, 7, 2, 0xffffffff);
  }
  for (final x in const [10, 45]) {
    b.window(x, 20, 9, 9);
  }
}

/// Pizzaria de tijolo com toldo e pizza no telhado.
void _pizzeria(Brush b) {
  b.wall(7, 24, 50, 38, 0xffc4663a, 0xff9d4a2a);
  b.box(46, 6, 8, 18, 0xff9d4a2a);
  b.rect(44, 4, 12, 4, 0xff6b3320);
  b.ball(24, 15, 13, 0xffe3a14c);
  b.disc(24, 15, 10, 0xffffd36a);
  for (final (x, y) in const [
    (19, 11),
    (27, 13),
    (22, 19),
    (29, 19),
    (18, 17),
  ]) {
    b.disc(x, y, 3, 0xffc5352f);
  }
  for (final (x, y) in const [(24, 10), (25, 21), (31, 13), (16, 13)]) {
    b.rect(x, y, 2, 2, 0xff2f8a58);
  }
  b.line(24, 15, 34, 8, 0xffc9822f);
  b.line(24, 15, 35, 17, 0xffc9822f);
  for (var i = 0; i < 9; i++) {
    final color = i.isOdd ? 0xfff4efd8 : 0xffd8342f;
    b.rect(5 + i * 6, 28, 6, 9, color);
    b.rect(6 + i * 6, 37, 4, 2, color);
  }
  b.rect(4, 27, 56, 2, outline);
  b.door(27, 44, 10, 18, 0xff2f6b46);
  b.window(11, 44, 12, 11);
  b.window(41, 44, 12, 11);
  b.rect(10, 56, 14, 3, 0xff8a5c3a);
  b.rect(40, 56, 14, 3, 0xff8a5c3a);
}

/// Torre do relógio com calendário de foco.
void _clockTower(Brush b) {
  b.wall(17, 16, 30, 46, 0xff8d6fc4, 0xff735aa8);
  b.roof(27, 2, 10, 13, 12, 0xff3c3660, 0xff4d4678);
  b.rect(31, 0, 2, 4, 0xffffd23f);
  b.ball(32, 26, 11, 0xfffffaf0);
  for (final (x, y) in const [(32, 17), (41, 26), (32, 35), (23, 26)]) {
    b.rect(x - 1, y - 1, 2, 2, 0xff6b6480);
  }
  b.box(5, 40, 12, 22, 0xffa98ad8);
  b.box(47, 40, 12, 22, 0xffa98ad8);
  b.window(8, 44, 6, 8);
  b.window(50, 44, 6, 8);
  b.box(21, 41, 22, 11, outline);
  for (var i = 0; i < 10; i++) {
    for (var j = 0; j < 5; j++) {
      final k = noise(i, j, 9);
      b.lit(
        22 + i * 2,
        42 + j * 2,
        1,
        1,
        k < .3
            ? 0xff2b3a34
            : k < .6
            ? 0xff2f8a58
            : k < .85
            ? 0xff4fc474
            : 0xff9cf0b0,
      );
    }
  }
  b.door(27, 54, 10, 8, 0xff4a3570);
}

/// Loja de roupa: telhado curvo, cabide e vitrine.
void _clothingStore(Brush b) {
  b.wall(6, 22, 52, 40, 0xff2f9a94, 0xff268079);
  for (var j = 0; j < 12; j++) {
    final w = round(52 * math.sqrt(1 - math.pow((11 - j) / 12, 2))) + 6;
    b.rect(32 - (w >> 1) - 1, 11 + j, w + 2, 1, outline);
    b.rect(32 - (w >> 1), 11 + j, w, 1, j % 3 != 0 ? 0xfff4efd8 : 0xffe8ddc0);
  }
  b.line(32, 4, 32, 8, outline, 2);
  b.line(32, 8, 20, 17, outline, 2);
  b.line(32, 8, 44, 17, outline, 2);
  b.rect(20, 17, 26, 2, outline);
  b.rect(30, 2, 5, 2, outline);
  b.box(9, 26, 46, 9, 0xff14142a);
  b.write('AVESSO', 21, 28, 0xffffd23f);
  b.box(9, 38, 27, 22, 0xff14142a);
  b.lit(10, 39, 25, 20, b.night ? 0xff4a4478 : 0xffbfe4f2);
  b.rect(10, 41, 25, 1, 0xff6b6480);
  for (final (color, x) in const [
    (0xffe2592b, 12),
    (0xffffd23f, 20),
    (0xff8d6fc4, 28),
  ]) {
    b.rect(x + 2, 41, 1, 3, 0xff3a3558);
    b.rect(x, 44, 6, 10, color);
    b.rect(x - 1, 44, 8, 3, color);
    b.rect(x + 2, 44, 2, 2, 0xfff4efd8);
  }
  b.door(42, 42, 12, 20, 0xfff4efd8);
  b.window(44, 44, 8, 9);
}

/// Terminal de ônibus com cobertura e um carro parado.
void _busTerminal(Brush b) {
  b.rect(4, 54, 56, 8, 0xff8d879c);
  for (final x in const [7, 54]) {
    b.box(x, 18, 4, 38, 0xff3a3558);
  }
  b.box(9, 26, 47, 26, 0xfff08a2a);
  b.rect(9, 44, 47, 4, 0xfff4efd8);
  b.rect(9, 48, 47, 4, 0xffc9661a);
  for (final x in const [13, 24, 35]) {
    b.window(x, 30, 9, 11);
  }
  b.glass(46, 30, 8, 16);
  b.box(14, 50, 10, 9, 0xff14142a);
  b.box(41, 50, 10, 9, 0xff14142a);
  b.rect(17, 53, 4, 3, 0xffc9c4da);
  b.rect(44, 53, 4, 3, 0xffc9c4da);
  b.lit(54, 48, 3, 3, 0xffffe9a8);
  b.lit(9, 48, 2, 3, 0xffff3b4e);
  b.roof(8, 7, 48, 8, 5, 0xff2f6bd8, 0xff2456ac);
  b.box(2, 15, 60, 4, 0xffc9d4f5);
  b.box(16, 20, 32, 7, 0xff14142a);
  b.write('MOBICODE', 17, 21, 0xff7cf0ff);
  b.box(56, 36, 3, 26, 0xffc9c4da);
  b.box(52, 30, 11, 10, 0xff2f6bd8);
  b.lit(55, 32, 5, 4, 0xffffffff);
  b.lit(56, 36, 1, 2, 0xffffffff);
  b.lit(59, 36, 1, 2, 0xffffffff);
}

/// Casa comunitária com coração no alto.
void _communityHouse(Brush b) {
  b.wall(8, 30, 48, 32, 0xfff2d7a8, 0xffddbd8c);
  for (var j = 0; j < 22; j++) {
    final w = (8 + j * 2.6).floor();
    b.rect(32 - (w >> 1) - 1, 10 + j, w + 2, 1, outline);
    b.rect(32 - (w >> 1), 10 + j, w, 1, j % 5 == 4 ? 0xffa9391f : 0xffd8553c);
  }
  void heart(int x, int y, int color) {
    b.rect(x + 1, y, 4, 2, color);
    b.rect(x + 8, y, 4, 2, color);
    b.rect(x, y + 2, 13, 4, color);
    b.rect(x + 1, y + 6, 11, 2, color);
    b.rect(x + 3, y + 8, 7, 2, color);
    b.rect(x + 5, y + 10, 3, 2, color);
  }

  heart(25, 3, outline);
  heart(26, 4, 0xffff5c8a);
  b.rect(28, 6, 3, 2, 0xffffc0d4);
  b.ball(32, 26, 5, 0xfffffaf0);
  b.write('A', 31, 24, 0xffd8553c, b.rect);
  b.door(26, 42, 13, 20, 0xff2f8a58);
  b.rect(32, 42, 1, 20, outline);
  b.window(12, 38, 10, 10);
  b.window(43, 38, 10, 10);
  for (final x in const [11, 43]) {
    b.rect(x, 50, 12, 3, 0xff8a5c3a);
    for (var i = 0; i < 4; i++) {
      b.rect(x + 1 + i * 3, 48, 2, 2, i.isOdd ? 0xffff6fae : 0xffffe27a);
    }
  }
}

/// Cinemateca redonda com rolo de filme e grafo no telhado.
void _filmTheater(Brush b) {
  const nodes = [(11, 13), (32, 4), (53, 12), (21, 22), (44, 23)];
  for (final (from, to) in const [
    (0, 3),
    (3, 1),
    (1, 4),
    (4, 2),
    (3, 4),
    (0, 1),
  ]) {
    final (x0, y0) = nodes[from];
    final (x1, y1) = nodes[to];
    b.line(x0, y0, x1, y1, 0xffc9d4f5);
  }
  b.wall(9, 30, 46, 32, 0xffc8102f, 0xffa50d27);
  Draw dome(int min, int max) => (x, y, w, h, color) {
    if (y < max && y > min) b.rect(x, y, w, h, color);
  };
  b.disc(32, 30, 25, outline, dome(15, 31));
  b.disc(32, 30, 24, 0xffe8e2f4, dome(16, 30));
  const colors = [0xffff6fae, 0xffffd23f, 0xff4fc474, 0xff7cf0ff, 0xffe2592b];
  for (var i = 0; i < nodes.length; i++) {
    final (x, y) = nodes[i];
    b.ball(x, y, 4, colors[i]);
    b.rect(x - 2, y - 2, 2, 2, 0xffffffff);
  }
  b.box(8, 30, 48, 5, 0xff14142a);
  for (var i = 10; i < 55; i += 6) {
    b.rect(i, 31, 3, 3, 0xfff4efd8);
  }
  b.box(16, 37, 32, 7, 0xfffff1c9);
  b.write('CINEDLE', 19, 38, 0xffa50d27, b.rect);
  b.ball(16, 53, 6, 0xffc9c4da);
  for (final (x, y) in const [(16, 50), (16, 56), (13, 53), (19, 53)]) {
    b.disc(x, y, 2, 0xff3a3558);
  }
  b.door(27, 48, 10, 14, 0xff22344f);
  for (final (x, color) in const [
    (40, 0xff1f7a43),
    (45, 0xffa86b0a),
    (50, 0xffb32d27),
  ]) {
    b.box(x, 50, 4, 6, color);
  }
}

/// Arquivo de dados com gráfico de barras na fachada.
void _archive(Brush b) {
  b.wall(5, 20, 54, 42, 0xffe8e2d0, 0xffd2cab2);
  b.box(3, 15, 58, 6, 0xff4b5480);
  b.rect(3, 15, 58, 2, 0xff7a86b8);
  for (final (i, (x, h)) in const [(9, 8), (17, 13), (25, 5)].indexed) {
    b.box(x, 14 - h, 6, h, const [0xffe2592b, 0xffffd23f, 0xff4fc474][i]);
  }
  b.box(40, 3, 15, 11, 0xffc9c4da);
  b.lit(42, 5, 11, 7, 0xff22344f);
  b.write('SQL', 42, 6, 0xff7cf0ff);
  b.box(9, 25, 46, 23, 0xff1d2147);
  for (var j = 29; j < 46; j += 5) {
    b.rect(10, j, 44, 1, 0xff343a6b);
  }
  for (final (i, h) in const [8, 13, 10, 17, 14, 20].indexed) {
    b.lit(12 + i * 7, 47 - h, 5, h, i.isOdd ? 0xff7cf0ff : 0xffff6fae);
    b.lit(12 + i * 7, 47 - h, 5, 2, 0xffffffff);
  }
  b.door(27, 50, 10, 12, 0xff4b5480);
  b.window(9, 52, 13, 6);
  b.window(42, 52, 13, 6);
}

/// Estação do clima: torre de resfriamento, faísca e cata-vento.
void _weatherStation(Brush b) {
  for (var j = 0; j < 42; j++) {
    final w = round(24 + math.pow(j - 14, 2) / 58);
    b.rect(21 - (w >> 1) - 1, 20 + j, w + 2, 1, outline);
    b.rect(21 - (w >> 1), 20 + j, w, 1, 0xffd9d4e6);
    b.rect(21 + (w >> 1) - 5, 20 + j, 5, 1, 0xffb3adc7);
  }
  b.box(11, 17, 21, 4, 0xff8d879c);
  for (final (x, y, r) in const [(17, 12, 5), (25, 7, 6), (33, 4, 4)]) {
    b.disc(x, y, r, 0xffeef0fb);
  }
  b.wall(36, 34, 24, 28, 0xff3f7fb0, 0xff346a94);
  b.roof(38, 27, 20, 7, 4, 0xffe2592b, 0xffb9431f);
  const bolt = [
    (22, 30, 7),
    (19, 33, 7),
    (16, 36, 7),
    (16, 39, 12),
    (23, 42, 5),
    (20, 45, 5),
    (18, 48, 4),
    (17, 51, 3),
  ];
  for (final (x, y, w) in bolt) {
    b.rect(x - 1, y, w + 2, 3, outline);
  }
  for (final (x, y, w) in bolt) {
    b.lit(x, y, w, 3, 0xffffd23f);
  }
  b.door(43, 48, 10, 14, 0xff22344f);
  b.window(40, 38, 7, 7);
  b.window(50, 38, 7, 7);
  b.box(52, 14, 2, 13, 0xff3a3558);
}

/// Ateliê: a fachada é um quadro branco.
void _studio(Brush b) {
  b.wall(4, 14, 56, 48, 0xff8a5c3a, 0xff6e472c);
  b.roof(8, 7, 48, 7, 5, 0xff4b5480, 0xff3c4470);
  b.box(8, 19, 48, 28, 0xfffbfaf4);
  b.line(12, 40, 19, 27, 0xff2f6bd8, 2);
  b.line(19, 27, 27, 40, 0xff2f6bd8, 2);
  b.line(12, 40, 27, 40, 0xff2f6bd8, 2);
  b.disc(41, 31, 7, 0xffe2592b);
  b.disc(41, 31, 5, 0xfffbfaf4);
  b.line(30, 42, 36, 37, 0xff2f8a58, 2);
  b.line(36, 37, 42, 43, 0xff2f8a58, 2);
  b.line(42, 43, 52, 34, 0xff2f8a58, 2);
  b.rect(46, 23, 7, 2, 0xffd3458c);
  b.rect(46, 27, 5, 2, 0xffd3458c);
  b.box(10, 47, 44, 3, 0xffc9c4da);
  b.rect(14, 46, 6, 2, 0xffe2592b);
  b.rect(23, 46, 6, 2, 0xff2f6bd8);
  b.rect(32, 46, 6, 2, 0xff2f8a58);
  b.door(26, 52, 12, 10, 0xff3a2a1e);
}

/// Oficina com telas em mosaico, antena e engrenagem.
void _workshop(Brush b) {
  b.wall(5, 18, 54, 44, 0xff3a3f63, 0xff303453);
  b.box(3, 13, 58, 6, 0xff1f2240);
  b.rect(3, 13, 58, 2, 0xff5a6096);
  b.box(46, 2, 2, 11, 0xffc9c4da);
  b.rect(41, 4, 12, 1, 0xffc9c4da);
  b.rect(43, 7, 8, 1, 0xffc9c4da);
  b.lit(46, 0, 2, 3, 0xffff3b4e);
  b.ball(16, 9, 7, 0xffc9c4da);
  for (final (x, y) in const [
    (16, 1),
    (16, 17),
    (8, 9),
    (24, 9),
    (10, 3),
    (22, 3),
  ]) {
    b.rect(x - 2, y - 2, 4, 4, 0xffc9c4da);
  }
  b.disc(16, 9, 3, 0xff3a3f63);
  b.box(9, 22, 46, 26, 0xff14142a);
  b.lit(10, 23, 22, 24, 0xff22264a);
  b.lit(33, 23, 21, 11, 0xff22264a);
  b.lit(33, 35, 21, 12, 0xff22264a);
  for (var i = 0; i < 6; i++) {
    b.lit(
      12,
      26 + i * 3,
      const [14, 9, 17, 11, 6, 13][i],
      1,
      i.isOdd ? 0xff9ece6a : 0xff7aa2f7,
    );
  }
  for (var i = 0; i < 3; i++) {
    b.lit(35, 26 + i * 3, const [13, 16, 9][i], 1, 0xffe0af68);
  }
  for (final (i, h) in const [5, 8, 4, 9].indexed) {
    b.lit(36 + i * 4, 46 - h, 3, h, 0xffbb9af7);
  }
  b.door(26, 50, 12, 12, 0xff1f2240);
  b.box(9, 52, 13, 7, 0xffffd23f);
  b.rect(9, 55, 13, 1, outline);
  b.window(43, 52, 11, 6);
}

/// Posto de rádio com duas antenas.
void _radioPost(Brush b) {
  b.wall(12, 36, 40, 26, 0xffd9d4e6, 0xffc2bcd4);
  b.roof(14, 29, 36, 7, 4, 0xff2f8a58, 0xff246b45);
  for (final (x, color) in const [(6, 0xffe2592b), (54, 0xff2f6bd8)]) {
    b.line(x - 3, 61, x + 1, 6, 0xff3a3558, 2);
    b.line(x + 7, 61, x + 3, 6, 0xff3a3558, 2);
    for (var j = 14; j < 60; j += 9) {
      b.rect(x - 2, j, 9, 1, 0xff3a3558);
      b.line(x - 2, j, x + 6, j + 9, 0xff6b6480);
    }
    b.ball(x + 2, 5, 3, color);
  }
  b.ball(32, 19, 7, 0xfff4efd8);
  b.disc(32, 19, 3, 0xff8d879c);
  b.line(32, 19, 32, 29, 0xff3a3558, 2);
  b.door(27, 46, 10, 16, 0xff4b5480);
  b.window(16, 42, 8, 8);
  b.window(40, 42, 8, 8);
  b.box(18, 52, 7, 8, 0xff14142a);
  b.box(39, 52, 7, 8, 0xff14142a);
  b.lit(20, 54, 3, 4, 0xff7cf0ff);
  b.lit(41, 54, 3, 4, 0xffffd23f);
}

/// Arena de pedra: torre roxa do necromante e torre azul do cavaleiro.
void _arena(Brush b) {
  b.wall(13, 28, 38, 34, 0xff9b94a8, 0xff7d768e);
  for (var x = 14; x < 50; x += 8) {
    b.box(x, 23, 5, 5, 0xff9b94a8);
  }
  for (final (x, color, shade) in const [
    (2, 0xff7b3fa6, 0xff5c2e80),
    (46, 0xff2f6bd8, 0xff2456ac),
  ]) {
    b.wall(x, 18, 16, 44, 0xffb3adc0, 0xff8d879c);
    b.roof(x + 6, 3, 4, 14, 7, color, shade);
    b.rect(x + 7, 0, 2, 4, 0xff3a3558);
    b.window(x + 5, 24, 6, 9);
    b.box(x + 3, 38, 10, 15, color);
    b.rect(x + 6, 53, 4, 3, color);
    if (x < 20) {
      b.ball(x + 8, 44, 3, 0xffe8e2f4);
      b.rect(x + 6, 44, 1, 1, outline);
      b.rect(x + 9, 44, 1, 1, outline);
    } else {
      b.rect(x + 7, 40, 2, 10, 0xffffd23f);
      b.rect(x + 5, 42, 6, 2, 0xffffd23f);
    }
  }
  for (var i = 0; i < 16; i++) {
    b.rect(24 + i, 32 + i, 2, 2, 0xffe8e8f2);
    b.rect(38 - i, 32 + i, 2, 2, 0xffe8e8f2);
  }
  b.rect(23, 45, 6, 2, 0xffffd23f);
  b.rect(36, 45, 6, 2, 0xffffd23f);
  b.box(25, 50, 14, 12, 0xff4a3426);
  b.disc(32, 50, 7, 0xff4a3426, (x, y, w, h, color) {
    if (y < 50) b.rect(x, y, w, h, color);
  });
  for (var x = 27; x < 38; x += 4) {
    b.rect(x, 48, 1, 14, outline);
  }
}

/// Pavilhão em forma de cubo mágico, em três faces.
void _cubePavilion(Brush b) {
  b.shadow(8, 59, 48, 4);
  const colors = [
    0xffd8342f,
    0xfff4f1ff,
    0xff2f8a58,
    0xffffd23f,
    0xff2f6bd8,
    0xfff08a2a,
  ];
  void face(
    num ox,
    num oy,
    num ux,
    num uy,
    num vx,
    num vy,
    int seed,
    double shade,
  ) {
    final det = ux * vy - uy * vx;
    for (var y = 0; y < 64; y++) {
      for (var x = 0; x < 64; x++) {
        final dx = x + .5 - ox, dy = y + .5 - oy;
        final u = (dx * vy - dy * vx) / det, v = (ux * dy - uy * dx) / det;
        if (u < 0 || u > 1 || v < 0 || v > 1) continue;
        final fu = u * 3 % 1, fv = v * 3 % 1;
        final color =
            colors[(noise((u * 3).floor(), (v * 3).floor(), seed) * 6).floor()];
        final edge = fu < .12 || fu > .88 || fv < .12 || fv > .88;
        b.rect(x, y, 1, 1, edge ? outline : mix(color, 0xff000000, shade));
      }
    }
  }

  face(32, 4, 27, 13, -27, 13, 3, 0);
  face(5, 17, 27, 13, 0, 30, 5, .12);
  face(32, 30, 27, -13, 0, 30, 8, .3);
  b.door(27, 48, 10, 14, 0xff4b3f66);
}

const Map<String, void Function(Brush)> buildingArt = {
  'cinetela': _cinema,
  'pizzaria': _pizzeria,
  'ensalamento': _campus,
  'gerenciador-de-tarefas': _clockTower,
  'controle-estoque': _clothingStore,
  'sistema-solar': _solar,
  'alpr': _alpr,
  'surveys-so': _archive,
  'spark-clima': _weatherStation,
  'catalogo-neo4j': _filmTheater,
  'mobicode': _busTerminal,
  'mao-amiga': _communityHouse,
  'sdwb': _studio,
  'omarchy': _workshop,
  'chat-online-tcp-udp': _radioPost,
  'medieval-fighters': _arena,
  'cubix': _cubePavilion,
};
