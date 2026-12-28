/// Cenas fora do mapa, com os mesmos desenhos: o lugar de cada missão do diário
/// e a praça do ponto de salvamento.
library;

import 'dart:math' as math;

import 'brush.dart';
import 'buildings.dart';
import 'hero.dart';
import 'city_map.dart';
import 'scenery.dart';

/// Quadro de 200 x 76: o prédio da missão, duas árvores e o personagem.
void paintQuestPlace(Brush b, String building) {
  b.lit(0, 0, 200, 76, b.night ? 0xff232c66 : 0xffbfe4f8);
  if (b.night) {
    for (var i = 0; i < 26; i++) {
      b.lit(
        (noise(i, 3, 2) * 200).floor(),
        (noise(i, 6, 1) * 34).floor(),
        1,
        1,
        0xff9aa6dd,
      );
    }
  }
  b.rect(0, 62, 200, 14, 0xff67a84e);
  for (var i = 0; i < 60; i++) {
    b.rect(
      (noise(i, 2, 8) * 200).floor(),
      63 + (noise(i, 9, 4) * 11).floor(),
      1,
      3,
      0xff4d8c3f,
    );
  }
  paintTree(b, 2, 4);
  paintIpe(b, 138, 4);
  b.canvas.save();
  b.canvas.translate(70, 3);
  buildingArt[building]!(b);
  b.canvas.restore();
  paintHero(b.canvas, 58, 74);
}

const plazaWidth = 430, plazaHeight = 96;
const _ground = 76;

/// Fundo parado da praça: céu, morros, gramado, árvores e o pedestal.
void paintPlaza(Brush b) {
  final sky = b.night
      ? const [0xff1b2150, 0xff232c66, 0xff2e3a7c, 0xff3b4a8e]
      : const [0xff8fcdf2, 0xffa9dcf7, 0xffc6eafb, 0xffe2f5fd];
  for (final (i, color) in sky.indexed) {
    b.lit(0, i * 14, plazaWidth, 16, color);
  }
  if (b.night) {
    for (var i = 0; i < 70; i++) {
      b.lit(
        (noise(i, 1, 2) * plazaWidth).floor(),
        (noise(i, 5, 3) * 40).floor(),
        1,
        1,
        i % 5 != 0 ? 0xff9aa6dd : 0xffffffff,
      );
    }
    b.disc(372, 18, 9, 0xfff4efd8, b.lit);
    b.disc(376, 15, 8, 0xff232c66, b.lit);
  } else {
    b.disc(372, 18, 9, 0xffffd86b, b.lit);
    for (final (x, y) in const [(60, 16), (170, 26), (300, 12)]) {
      b.disc(x, y, 6, 0xffffffff, b.lit);
      b.disc(x + 9, y + 2, 8, 0xffffffff, b.lit);
      b.lit(x - 6, y + 3, 24, 5, 0xffffffff);
    }
  }
  for (var x = 0; x < plazaWidth; x++) {
    final h = round(54 + math.sin(x / 37) * 7 + math.sin(x / 13) * 3);
    b.lit(x, h, 1, _ground - h, b.night ? 0xff1f3552 : 0xff7fbf9a);
  }
  b.rect(0, _ground - 4, plazaWidth, plazaHeight - _ground + 4, 0xff67a84e);
  for (var i = 0; i < 260; i++) {
    b.rect(
      (noise(i, 2, 1) * plazaWidth).floor(),
      _ground - 3 + (noise(i, 7, 4) * (plazaHeight - _ground + 2)).floor(),
      i % 3 != 0 ? 1 : 3,
      i % 3 != 0 ? 3 : 1,
      i.isOdd ? 0xff4d8c3f : 0xff80bd5c,
    );
  }
  // Praça de pedra em volta do cristal.
  for (final (r, color) in const [(52, 0xff8d879c), (48, 0xffcdbfa3)]) {
    for (var j = -9; j <= 9; j++) {
      final w = round(r * math.sqrt(1 - math.pow(j / 10, 2)));
      b.rect(215 - w, _ground + 6 + j, w * 2, 1, color);
    }
  }
  paintAraucaria(b, 8, _ground - 60);
  paintIpe(b, 58, _ground - 62);
  paintTree(b, 100, _ground - 58);
  paintLamp(b, 128, _ground - 58);
  paintBench(b, 262, _ground - 52);
  paintTree(b, 314, _ground - 60);
  paintIpe(b, 372, _ground - 58);
  b.box(204, _ground + 1, 22, 5, 0xffaaa4bd);
  b.box(208, _ground - 4, 14, 5, 0xffc3bdd2);
}

/// O cristal e o personagem. [flash] quando um contato acaba de ser copiado.
void paintCrystal(Brush b, double t, {bool flash = false}) {
  const cx = 215;
  final cy = _ground - 26 + round(math.sin(t * 2) * 2);
  b.opacity = flash ? .5 : .22;
  for (final r in const [24, 17, 12]) {
    b.disc(cx, cy, r, 0x807cf0ff, b.lit);
  }
  b.opacity = 1;
  for (var j = -16; j <= 16; j++) {
    final w = round(9 * (1 - j.abs() / 17)) + 1;
    b.lit(cx - w - 1, cy + j, w * 2 + 2, 1, 0xff12102a);
    b.lit(
      cx - w,
      cy + j,
      w,
      1,
      flash
          ? 0xffffffff
          : j < 0
          ? 0xffb8fbff
          : 0xff7cf0ff,
    );
    b.lit(
      cx,
      cy + j,
      w,
      1,
      flash
          ? 0xffd9fdff
          : j < 0
          ? 0xff4cc7e6
          : 0xff2f8fc4,
    );
  }
  b.lit(cx - 3, cy - 9, 2, 5, 0xffffffff);
  for (var i = 0; i < 6; i++) {
    final a = t * .9 + i * 1.05;
    final x = cx + round(math.cos(a) * 20);
    final y = cy + round(math.sin(a * 1.3) * 14);
    b.lit(x, y, 1, flash ? 5 : 2, 0xffd9fdff);
    if (flash) b.lit(x - 2, y + 2, 5, 1, 0xffd9fdff);
  }
  b.lit(168, _ground + 6, 22, 4, 0x570f0c28);
  b.lit(171, _ground + 5, 16, 6, 0x570f0c28);
  paintHero(b.canvas, 179, _ground + 8, facing: Facing.side);
}
