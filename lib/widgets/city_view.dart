import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../city/actions.dart';
import '../city/brush.dart';
import '../city/city_controller.dart';
import '../city/city_map.dart';
import '../city/hero.dart';
import '../city/scenery.dart';
import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import 'game_ui.dart';

const _labelBack = Color(0xed111228);
const _labelSoft = Color(0xffc3c8ee);

/// Porto Ipê inteira: a cena desenhada, o personagem e, por cima, a placa de
/// cada bairro e o nome de cada prédio.
class CityBoard extends StatefulWidget {
  const CityBoard({
    super.key,
    required this.controller,
    required this.scale,
    required this.onPick,
    this.hint,
  });
  final CityController controller;

  /// Pontos lógicos por ponto da planta.
  final double scale;

  /// O visitante escolheu um prédio no mapa.
  final ValueChanged<String> onPick;

  /// Instrução da primeira visita, presa embaixo do mapa (computador).
  final Widget? hint;

  @override
  State<CityBoard> createState() => CityBoardState();
}

class CityBoardState extends State<CityBoard>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_walk);
  Duration _last = Duration.zero;
  Timer? _idle;
  ui.Image? _scene;
  (bool, CityPlan)? _sceneKey;
  final _nodes = {for (final id in places.keys) id: FocusNode()};
  bool _onStreet = false;

  CityController get _city => widget.controller;

  /// Prédio com o foco do teclado.
  String? get focused {
    for (final MapEntry(:key, :value) in _nodes.entries) {
      if (value.hasFocus) return key;
    }
    return null;
  }

  void focus(String id) => _nodes[id]!.requestFocus();

  @override
  void initState() {
    super.initState();
    _city.addListener(_schedule);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _schedule();
  }

  /// Andando, um quadro por sincronismo. Parado, 20 por segundo bastam.
  void _schedule() {
    final still = MediaQuery.disableAnimationsOf(context);
    final moving = _city.walking && !still;
    if (moving && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!moving && _ticker.isActive) {
      _ticker.stop();
    }
    if (moving || still) {
      _idle?.cancel();
      _idle = null;
    } else {
      _idle ??= Timer.periodic(const Duration(milliseconds: 50), (_) {
        if (_visible()) {
          _city.tick(.05);
        } else {
          _city.now += .05;
        }
      });
    }
  }

  bool _visible() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return false;
    final top = box.localToGlobal(Offset.zero).dy;
    return top < MediaQuery.sizeOf(context).height && top + box.size.height > 0;
  }

  void _walk(Duration elapsed) {
    final dt = math.min(.1, (elapsed - _last).inMicroseconds / 1e6);
    _last = elapsed;
    _city.tick(dt);
  }

  @override
  void dispose() {
    _city.removeListener(_schedule);
    _idle?.cancel();
    _ticker.dispose();
    _scene?.dispose();
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  ui.Image _paint(CityPlan plan, bool dark) {
    final recorder = ui.PictureRecorder();
    paintScene(Brush(Canvas(recorder), night: dark), plan);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(plan.width, plan.height);
    picture.dispose();
    return image;
  }

  Offset? _streetAt(Offset local) => _city.plan.streetAt(local / widget.scale);

  @override
  Widget build(BuildContext context) {
    final dark = night(context);
    final plan = _city.plan;
    if (_sceneKey != (dark, plan)) {
      _scene?.dispose();
      _scene = _paint(plan, dark);
      _sceneKey = (dark, plan);
    }
    final s = widget.scale;
    // Placas e nomes encolhem junto com o mapa menor que o desenho, para não
    // cobrirem a rua nem um ao outro.
    final k = math.min(1.0, s);
    final size = Size(plan.width * s, plan.height * s);
    return SizedBox.fromSize(
      size: size,
      child: ListenableBuilder(
        listenable: _city,
        builder: (context, _) => Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: MouseRegion(
                  cursor: _onStreet
                      ? SystemMouseCursors.click
                      : MouseCursor.defer,
                  onHover: (e) {
                    final over = _streetAt(e.localPosition) != null;
                    if (over != _onStreet) setState(() => _onStreet = over);
                  },
                  child: GestureDetector(
                    key: const Key('map-canvas'),
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) {
                      final point = _streetAt(d.localPosition);
                      if (point != null) _city.walkTo(point);
                    },
                    child: ClipRect(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          size: size,
                          painter: _CityPainter(_city, _scene!, s, dark),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            for (final block in plan.blocks)
              Positioned(
                left: block.sign.dx * s,
                top: block.sign.dy * s,
                child: FractionalTranslation(
                  translation: const Offset(-.5, 0),
                  child: Transform.scale(
                    scale: k,
                    alignment: Alignment.topCenter,
                    // Placa mais larga que o bairro encolhe até caber.
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: block.area.width * math.max(1, s) - 4,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: DistrictSign(
                          block.district,
                          key: Key('sign-${block.district.name}'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            for (final id in places.keys) _building(id, s, k),
            if (_city.hover != null &&
                Theme.of(context).platform != TargetPlatform.android &&
                Theme.of(context).platform != TargetPlatform.iOS &&
                !plan.narrow)
              _tip(_city.hover!, s, k),
            if (widget.hint != null)
              Positioned(
                left: 6,
                right: 6,
                bottom: 4,
                child: Center(child: widget.hint),
              ),
          ],
        ),
      ),
    );
  }

  Widget _building(String id, double s, double k) {
    final spot = _city.plan.spots[id]!;
    final place = places[id]!;
    final width = math.min(spot.slot * s, 132 * math.max(1, s) * k).toDouble();
    final selected = _city.current == id;
    final over = _city.hover == id;
    final back = selected
        ? selectedGold
        : over
        ? Colors.white
        : _labelBack;
    final front = selected || over ? ink : Colors.white;
    final soft = selected
        ? const Color(0xff3d3420)
        : over
        ? const Color(0xff46465e)
        : _labelSoft;
    final color = selected
        ? const Color(0xffb37a00)
        : Color(place.district.color);
    final label = Container(
      key: Key('label-$id'),
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(
        color: back,
        border: Border(bottom: BorderSide(color: color, width: 3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            place.name,
            maxLines: 1,
            softWrap: false,
            style: pixel(
              13,
              front,
            ).copyWith(height: 1.05, letterSpacing: .4),
          ),
          Text(
            place.what,
            maxLines: 1,
            softWrap: false,
            style: mono(15, soft).copyWith(height: .9, letterSpacing: 0),
          ),
        ],
      ),
    );
    return Positioned(
      left: spot.center * s - width / 2,
      top: spot.top * s - 34 * k,
      width: width,
      height: 64 * s + 34 * k,
      child: Semantics(
        button: true,
        selected: selected,
        label: '${place.name}, ${place.what}, ${place.district.label}',
        excludeSemantics: true,
        onTap: () => widget.onPick(id),
        child: InkWell(
          key: Key('building-$id'),
          focusNode: _nodes[id],
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          onTap: () => widget.onPick(id),
          onHover: (v) => _city.setHover(v ? id : null),
          onFocusChange: (v) => _city.setHover(v ? id : null),
          child: Align(
            alignment: Alignment.topCenter,
            child: Transform.scale(
              scale: k,
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: 32,
                child: OverflowBox(
                  maxWidth: double.infinity,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      label,
                      if (_city.visited.contains(id))
                        Positioned(
                          right: -4,
                          top: -4,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: const Color(0xff6fd08c),
                              border: Border.all(
                                color: const Color(0xff0b0a18),
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      if (selected)
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 35,
                          child: _Bounce(_city),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Caixa com a frase do projeto, junto do prédio sob o ponteiro.
  Widget _tip(String id, double s, double k) {
    final spot = _city.plan.spots[id]!;
    final project = PortfolioData.projects.firstWhere((p) => p.id == id);
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomSingleChildLayout(
          delegate: _TipPlace(
            spot.center * s,
            spot.top * s - 34 * k - 4,
            (spot.top + 70) * s,
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 260),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: ink, width: 3),
              boxShadow: const [
                BoxShadow(color: Color(0x4d000000), offset: Offset(0, 4)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(project.title, style: pixel(14, ink)),
                Text(
                  project.impact,
                  style: body(13, ink).copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Abaixo do prédio; sem espaço, acima do rótulo.
class _TipPlace extends SingleChildLayoutDelegate {
  const _TipPlace(this.center, this.above, this.below);
  final double center, above, below;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) => Offset(
    (center - child.width / 2).clamp(4, math.max(4, size.width - child.width - 4)),
    below + child.height > size.height ? above - child.height : below,
  );

  @override
  bool shouldRelayout(_TipPlace old) =>
      old.center != center || old.above != above || old.below != below;
}

/// Seta que quica sob o nome do projeto aberto.
class _Bounce extends StatelessWidget {
  const _Bounce(this.city);
  final CityController city;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 10),
    painter: _BouncePainter(city),
  );
}

class _BouncePainter extends CustomPainter {
  _BouncePainter(this.city) : super(repaint: city.frame);
  final CityController city;

  @override
  void paint(Canvas canvas, Size size) {
    final still = city.reduceMotion;
    final y = still || (city.now / .7).floor().isEven ? 0.0 : 4.0;
    final x = size.width / 2;
    canvas.drawPath(
      Path()
        ..moveTo(x - 6, y)
        ..lineTo(x + 6, y)
        ..lineTo(x, y + 6)
        ..close(),
      Paint()..color = selectedGold,
    );
  }

  @override
  bool shouldRepaint(_BouncePainter old) => true;
}

/// Placa do bairro, com a cor e o tema.
class DistrictSign extends StatelessWidget {
  const DistrictSign(this.district, {super.key});
  final District district;

  @override
  Widget build(BuildContext context) => Container(
    height: 28,
    padding: const EdgeInsets.fromLTRB(1, 1, 1, 1),
    decoration: BoxDecoration(
      color: const Color(0xff241a33),
      border: Border.all(color: const Color(0xff0b0a18), width: 2),
      boxShadow: const [
        BoxShadow(color: Color(0x59000000), offset: Offset(0, 3)),
      ],
    ),
    child: Container(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 0),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xff6a4f7c)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: Color(district.color),
              border: Border.all(color: const Color(0xff0b0a18), width: 2),
            ),
          ),
          Text(
            district.label,
            softWrap: false,
            style: pixel(15, Colors.white).copyWith(height: 1),
          ),
          Text(
            district.theme,
            softWrap: false,
            style: mono(17, const Color(0xffcfd3f4)).copyWith(height: 1),
          ),
        ],
      ),
    ),
  );
}

class _CityPainter extends CustomPainter {
  _CityPainter(this.city, this.scene, this.scale, this.dark)
    : super(repaint: city.frame);
  final CityController city;
  final ui.Image scene;
  final double scale;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final plan = city.plan;
    final walker = city.walker;
    final still = city.reduceMotion;
    final t = still ? 0.0 : city.now;
    canvas.save();
    canvas.scale(scale);
    canvas.drawImage(
      scene,
      Offset.zero,
      Paint()
        ..isAntiAlias = false
        ..filterQuality = scale < 1 ? FilterQuality.medium : FilterQuality.none,
    );
    final brush = Brush(canvas, night: dark);
    paintAlive(brush, plan, t);
    final marked = city.destination ?? city.hover ?? city.current;
    if (marked != null) _corners(brush, plan.spots[marked]!, t);
    final over = city.hover;
    if (over != null && over != marked) _corners(brush, plan.spots[over]!, t);
    if (walker.walking) _trail(brush, t);
    final x = round(walker.position.dx), y = round(walker.position.dy);
    brush.lit(x - 11, y - 2, 22, 4, 0x5c0f0c28);
    brush.lit(x - 8, y - 3, 16, 6, 0x5c0f0c28);
    final place = city.place;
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
      final since = still ? 1.9 : math.max(0.0, city.now - city.arrivedAt);
      arrivalActions[place]!(brush, since, x, y);
    } else {
      paintHero(canvas, x, y, facing: walker.facing, side: walker.side);
    }
    // Sem projeto escolhido, uma seta aponta para o personagem.
    if (city.current == null && !walker.walking) {
      final v = (t / .4).floor() % 2;
      for (var i = 0; i < 5; i++) {
        brush.lit(x - 5 + i, y - 58 - v + i, 11 - i * 2, 1, 0xffffffff);
      }
    }
    canvas.restore();
  }

  /// Cantoneiras no prédio marcado.
  void _corners(Brush b, Spot spot, double t) {
    final v = city.reduceMotion ? 0 : round(math.sin(t * 5) * 1.5);
    final a = spot.building.left, d = spot.building.top;
    for (final (i, j, s, u) in [
      (a - v, d - v, 1, 1),
      (a + 64 + v, d - v, -1, 1),
      (a - v, d + 64 + v, 1, -1),
      (a + 64 + v, d + 64 + v, -1, -1),
    ]) {
      b.lit(s > 0 ? i - 1 : i - 11, u > 0 ? j - 1 : j - 3, 12, 4, outline);
      b.lit(s > 0 ? i - 1 : i - 3, u > 0 ? j - 1 : j - 11, 4, 12, outline);
      b.lit(s > 0 ? i : i - 10, u > 0 ? j : j - 2, 10, 2, 0xffffd23f);
      b.lit(s > 0 ? i : i - 2, u > 0 ? j : j - 10, 2, 10, 0xffffd23f);
    }
  }

  /// Tracejado no chão do personagem até a porta.
  void _trail(Brush b, double t) {
    final route = city.walker.remaining;
    var next = 8 - (t * 24) % 10;
    for (var i = 1; i < route.length; i++) {
      final from = route[i - 1], to = route[i];
      final d = (to.dx - from.dx).abs() + (to.dy - from.dy).abs();
      if (d == 0) continue;
      for (; next < d; next += 10) {
        final p = Offset.lerp(from, to, next / d)!;
        final x = round(p.dx), y = round(p.dy);
        b.lit(x - 3, y - 4, 6, 6, outline);
        b.lit(x - 2, y - 3, 4, 4, 0xffffd23f);
      }
      next -= d;
    }
    final end = route.last;
    final v = (t * 4).floor() % 2;
    b.lit(end.dx - 9 - v, end.dy - 3, 18 + v * 2, 6, outline);
    b.lit(end.dx - 8 - v, end.dy - 2, 16 + v * 2, 4, 0xffffd23f);
    b.lit(end.dx - 4, end.dy - 1, 8, 2, outline);
  }

  @override
  bool shouldRepaint(_CityPainter old) =>
      old.scene != scene || old.scale != scale || old.city != city;
}
