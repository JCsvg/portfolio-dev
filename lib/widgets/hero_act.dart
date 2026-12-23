import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'pixel_loop.dart';

/// O que o personagem faz ao chegar em cada parada. Desenho em blocos de 3 px,
/// numa área à direita dele, com o chão na linha 20.
class HeroAct extends StatelessWidget {
  const HeroAct(this.id, {super.key});
  final String id;
  static const size = Size(78, 66);
  @override
  Widget build(BuildContext context) => PixelLoop(
    stepMs: 180,
    builder: (tick) => CustomPaint(size: size, painter: _ActPainter(id, tick)),
  );
}

class _ActPainter extends CustomPainter {
  const _ActPainter(this.id, this.tick);
  final String id;
  final int tick;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(3);
    final brush = Paint()..isAntiAlias = false;
    void r(num x, num y, num w, num h, int color) => canvas.drawRect(
      Rect.fromLTWH(
        x.roundToDouble(),
        y.roundToDouble(),
        w.toDouble(),
        h.toDouble(),
      ),
      brush..color = Color(color),
    );
    // Caixa com contorno escuro.
    void box(num x, num y, num w, num h, int color) {
      r(x - 1, y - 1, w + 2, h + 2, 0xff161733);
      r(x, y, w, h, color);
    }

    const white = 0xfff8ffff, gold = 0xffffd23f, red = 0xfff25048;
    const blue = 0xff57b6ff, green = 0xff5fe07f, wood = 0xffb8713f;
    final slow = tick % 12;
    switch (id) {
      case 'cinetela': // ingresso na mão e pipoca estourando
        box(2, 10 - tick % 6 ~/ 3, 9, 5, gold);
        r(8, 10 - tick % 6 ~/ 3, 1, 5, wood);
        box(15, 13, 7, 7, white);
        for (final x in [16, 18, 20]) {
          r(x, 13, 1, 7, red);
          r(x, 11 - (tick + x) % 4, 2, 2, gold);
        }
      case 'pizzaria': // a caixa chega voando
        final x = math.max(3, 18 - slow * 3);
        box(x, 12, 13, 3, 0xffe0a860);
        r(x + 4, 13, 5, 1, red);
        for (var i = 0; i < 3; i++) {
          r(x + 3 + i * 3, 9 - (tick + i) % 3, 1, 2, white);
        }
      case 'ensalamento': // grade sendo preenchida
        box(5, 4, 14, 16, white);
        r(5, 4, 14, 3, 0xff3068da);
        for (var i = 0; i < 9; i++) {
          r(
            7 + i % 3 * 4,
            9 + i ~/ 3 * 4,
            3,
            3,
            i < slow ? const [red, green, gold][i % 3] : 0xffd5d9ff,
          );
        }
      case 'gerenciador-de-tarefas': // disco girando durante o foco
        for (var y = -8; y <= 8; y++) {
          final half = math.sqrt(64 - y * y).round();
          r(12 - half, 11 + y, half * 2, 1, 0xff161733);
        }
        box(10, 9, 4, 4, 0xffff5f1f);
        final a = tick * .7;
        r(12 + math.cos(a) * 5, 11 + math.sin(a) * 5, 2, 2, white);
        r(21, 2, 2, 9, 0xffd5d9ff);
        r(18, 10, 4, 2, 0xffd5d9ff);
      case 'mobicode': // o ônibus encosta
        final x = math.max(3, 24 - slow * 4);
        box(x, 7, 19, 10, 0xffff8837);
        for (var i = 0; i < 4; i++) {
          r(x + 2 + i * 4, 9, 3, 3, blue);
        }
        box(x + 3, 17, 3, 3, 0xff555a80);
        box(x + 13, 17, 3, 3, 0xff555a80);
      case 'mao-amiga': // corações subindo
        for (var i = 0; i < 3; i++) {
          final y = 16 - (tick + i * 5) % 16;
          final x = 3 + i * 7;
          r(x, y, 2, 2, red);
          r(x + 3, y, 2, 2, red);
          r(x, y + 1, 5, 2, red);
          r(x + 1, y + 3, 3, 1, red);
          r(x + 2, y + 4, 1, 1, red);
        }
      case 'surveys-so': // gráfico crescendo no terminal
        box(3, 3, 19, 14, 0xff0c142f);
        for (var i = 0; i < 4; i++) {
          final h = math.min(slow, const [6, 10, 4, 8][i]);
          r(5 + i * 4, 15 - h, 3, h, const [green, blue, gold, red][i]);
        }
        r(9, 18, 7, 2, 0xffd5d9ff);
      case 'spark-clima': // termômetro e faíscas
        box(6, 3, 3, 14, white);
        r(7, 14 - slow, 1, slow + 3, red);
        box(5, 16, 5, 4, red);
        for (var i = 0; i < 4; i++) {
          final x = 13 + i * 3, y = 14 - (tick * 2 + i * 5) % 12;
          r(x, y, 1, 3, gold);
          r(x - 1, y + 1, 3, 1, gold);
        }
      case 'controle-estoque': // caixas empilhando e uma camiseta
        for (var i = 0; i < math.min(slow ~/ 2, 3); i++) {
          box(2, 15 - i * 6, 7, 5, wood);
          r(5, 15 - i * 6, 1, 5, gold);
        }
        r(13, 8, 11, 4, red);
        r(15, 12, 7, 8, red);
        r(17, 8, 3, 2, white);
      case 'catalogo-neo4j': // atores se ligando em grafo
        const nodes = [(3, 16), (8, 5), (16, 13), (22, 3)];
        for (var e = 0; e < math.min(slow ~/ 2, 3); e++) {
          final (ax, ay) = nodes[e];
          final (bx, by) = nodes[e + 1];
          for (var s = 0; s <= 10; s++) {
            r(
              ax + (bx - ax) * s / 10 + 1,
              ay + (by - ay) * s / 10 + 1,
              1,
              1,
              white,
            );
          }
        }
        for (final (i, (x, y)) in nodes.indexed) {
          box(x, y, 3, 3, const [gold, blue, 0xffb76ae0, red][i]);
        }
      case 'tormenta20': // d20 rolando e parando
        final rolling = slow < 6;
        final y = rolling ? 8 + (tick.isEven ? -3 : 2) : 10;
        box(8, y, 9, 9, red);
        r(10, y - 2, 5, 2, red);
        r(10, y + 9, 5, 2, red);
        if (rolling) {
          r(9 + tick * 3 % 7, y + tick * 5 % 7, 2, 2, white);
        } else {
          // "20"
          for (final (dx, dy, w, h) in const [
            (1, 2, 3, 1),
            (3, 3, 1, 1),
            (1, 4, 3, 1),
            (1, 5, 1, 1),
            (1, 6, 3, 1),
            (5, 2, 3, 1),
            (5, 3, 1, 3),
            (7, 3, 1, 3),
            (5, 6, 3, 1),
          ]) {
            r(8 + dx, y + dy, w, h, gold);
          }
        }
      case 'alpr': // carro passa pela cancela
        final up = slow > 3;
        box(19, 9, 3, 11, 0xff555a80);
        for (var i = 0; i < 5; i++) {
          if (up) {
            r(20, 7 - i * 2 + 2, 2, 2, i.isEven ? red : white);
          } else {
            r(17 - i * 3, 9, 3, 2, i.isEven ? red : white);
          }
        }
        final x = up ? (slow - 4) * 2 - 2 : 0;
        box(x, 14, 12, 4, blue);
        box(x + 3, 11, 6, 3, white);
        r(x + 1, 18, 3, 2, 0xff161733);
        r(x + 8, 18, 3, 2, 0xff161733);
        r(x + 4, 16, 4, 1, white);
      case 'sdwb': // quadro em que o traço cresce
        box(3, 3, 20, 14, white);
        for (var i = 0; i < slow + 2; i++) {
          r(5 + i, 10 + math.sin(i * .9) * 4, 2, 2, blue);
        }
        r(5 + slow + 3, 8 + math.sin((slow + 1) * .9) * 4, 2, 4, red);
        r(5, 18, 1, 2, wood);
        r(20, 18, 1, 2, wood);
      case 'chat-online-tcp-udp': // balões alternando
        final first = slow < 6;
        box(2, 4, 13, 7, first ? white : 0xff969acc);
        box(9, 13, 13, 7, first ? 0xff969acc : gold);
        for (var i = 0; i < 3; i++) {
          if (i < tick % 4) {
            r(first ? 4 + i * 4 : 11 + i * 4, first ? 7 : 16, 2, 2, 0xff161733);
          }
        }
      case 'medieval-fighters': // espada no ar
        final swing = tick % 4 < 2;
        for (var i = 0; i < 9; i++) {
          r(swing ? 5 + i : 8 + i ~/ 3, swing ? 12 - i : 12 - i, 2, 2, white);
        }
        r(3, 12, 7, 2, gold);
        r(5, 14, 2, 4, wood);
        if (swing) {
          r(17, 6, 3, 1, gold);
          r(18, 9, 4, 1, gold);
        }
      case 'rpgpedia': // grimório aberto projetando um mapa
        for (var x = 0; x <= 16; x += 4) {
          r(5 + x, 1, 1, math.min(slow, 9), 0xaa57b6ff);
        }
        for (var y = 1; y <= math.min(slow, 9); y += 4) {
          r(5, y, 17, 1, 0xaa57b6ff);
        }
        if (slow > 8) {
          box(10, 3, 3, 3, red);
          box(17, 6, 2, 2, gold);
        }
        box(3, 14, 10, 5, white);
        box(14, 14, 10, 5, white);
        for (var i = 0; i < 2; i++) {
          r(5, 15 + i * 2, 6, 1, 0xff969acc);
          r(16, 15 + i * 2, 6, 1, 0xff969acc);
        }
        r(3, 20, 21, 1, 0xff913ab4);
      case 'sistema-solar': // luneta apontada para o céu
        // Contorno primeiro, para o tubo não virar uma mancha escura.
        for (var i = 0; i < 9; i++) {
          r(2 + i, 10 - i, 5, 5, 0xff161733);
        }
        for (var i = 0; i < 9; i++) {
          r(3 + i, 11 - i, 3, 3, i > 6 ? gold : 0xffd5d9ff);
        }
        r(5, 13, 1, 7, wood);
        r(3, 16, 1, 4, wood);
        r(7, 16, 1, 4, wood);
        if (tick % 8 < 4) {
          r(17, 2, 1, 5, white);
          r(15, 4, 5, 1, white);
        }
    }
  }

  @override
  bool shouldRepaint(_ActPainter old) => old.tick != tick || old.id != id;
}
