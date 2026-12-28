import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../city/actions.dart';
import '../city/brush.dart';
import '../city/city_map.dart';
import '../city/hero.dart';
import '../city/scenery.dart';
import '../theme/app_theme.dart';
import 'game_ui.dart';

/// Teclas que andam pelo mapa, em blocos (coluna, linha).
final arrowKeys = {
  LogicalKeyboardKey.arrowUp: (0, -1),
  LogicalKeyboardKey.arrowDown: (0, 1),
  LogicalKeyboardKey.arrowLeft: (-1, 0),
  LogicalKeyboardKey.arrowRight: (1, 0),
};
final _letterKeys = {
  LogicalKeyboardKey.keyW: (0, -1),
  LogicalKeyboardKey.keyS: (0, 1),
  LogicalKeyboardKey.keyA: (-1, 0),
  LogicalKeyboardKey.keyD: (1, 0),
};

/// Porto Ipê. Toque num prédio e o personagem vai pela rua até a porta.
class CityView extends StatefulWidget {
  const CityView({
    super.key,
    required this.start,
    required this.onPick,
    required this.onArrive,
  });

  /// Lugar onde o personagem começa.
  final String start;

  /// O visitante escolheu um prédio no mapa.
  final ValueChanged<String> onPick;

  /// O personagem chegou a um lugar.
  final ValueChanged<String> onArrive;

  @override
  State<CityView> createState() => CityViewState();
}

class CityViewState extends State<CityView>
    with SingleTickerProviderStateMixin {
  late final walker = Walker(places[widget.start]!.stop);
  late String? _place = widget.start;
  String? _destination, _hover;
  bool _wholeCity = false, _names = false;
  bool _reduceMotion = false;

  /// Relógio da cidade, em segundos.
  double _now = 0, _arrived = 0;
  Duration _last = Duration.zero;
  late final Ticker _ticker = createTicker(_walk);
  Timer? _idle, _held;
  final _frame = ValueNotifier<int>(0);
  late final _district = ValueNotifier(places[widget.start]!.district.label);
  final _focus = FocusNode();
  ui.Image? _scene;
  bool? _sceneNight;
  _Camera? _camera;
  final _labels = <String, Rect>{};

  bool get walking => walker.walking;

  /// Lugar em que o personagem está parado.
  String? get place => _place;

  @visibleForTesting
  Offset screenOf(Offset world) => _camera!.toScreen(world);

  @visibleForTesting
  Map<String, Rect> get labels => _labels;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _schedule();
  }

  /// Andando, um quadro por sincronismo. Parado, 20 por segundo bastam.
  void _schedule() {
    final moving = walker.walking && !_reduceMotion;
    if (moving && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!moving && _ticker.isActive) {
      _ticker.stop();
    }
    if (moving || _reduceMotion) {
      _idle?.cancel();
      _idle = null;
    } else {
      _idle ??= Timer.periodic(const Duration(milliseconds: 50), (_) {
        _now += .05;
        if (_onScreen()) _frame.value++;
      });
    }
  }

  bool _onScreen() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return false;
    final top = box.localToGlobal(Offset.zero).dy;
    return top < MediaQuery.sizeOf(context).height && top + box.size.height > 0;
  }

  void _walk(Duration elapsed) {
    final dt = math.min(.12, (elapsed - _last).inMicroseconds / 1e6);
    _last = elapsed;
    _now += dt;
    if (walker.advance(dt)) _arrive();
    _updateDistrict();
    _frame.value++;
  }

  void _updateDistrict() {
    _district.value =
        places[_place ?? nearestPlace(walker.tile)]!.district.label;
  }

  void _arrive() {
    _destination = null;
    _place = stops[walker.tile];
    _arrived = _now;
    _schedule();
    _updateDistrict();
    _frame.value++;
    final id = _place;
    if (id == null) return;
    walker.facing = Facing.back;
    widget.onArrive(id);
  }

  /// Vai até a porta do projeto. Se já está lá, repete a ação.
  void goTo(String id) {
    if (!walker.walking && _place == id) {
      _arrived = _now;
      _frame.value++;
      widget.onArrive(id);
      return;
    }
    final path = pathBetween(walker.tile, places[id]!.stop);
    if (path == null) return;
    _destination = id;
    _start(path);
  }

  void _start(List<Tile> path) {
    if (_reduceMotion) {
      walker.jump(path.last);
      _arrive();
    } else if (walker.follow(path)) {
      _place = null;
      _schedule();
      setState(() {});
    } else {
      _arrive();
    }
  }

  /// Um passo pedido pelo teclado ou pelo direcional. `false` quando não há
  /// rua nem porta daquele lado.
  bool step(int dc, int dl) {
    if (walker.walking) return true;
    final next = (c: walker.tile.c + dc, l: walker.tile.l + dl);
    walker.turn(dc, dl);
    if (!isStreet(next.c, next.l)) {
      final id = dl < 0 ? buildings[next] : null;
      _place = id;
      if (id != null) {
        _arrived = _now;
        widget.onArrive(id);
      }
      _frame.value++;
      return id != null;
    }
    _destination = null;
    _start([next]);
    return true;
  }

  void replay() {
    _arrived = _now;
    _frame.value++;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isMetaPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final direction =
        arrowKeys[event.logicalKey] ?? _letterKeys[event.logicalKey];
    if (direction != null) {
      step(direction.$1, direction.$2);
      return KeyEventResult.handled;
    }
    if (_place != null &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.space)) {
      replay();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Prédio ou bloco de rua em um ponto do mapa.
  ({String? id, Tile? street})? _targetAt(Offset point) {
    for (final e in _labels.entries) {
      if (e.value.contains(point)) return (id: e.key, street: null);
    }
    final camera = _camera;
    if (camera == null) return null;
    final tile = tileOf(camera.toWorld(point));
    final building = buildings[tile];
    if (building != null) return (id: building, street: null);
    if (isStreet(tile.c, tile.l)) return (id: stops[tile], street: tile);
    return null;
  }

  void _tap(Offset point) {
    _focus.requestFocus();
    final target = _targetAt(point);
    if (target == null) return;
    if (target.id != null) {
      widget.onPick(target.id!);
      return;
    }
    final path = pathBetween(walker.tile, target.street!);
    if (path == null) return;
    _destination = null;
    _start(path);
  }

  void _setHover(String? id) {
    if (id == _hover) return;
    setState(() => _hover = id);
  }

  void _toggleCity() => setState(() => _wholeCity = !_wholeCity);

  void _release() {
    _held?.cancel();
    _held = null;
  }

  @override
  void dispose() {
    _release();
    _idle?.cancel();
    _ticker.dispose();
    _frame.dispose();
    _district.dispose();
    _focus.dispose();
    _scene?.dispose();
    super.dispose();
  }

  ui.Image _paintScene(bool dark) {
    final recorder = ui.PictureRecorder();
    paintScene(Brush(Canvas(recorder), night: dark));
    final picture = recorder.endRecording();
    final image = picture.toImageSync(mapWidth, mapHeight);
    picture.dispose();
    return image;
  }

  @override
  Widget build(BuildContext context) {
    final dark = night(context);
    if (_sceneNight != dark) {
      _scene?.dispose();
      _scene = _paintScene(dark);
      _sceneNight = dark;
    }
    final screen = MediaQuery.sizeOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final compact = screen.width < 860;
    final touch =
        screen.width < 760 ||
        Theme.of(context).platform == TargetPlatform.android ||
        Theme.of(context).platform == TargetPlatform.iOS;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = _wholeCity
            ? (compact ? math.max(214.0, width * .59) : 660.0)
            : compact
            ? 340.0
            : (screen.height - 400).clamp(384.0, 512.0);
        final overlay = !(_wholeCity && compact);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              key: const Key('city-map'),
              width: width,
              height: height,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned.fill(
                    child: Focus(
                      focusNode: _focus,
                      onKeyEvent: _onKey,
                      child: Semantics(
                        label:
                            'Mapa de Porto Ipê. Com o foco aqui, as setas andam '
                            'pelas ruas. A lista de todos os projetos está '
                            'abaixo.',
                        child: MouseRegion(
                          cursor: _hover == null
                              ? MouseCursor.defer
                              : SystemMouseCursors.click,
                          onHover: (e) =>
                              _setHover(_targetAt(e.localPosition)?.id),
                          onExit: (_) => _setHover(null),
                          child: GestureDetector(
                            key: const Key('map-canvas'),
                            behavior: HitTestBehavior.opaque,
                            onTapUp: (d) => _tap(d.localPosition),
                            child: RepaintBoundary(
                              child: CustomPaint(
                                size: Size(width, height),
                                painter: _CityPainter(this, dpr, dark),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (overlay)
                    Positioned(
                      left: 10,
                      top: 10,
                      child: IgnorePointer(
                        child: ValueListenableBuilder(
                          valueListenable: _district,
                          builder: (context, name, _) => _Chip(name),
                        ),
                      ),
                    ),
                  if (!_wholeCity)
                    Positioned(
                      right: compact ? 8 : 10,
                      top: compact ? 8 : 10,
                      child: _MiniMap(this, compact: compact),
                    ),
                  if (overlay)
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: Row(
                        spacing: 6,
                        children: [
                          _Chip(
                            _wholeCity ? 'Chegar perto' : 'Cidade inteira',
                            key: const Key('whole-city'),
                            pressed: _wholeCity,
                            onTap: _toggleCity,
                          ),
                          _Chip(
                            'Nomes',
                            key: const Key('map-names'),
                            pressed: _names,
                            onTap: () {
                              setState(() => _names = !_names);
                              _frame.value++;
                            },
                          ),
                        ],
                      ),
                    ),
                  if (touch && overlay)
                    Positioned(right: 8, bottom: 8, child: _pad()),
                ],
              ),
            ),
            if (_wholeCity && compact)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: GameLink('Voltar para perto do personagem', _toggleCity),
              ),
            Semantics(
              liveRegion: true,
              label: _place == null
                  ? ''
                  : 'Cheguei: ${places[_place]!.name}. A descrição está abaixo '
                        'do mapa.',
              child: SizedBox(height: 1, width: width),
            ),
          ],
        );
      },
    );
  }

  Widget _pad() {
    Widget arrow(String label, IconData icon, int dc, int dl) => Positioned(
      left: (dc + 1) * 36,
      top: (dl + 1) * 36,
      width: 36,
      height: 36,
      child: Semantics(
        button: true,
        label: label,
        onTap: () => step(dc, dl),
        child: Listener(
          key: Key('pad-$label'),
          behavior: HitTestBehavior.opaque,
          onPointerDown: (_) {
            _release();
            step(dc, dl);
            _held = Timer.periodic(
              const Duration(milliseconds: 90),
              (_) => step(dc, dl),
            );
          },
          onPointerUp: (_) => _release(),
          onPointerCancel: (_) => _release(),
          child: ColoredBox(
            color: const Color(0xbd12142c),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
        ),
      ),
    );
    return SizedBox(
      width: 108,
      height: 108,
      child: Stack(
        children: [
          arrow('Andar para cima', Icons.arrow_drop_up, 0, -1),
          arrow('Andar para a esquerda', Icons.arrow_left, -1, 0),
          arrow('Andar para a direita', Icons.arrow_right, 1, 0),
          arrow('Andar para baixo', Icons.arrow_drop_down, 0, 1),
        ],
      ),
    );
  }
}

/// Texto ou botão escuro por cima do mapa.
class _Chip extends StatelessWidget {
  const _Chip(this.label, {super.key, this.pressed = false, this.onTap});
  final String label;
  final bool pressed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      child: Text(label, style: pixel(15, pressed ? ink : Colors.white)),
    );
    final color = pressed ? selectedGold : const Color(0xd112142c);
    if (onTap == null) return ColoredBox(color: color, child: text);
    return Semantics(
      button: true,
      toggled: pressed,
      child: Material(
        color: color,
        child: InkWell(onTap: onTap, child: text),
      ),
    );
  }
}

/// Onde a imagem do mapa fica dentro do visor.
class _Camera {
  const _Camera(this.scale, this.origin);

  /// Pontos lógicos por ponto da arte.
  final double scale;

  /// Ponto da arte no canto superior esquerdo.
  final Offset origin;

  Offset toScreen(Offset world) => (world - origin) * scale;
  Offset toWorld(Offset screen) => screen / scale + origin;

  static _Camera of(Size size, double dpr, Offset hero, bool wholeCity) {
    final width = size.width * dpr, height = size.height * dpr;
    final double pixels;
    if (wholeCity) {
      final fit = math.min(width / mapWidth, height / mapHeight);
      // Tela estreita demais para 1:1 reduz a imagem, só neste modo.
      pixels = fit >= 1 ? (fit + .02).floorToDouble() : fit;
    } else {
      // Cada ponto da arte vira um número inteiro de pontos da tela.
      pixels = math.max(2, ((size.width < 700 ? 1.34 : 2) * dpr).round()) + 0.0;
    }
    final viewWidth = width / pixels, viewHeight = height / pixels;
    double keep(double v, int map, double view) =>
        view >= map ? (map - view) / 2 : v.clamp(0, map - view).toDouble();
    double snap(double v) => (v * pixels).round() / pixels;
    return _Camera(
      pixels / dpr,
      Offset(
        snap(keep(hero.dx - viewWidth / 2, mapWidth, viewWidth)),
        snap(keep(hero.dy - 34 - viewHeight / 2, mapHeight, viewHeight)),
      ),
    );
  }
}

class _CityPainter extends CustomPainter {
  _CityPainter(this.city, this.dpr, this.dark) : super(repaint: city._frame);
  final CityViewState city;
  final double dpr;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final walker = city.walker;
    final camera = city._camera = _Camera.of(
      size,
      dpr,
      walker.position,
      city._wholeCity,
    );
    final still = city._reduceMotion;
    final t = still ? 0.0 : city._now;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawColor(Color(dark ? 0xff27465a : 0xff4f8f5e), BlendMode.srcOver);
    canvas.save();
    canvas.scale(camera.scale);
    canvas.translate(-camera.origin.dx, -camera.origin.dy);
    canvas.drawImage(
      city._scene!,
      Offset.zero,
      Paint()
        ..isAntiAlias = false
        ..filterQuality = camera.scale * dpr < 1
            ? FilterQuality.medium
            : FilterQuality.none,
    );
    final brush = Brush(canvas, night: dark);
    paintAlive(brush, t);
    final x = round(walker.position.dx), y = round(walker.position.dy);
    // Cantoneiras no destino.
    final aim = city._destination ?? city._hover;
    if (aim != null) {
      final p = places[aim]!;
      final a = p.c * tileSize, d = p.l * tileSize;
      final v = still ? 0 : round(math.sin(t * 5) * 1.5);
      for (final (i, j, s, u) in [
        (a - v, d - v, 1, 1),
        (a + 64 + v, d - v, -1, 1),
        (a - v, d + 64 + v, 1, -1),
        (a + 64 + v, d + 64 + v, -1, -1),
      ]) {
        brush.lit(s > 0 ? i : i - 12, u > 0 ? j : j - 3, 12, 3, 0xffffd23f);
        brush.lit(s > 0 ? i : i - 3, u > 0 ? j : j - 12, 3, 12, 0xffffd23f);
      }
    }
    brush.lit(x - 11, y - 2, 22, 4, 0x570f0c28);
    brush.lit(x - 8, y - 3, 16, 6, 0x570f0c28);
    final place = city._place;
    if (walker.walking) {
      paintHero(
        canvas,
        x,
        y,
        facing: walker.facing,
        step: const [0, 1, 0, 2][(t * 9).floor() % 4],
        side: walker.side,
      );
    } else if (place != null) {
      final since = still ? 1.9 : math.max(0.0, city._now - city._arrived);
      arrivalActions[place]!(brush, since, x, y);
    } else {
      paintHero(canvas, x, y, facing: walker.facing, side: walker.side);
    }
    canvas.restore();
    _paintLabels(canvas, size, camera);
    canvas.restore();
  }

  void _paintLabels(Canvas canvas, Size size, _Camera camera) {
    city._labels.clear();
    final current = city._destination ?? city._place;
    final close = camera.scale * tileSize >= 56;
    void label(String id, bool strong) {
      final p = places[id]!;
      final text = TextPainter(
        text: TextSpan(
          text: p.name,
          style: pixel(
            size.width < 700 ? 13 : 14,
            strong ? ink : Colors.white,
          ).copyWith(letterSpacing: .5),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final w = text.width.ceilToDouble() + 12;
      final h = text.height.ceilToDouble() + 6;
      final top = camera.toScreen(
        Offset(p.c * tileSize + 32.0, p.l * tileSize + 0.0),
      );
      var x = top.dx - w / 2, y = top.dy - h - 2;
      final bottom = camera.toScreen(Offset(0, (p.l + 1) * tileSize + 0.0)).dy;
      if (x >= size.width || x + w <= 0 || y >= size.height || bottom <= 0) {
        text.dispose();
        return;
      }
      x = x.clamp(2, math.max(2, size.width - w - 2)).roundToDouble();
      y = math.max(2, y).roundToDouble();
      // De perto, o nome desce para não ficar atrás do selo do bairro.
      if (close && x < 180 && y < 44) y = 44;
      final rect = Rect.fromLTWH(x, y, w, h);
      canvas.drawRect(
        rect,
        Paint()..color = strong ? selectedGold : const Color(0xdb12142c),
      );
      text.paint(canvas, Offset(x + 6, y + 3));
      text.dispose();
      city._labels[id] = rect;
    }

    if (city._names && close) {
      for (final id in places.keys) {
        label(id, id == current);
      }
    } else {
      final hover = city._hover;
      if (hover != null && hover != current) label(hover, false);
      if (current != null) label(current, true);
    }
  }

  @override
  bool shouldRepaint(_CityPainter old) => true;
}

class _MiniMap extends StatelessWidget {
  const _MiniMap(this.city, {required this.compact});
  final CityViewState city;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? const Size(102, 60) : const Size(136, 80);
    return Semantics(
      label: 'Minimapa. Toque para ir ao projeto mais perto.',
      child: GestureDetector(
        key: const Key('mini-map'),
        onTapUp: (details) {
          final c = (details.localPosition.dx - 3) / size.width * columns;
          final l = (details.localPosition.dy - 3) / size.height * rows;
          var best = places.keys.first, distance = double.infinity;
          for (final e in places.entries) {
            final d = Offset(e.value.c + .5 - c, e.value.l + .5 - l).distance;
            if (d < distance) {
              distance = d;
              best = e.key;
            }
          }
          city.widget.onPick(best);
        },
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xd112142c), width: 3),
          ),
          child: CustomPaint(size: size, painter: _MiniPainter(city)),
        ),
      ),
    );
  }
}

class _MiniPainter extends CustomPainter {
  _MiniPainter(this.city) : super(repaint: city._frame);
  final CityViewState city;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / (columns * 8), size.height / (rows * 8));
    final paint = Paint()..isAntiAlias = false;
    void rect(double x, double y, double w, double h, int color) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), paint..color = Color(color));
    final current = city._destination ?? city._place;
    for (var l = 0; l < rows; l++) {
      for (var c = 0; c < columns; c++) {
        final k = tileAt(c, l);
        rect(
          c * 8.0,
          l * 8.0,
          8,
          8,
          k == '#' || k == '='
              ? 0xffcbbfa6
              : 'Wbf'.contains(k)
              ? 0xff3f86c9
              : l < 2 && c < 5
              ? 0xff8b7a93
              : 0xff4d8c5a,
        );
        final id = buildings[(c: c, l: l)];
        if (id != null) {
          rect(
            c * 8.0 + 1,
            l * 8.0 + 1,
            6,
            6,
            id == current ? 0xffffd23f : 0xfff4f1ff,
          );
        }
      }
    }
    final at = city.walker.position / 8;
    rect(at.dx - 4, at.dy - 7, 8, 8, 0xff1d1b2e);
    rect(at.dx - 3, at.dy - 6, 6, 6, 0xffff55a3);
  }

  @override
  bool shouldRepaint(_MiniPainter old) => true;
}
