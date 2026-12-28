/// Pincel de pixel art: tudo é retângulo sem suavização. Os desenhos da cidade
/// usam só isto.
library;

import 'dart:math' as math;
import 'dart:ui';

const outline = 0xff1d1b2e;

/// Arredonda como o desenho original (meio para cima, também nos negativos).
int round(num v) => (v + .5).floor();

/// Ruído fixo entre 0 e 1.
double noise(num x, num y, [num s = 0]) {
  final v = math.sin(x * 127.1 + y * 311.7 + s * 74.7) * 43758.5453;
  return v - v.floorToDouble();
}

/// Mistura duas cores opacas.
int mix(int a, int b, double t) {
  int channel(int shift) {
    final x = (a >> shift) & 0xff, y = (b >> shift) & 0xff;
    return round(x + (y - x) * t) << shift;
  }

  return 0xff000000 | channel(16) | channel(8) | channel(0);
}

typedef Draw = void Function(num x, num y, num w, num h, int color);

// Letras de 3 por 5 pontos usadas em letreiros.
const _letters = <String, List<int>>{
  'A': [2, 5, 7, 5, 5],
  'B': [6, 5, 6, 5, 6],
  'C': [3, 4, 4, 4, 3],
  'D': [6, 5, 5, 5, 6],
  'E': [7, 4, 6, 4, 7],
  'F': [7, 4, 6, 4, 4],
  'G': [3, 4, 5, 5, 3],
  'H': [5, 5, 7, 5, 5],
  'I': [7, 2, 2, 2, 7],
  'J': [1, 1, 1, 5, 2],
  'K': [5, 5, 6, 5, 5],
  'L': [4, 4, 4, 4, 7],
  'M': [5, 7, 7, 5, 5],
  'N': [6, 5, 5, 5, 5],
  'O': [2, 5, 5, 5, 2],
  'P': [6, 5, 6, 4, 4],
  'Q': [2, 5, 5, 6, 3],
  'R': [6, 5, 6, 5, 5],
  'S': [3, 4, 2, 1, 6],
  'T': [7, 2, 2, 2, 2],
  'U': [5, 5, 5, 5, 7],
  'V': [5, 5, 5, 5, 2],
  'Z': [7, 1, 2, 4, 7],
  '0': [7, 5, 5, 5, 7],
  '1': [2, 6, 2, 2, 7],
  '2': [6, 1, 2, 4, 7],
  '3': [6, 1, 2, 1, 6],
  '4': [5, 5, 7, 1, 1],
  '5': [7, 4, 6, 1, 6],
  '7': [7, 1, 2, 2, 2],
  '?': [6, 1, 2, 0, 2],
};

class Brush {
  Brush(this.canvas, {required this.night});
  final Canvas canvas;
  final bool night;

  /// Transparência aplicada a tudo que for desenhado.
  double opacity = 1;
  BlendMode blend = BlendMode.srcOver;
  final _paint = Paint()..isAntiAlias = false;

  /// Cor que escurece de noite.
  int tint(int color) => night ? mix(color, 0xff121745, .36) : color;

  /// Retângulo com luz própria (não escurece de noite).
  void lit(num x, num y, num w, num h, int color) {
    var left = x.toDouble(), top = y.toDouble();
    var width = w.toDouble(), height = h.toDouble();
    if (width < 0) {
      left += width;
      width = -width;
    }
    if (height < 0) {
      top += height;
      height = -height;
    }
    final c = Color(color);
    _paint
      ..color = opacity == 1 ? c : c.withValues(alpha: c.a * opacity)
      ..blendMode = blend;
    canvas.drawRect(Rect.fromLTWH(left, top, width, height), _paint);
  }

  void rect(num x, num y, num w, num h, int color) =>
      lit(x, y, w, h, tint(color));

  /// Retângulo com contorno.
  void box(num x, num y, num w, num h, int color, [int edge = outline]) {
    rect(x - 1, y - 1, w + 2, h + 2, edge);
    rect(x, y, w, h, color);
  }

  /// Caixa que não escurece, usada nas ações do personagem.
  void card(num x, num y, num w, num h, int color) {
    lit(x - 1, y - 1, w + 2, h + 2, outline);
    lit(x, y, w, h, color);
  }

  void disc(num cx, num cy, int r, int color, [Draw? draw]) {
    draw ??= rect;
    for (var y = -r; y < r; y++) {
      final w = round(math.sqrt(r * r - (y + .5) * (y + .5)));
      draw(cx - w, cy + y, w * 2, 1, color);
    }
  }

  void ball(num cx, num cy, int r, int color, [int edge = outline]) {
    disc(cx, cy, r + 1, edge);
    disc(cx, cy, r, color);
  }

  void line(
    num x0,
    num y0,
    num x1,
    num y1,
    int color, [
    int width = 1,
    Draw? draw,
  ]) {
    draw ??= rect;
    var n = math.max((x1 - x0).abs(), (y1 - y0).abs()).toDouble();
    if (n == 0) n = 1;
    for (var i = 0; i <= n; i++) {
      draw(
        round(x0 + (x1 - x0) * i / n),
        round(y0 + (y1 - y0) * i / n),
        width,
        width,
        color,
      );
    }
  }

  /// Telhado em degraus: [w] no alto, w + 2 * [flare] embaixo.
  void roof(num x, num y, int w, int h, int flare, int color, int stripe) {
    for (var i = 0; i < h; i++) {
      final a = round(flare * i / (h == 1 ? 1 : h - 1));
      rect(x - a - 1, y + i, w + 2 * a + 2, 1, outline);
      rect(x - a, y + i, w + 2 * a, 1, i % 4 == 3 ? stripe : color);
    }
    rect(x - 1, y - 1, w + 2, 1, outline);
    rect(x - flare - 1, y + h, w + 2 * flare + 2, 1, outline);
  }

  void write(String text, num x, num y, int color, [Draw? draw]) {
    draw ??= lit;
    var left = x;
    for (final letter in text.split('')) {
      final m = _letters[letter];
      if (m != null) {
        for (var j = 0; j < 5; j++) {
          for (var i = 0; i < 3; i++) {
            if (m[j] & (4 >> i) != 0) draw(left + i, y + j, 1, 1, color);
          }
        }
      }
      left += 4;
    }
  }

  /// Janela acesa à noite, vidro de dia.
  void window(num x, num y, int w, int h) {
    rect(x - 1, y - 1, w + 2, h + 2, outline);
    if (night) {
      lit(x, y, w, h, 0xffffd86b);
      lit(x, y, w, 2, 0xfffff2b8);
    } else {
      rect(x, y, w, h, 0xff8fd0ee);
      rect(x + 1, y + 1, math.max(1, w >> 2), h - 2, 0xffd9f4ff);
    }
    if (w > 6) rect(x + (w >> 1), y, 1, h, outline);
  }

  void glass(num x, num y, int w, int h) {
    rect(x - 1, y - 1, w + 2, h + 2, outline);
    rect(x, y, w, h, 0xff8fd0ee);
    rect(x + 1, y + 1, 2, h - 2, 0xffd9f4ff);
  }

  void door(num x, num y, int w, int h, [int color = 0xff7a4a30]) {
    box(x, y, w, h, color);
    rect(x + 2, y + 2, w - 4, h - 2, mix(color, 0xff000000, .22));
    lit(x + w - 4, y + (h >> 1), 2, 2, 0xffffd23f);
  }

  void wall(num x, num y, int w, int h, int color, [int? brick]) {
    box(x, y, w, h, color);
    rect(x + w - 4, y, 4, h, mix(color, 0xff000000, .18));
    rect(x, y, w, 2, mix(color, 0xffffffff, .3));
    if (brick == null) return;
    for (var j = 5; j < h - 1; j += 5) {
      rect(x, y + j, w, 1, brick);
      for (var i = (j % 10 != 0 ? 3 : 8); i < w - 1; i += 10) {
        rect(x + i, y + j - 4, 1, 4, brick);
      }
    }
  }

  /// Sombra no chão.
  void shadow(num x, num y, int w, [int h = 5]) {
    lit(x, y, w, h, 0x47141232);
    lit(x + 3, y - 2, w - 6, h + 4, 0x47141232);
  }
}
