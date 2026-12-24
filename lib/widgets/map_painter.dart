import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/world.dart';

/// Pixels por célula na imagem do terreno.
const _s = 8.0;
const _sea = Color(0xff4aa3df), _nightSea = Color(0xff0d1b45);
const _outline = Color(0xff1c2340), _nightOutline = Color(0xff8fa0d8);

void _rect(Canvas canvas, Color color, num x, num y, num w, num h) =>
    canvas.drawRect(
      Rect.fromLTWH(x.toDouble(), y.toDouble(), w.toDouble(), h.toDouble()),
      Paint()
        ..isAntiAlias = false
        ..color = color,
    );

double _hash(int x, int y) {
  final v = math.sin(x * 127.1 + y * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

/// Terreno, rios, estradas e construções, desenhados uma vez por tema.
ui.Image paintGround(bool dark) {
  final recorder = ui.PictureRecorder();
  final g = Canvas(recorder);
  Color c(int night, int day) => Color(0xff000000 | (dark ? night : day));
  final sea = dark ? _nightSea : _sea, wave = c(0x1b2e66, 0x7cc0ea);
  final other = c(0x2c3350, 0xc9c4a4), sand = c(0x6d6550, 0xf2dc9b);
  final forest = c(0x173f35, 0x3f9b54), forestShade = c(0x0f2f2a, 0x2c7d42);
  final field = c(0x36522f, 0x8cc152), dry = c(0x5c5133, 0xd9b856);
  final south = c(0x2b4a39, 0x6db56b), river = c(0x2a58a0, 0x3d8fd1);
  final path = c(0xc7b98a, 0xfff1bf), trunk = c(0x2a2018, 0x6b4a2b);
  bool isSea(int x, int y) =>
      x >= 0 &&
      y >= 0 &&
      x < gridWidth &&
      y < gridHeight &&
      terrain[y][x] == Terrain.sea;
  for (var y = 0; y < gridHeight; y++) {
    for (var x = 0; x < gridWidth; x++) {
      final px = x * _s, py = y * _s, h = _hash(x, y);
      final kind = terrain[y][x];
      if (kind == Terrain.sea) {
        _rect(g, sea, px, py, _s, _s);
        if (h < .06) _rect(g, wave, px + 1, py + 4, 5, 1);
        continue;
      }
      if (kind == Terrain.neighbor) {
        _rect(g, other, px, py, _s, _s);
        continue;
      }
      final (lon, lat) = cellDegrees(x, y);
      final biome = lat > -11 && lon < -47
          ? forest
          : lon > -44 && lat > -15
          ? dry
          : lat < -22
          ? south
          : field;
      _rect(g, biome, px, py, _s, _s);
      if (biome == forest && h < .45) {
        _rect(g, forestShade, px + 2, py + 1, 4, 4);
        _rect(g, forestShade, px + 1, py + 2, 6, 2);
        _rect(g, trunk, px + 3, py + 5, 2, 2);
      } else if (biome == dry && h < .08) {
        _rect(g, forest, px + 3, py + 1, 2, 6);
        _rect(g, forest, px + 1, py + 3, 2, 2);
      } else if (h < .12) {
        _rect(g, forestShade, px + 2, py + 4, 1, 2);
        _rect(g, forestShade, px + 4, py + 3, 1, 3);
      }
      if (isSea(x + 1, y) ||
          isSea(x - 1, y) ||
          isSea(x, y + 1) ||
          isSea(x, y - 1)) {
        _rect(g, sand, px, py, _s, _s);
      }
    }
  }
  final stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5
    ..color = river;
  for (final course in const [
    [
      (-69.9, -4.2),
      (-65.0, -3.0),
      (-60.0, -3.2),
      (-55.0, -2.3),
      (-52.0, -1.5),
      (-50.0, -.5),
    ],
    [
      (-46.0, -20.0),
      (-44.0, -15.0),
      (-43.0, -10.0),
      (-39.0, -9.0),
      (-36.5, -10.4),
    ],
    [(-60.0, -3.2), (-63.0, -1.0), (-67.0, 0.0)],
  ]) {
    g.drawPath(
      Path()..addPolygon([
        for (final (lon, lat) in course) project(lon, lat) * _s,
      ], false),
      stroke,
    );
  }
  final border = dark ? _nightOutline : _outline;
  for (var y = 1; y < gridHeight - 1; y++) {
    for (var x = 1; x < gridWidth - 1; x++) {
      if (terrain[y][x] != Terrain.brazil) continue;
      bool out(int dx, int dy) => terrain[y + dy][x + dx] != Terrain.brazil;
      if (out(0, -1)) _rect(g, border, x * _s, y * _s, _s, 2);
      if (out(0, 1)) _rect(g, border, x * _s, y * _s + _s - 2, _s, 2);
      if (out(-1, 0)) _rect(g, border, x * _s, y * _s, 2, _s);
      if (out(1, 0)) _rect(g, border, x * _s + _s - 2, y * _s, 2, _s);
    }
  }
  for (final (:x, :y) in roads) {
    if (terrain[y][x] != Terrain.sea) {
      _rect(g, path, x * _s + 2, y * _s + 2, 4, 4);
    } else {
      // Rota de barco.
      _rect(g, Colors.white, x * _s + 3, y * _s + 3, 2, 2);
    }
  }
  for (final place in places.values) {
    _city(g, place, dark);
  }
  final picture = recorder.endRecording();
  final image = picture.toImageSync(
    (gridWidth * _s).toInt(),
    (gridHeight * _s).toInt(),
  );
  picture.dispose();
  return image;
}

void _city(Canvas g, Place place, bool dark) {
  final x = place.cell.x * _s - 8, y = place.cell.y * _s - 14;
  final window = Color(dark ? 0xffffe27a : 0xffbfe4ff);
  const gold = Color(0xfff6c453), red = Color(0xffe2592b);
  void r(Color color, num dx, num dy, num w, num h) =>
      _rect(g, color, x + dx, y + dy, w, h);
  void house(int dx, int dy, int w, int h, int color, [int? roof]) {
    r(_outline, dx - 1, dy - 1, w + 2, h + 2);
    r(Color(color), dx, dy, w, h);
    if (roof != null) r(Color(roof), dx, dy, w, 4);
    for (var i = 2; i < w - 2; i += 4) {
      for (var j = 6; j < h - 2; j += 4) {
        r(window, dx + i, dy + j, 2, 2);
      }
    }
  }

  switch (place.art) {
    case CityArt.tree:
      r(_outline, 10, 12, 4, 10);
      r(const Color(0xffb8507a), 2, 0, 20, 13);
      r(const Color(0xfff4a9c6), 4, -2, 14, 11);
      r(Colors.white, 7, 1, 3, 3);
      r(Colors.white, 16, 7, 3, 3);
    case CityArt.towers:
      house(0, 2, 8, 20, 0xff8b93a8);
      house(10, -4, 7, 26, 0xffaab1c4);
      house(18, 8, 9, 14, 0xffc0392b, 0xfff6c453);
    case CityArt.house:
      house(2, 10, 20, 12, 0xffe8a2a2);
      r(_outline, 6, 1, 12, 9);
      r(const Color(0xff2e9e6b), 7, 2, 10, 8);
      r(gold, 9, 4, 6, 3);
      r(gold, 11, -2, 2, 4);
    case CityArt.beach:
      house(0, 4, 6, 12, 0xfff6c453);
      house(8, 2, 6, 14, 0xffe2592b);
      house(16, 5, 6, 11, 0xff58b0a0);
      r(_outline, -4, 18, 32, 5);
      r(const Color(0xfffff1bf), -3, 19, 30, 2);
      for (var i = 0; i < 30; i += 8) {
        r(_sea, -1 + i, 21, 5, 2);
      }
    case CityArt.square:
      r(_outline, 10, -8, 4, 22);
      house(0, 8, 8, 14, 0xffeef1f7);
      house(16, 8, 8, 14, 0xffeef1f7);
      r(_outline, 5, 1, 14, 10);
      const faces = [red, gold, Color(0xff2f6bd8), Color(0xff3f9b54)];
      for (var i = 0; i < 4; i++) {
        r(faces[i], 6 + i % 2 * 6, 2 + i ~/ 2 * 4, 5, 3);
      }
    case CityArt.arcade:
      r(_outline, 3, 2, 18, 20);
      r(const Color(0xffe24bd0), 4, 3, 16, 18);
      r(const Color(0xff7cf0ff), 7, 6, 10, 7);
      r(Colors.white, 8, 16, 3, 3);
      r(gold, 14, 16, 3, 3);
    case CityArt.works:
      house(
        4,
        10,
        16,
        12,
        dark ? 0xff666c80 : 0xffd9d3c0,
        dark ? 0xff444a60 : 0xffa9a28c,
      );
      r(_outline, 1, 19, 22, 4);
      for (var i = 0; i < 22; i += 6) {
        r(gold, 2 + i, 20, 3, 2);
      }
  }
}

/// Escala, câmera e rótulos para um tamanho de tela.
class MapLayout {
  MapLayout._(this.size, this.follow, this.tile, this.camera, this.labels);
  final Size size;
  final bool follow;
  final double tile;
  final Offset camera;
  final Map<String, Rect> labels;

  static MapLayout of(
    Size size, {
    required bool follow,
    required Cell hero,
    MapLayout? previous,
  }) {
    final tile = follow
        ? 10.0
        : math.min(size.width / 100, size.height / gridHeight);
    // O celular segue o personagem. No desktop o Brasil fica centralizado.
    double clamp(double v, double total, double view) =>
        total <= view ? (total - view) / 2 : v.clamp(0.0, total - view);
    final camera = follow
        ? Offset(
            clamp(
              (hero.x + .5) * tile - size.width / 2,
              gridWidth * tile,
              size.width,
            ),
            clamp(
              (hero.y + .5) * tile - size.height / 2,
              gridHeight * tile,
              size.height,
            ),
          )
        : Offset(
            72 * tile - size.width / 2,
            (gridHeight * tile - size.height) / 2,
          );
    final same =
        previous != null && previous.tile == tile && previous.follow == follow;
    return MapLayout._(
      size,
      follow,
      tile,
      camera,
      same ? previous.labels : _placeLabels(tile, follow),
    );
  }

  Offset center(String id) {
    final cell = places[id]!.cell;
    return Offset((cell.x + .5) * tile, (cell.y + .5) * tile);
  }

  /// Projeto no rótulo tocado ou no ponto mais próximo (até 28 px).
  String? hit(Offset local) {
    final point = local + camera;
    for (final entry in labels.entries) {
      if (entry.value.contains(point)) return entry.key;
    }
    String? best;
    var distance = 28.0;
    for (final id in places.keys) {
      final d = (center(id) - point).distance;
      if (d < distance) {
        distance = d;
        best = id;
      }
    }
    return best;
  }

  static TextPainter text(String value, bool follow, Color color) =>
      TextPainter(
        // Fonte sem serifa: a pixelada não se lê nesse tamanho.
        text: TextSpan(
          text: value,
          style: TextStyle(
            fontFamily: 'DMSans',
            fontVariations: const [FontVariation('wght', 600)],
            fontSize: follow ? 12 : 13,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  /// Cada rótulo procura um lado livre ao redor do ponto, do leste ao oeste.
  static Map<String, Rect> _placeLabels(double tile, bool follow) {
    final used = [
      for (final place in places.values)
        Rect.fromLTWH(
          place.cell.x * tile - 9,
          place.cell.y * tile - 14,
          22,
          24,
        ),
    ];
    final result = <String, Rect>{};
    final h = (follow ? 12 : 13) + 7.0;
    bool free(Rect a) =>
        a.left >= 2 &&
        a.right <= gridWidth * tile - 2 &&
        a.top >= 2 &&
        !used.any((b) => a.inflate(1).overlaps(b.inflate(1)));
    final order = places.keys.toList()
      ..sort((a, b) => places[b]!.cell.x.compareTo(places[a]!.cell.x));
    for (final id in order) {
      final cell = places[id]!.cell;
      final painter = text(places[id]!.name, follow, Colors.black);
      final w = painter.width.ceil() + 10.0;
      painter.dispose();
      final x = (cell.x + .5) * tile, y = (cell.y + .5) * tile;
      Rect? found;
      for (var d = 14.0; d < 120 && found == null; d += 8) {
        for (final (left, top) in [
          (x + d, y - h / 2),
          (x - d - w, y - h / 2),
          (x - w / 2, y + d - 2),
          (x - w / 2, y - d - h - 2),
          (x + d - 6, y + d - 6),
          (x - d - w + 6, y + d - 6),
          (x + d - 6, y - d - h + 6),
          (x - d - w + 6, y - d - h + 6),
        ]) {
          final rect = Rect.fromLTWH(left, top, w, h);
          if (free(rect)) {
            found = rect;
            break;
          }
        }
      }
      result[id] = found ?? Rect.fromLTWH(x + 14, y - h / 2, w, h);
      used.add(result[id]!);
    }
    return result;
  }
}

class MapPainter extends CustomPainter {
  MapPainter({
    required this.ground,
    required this.layout,
    required this.dark,
    required this.hero,
    required this.facing,
    required this.step,
    required this.selected,
    required this.matches,
  });
  final ui.Image ground;
  final MapLayout layout;
  final bool dark;
  final Cell hero;
  final int facing, step;
  final String? selected;
  final Set<String> matches;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawColor(dark ? _nightSea : _sea, BlendMode.srcOver);
    final tile = layout.tile;
    final source = Rect.fromLTWH(
      0,
      0,
      ground.width.toDouble(),
      ground.height.toDouble(),
    );
    final pixelated = Paint()..filterQuality = FilterQuality.none;
    canvas.save();
    canvas.translate(-layout.camera.dx, -layout.camera.dy);
    canvas.drawImageRect(
      ground,
      source,
      Rect.fromLTWH(0, 0, gridWidth * tile, gridHeight * tile),
      pixelated,
    );
    final edge = dark ? _nightOutline : _outline;
    for (final MapEntry(key: id, value: box) in layout.labels.entries) {
      final alpha = matches.contains(id) ? 1.0 : .3;
      final point = layout.center(id);
      final near = Offset(
        point.dx.clamp(box.left, box.right),
        point.dy.clamp(box.top, box.bottom),
      );
      if ((near - point).distance > 16) {
        canvas.drawLine(
          point,
          near,
          Paint()
            ..strokeWidth = 1.5
            ..color = (dark ? Colors.white : _outline).withValues(alpha: alpha),
        );
      }
      final on = id == selected;
      final fill = on
          ? const Color(0xffc4481f)
          : dark
          ? _outline
          : Colors.white;
      canvas.drawRect(box, Paint()..color = fill.withValues(alpha: alpha));
      canvas.drawRect(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = edge.withValues(alpha: alpha),
      );
      final text = MapLayout.text(
        places[id]!.name,
        layout.follow,
        (on || dark ? Colors.white : _outline).withValues(alpha: alpha),
      );
      text.paint(canvas, box.center - Offset(text.width / 2, text.height / 2));
      text.dispose();
    }
    _hero(
      canvas,
      Offset((hero.x + .5) * tile, (hero.y + .5) * tile),
      math.max(2, tile / 4.5),
    );
    canvas.restore();
    if (layout.follow) {
      // Minimapa no canto de baixo.
      const m = .8;
      final origin = Offset(8, size.height - gridHeight * m - 8);
      final area = origin & const Size(gridWidth * m, gridHeight * m);
      canvas.drawRect(area.inflate(3), Paint()..color = _outline);
      canvas.drawImageRect(ground, source, area, pixelated);
      _rect(
        canvas,
        const Color(0xffff2d2d),
        origin.dx + hero.x * m - 2,
        origin.dy + hero.y * m - 2,
        5,
        5,
      );
    }
  }

  void _hero(Canvas canvas, Offset at, double u) {
    void p(int color, num x, num y, num w, num h) => _rect(
      canvas,
      Color(color),
      (at.dx + x * u).roundToDouble(),
      (at.dy + y * u).roundToDouble(),
      (w * u).ceil(),
      (h * u).ceil(),
    );
    if (terrain[hero.y][hero.x] == Terrain.sea) {
      p(0xff1c2340, -6, 0, 12, 4);
      p(0xffc0793d, -5, 0, 10, 3);
    }
    final s = step % 2;
    p(0xff1c2340, -4, -12, 8, 13);
    p(0xfff4a9c6, -3, -11, 6, 4);
    p(0xfff1c7a0, -3, -8, 6, 4);
    p(0xff1c2340, -2 + facing, -7, 1, 1);
    p(0xff1c2340, 1 + facing, -7, 1, 1);
    p(0xffe2592b, -3, -4, 6, 4);
    p(0xff2f4b9a, -3 + s, 0, 2, 2);
    p(0xff2f4b9a, 1 - s, 0, 2, 2);
  }

  @override
  bool shouldRepaint(MapPainter old) =>
      old.ground != ground ||
      old.layout.tile != layout.tile ||
      old.layout.camera != layout.camera ||
      old.layout.size != layout.size ||
      old.dark != dark ||
      old.hero != hero ||
      old.step != step ||
      old.selected != selected ||
      old.matches.length != matches.length ||
      !old.matches.containsAll(matches);
}
