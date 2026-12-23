import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/world.dart';
import '../theme/app_theme.dart';
import 'game_ui.dart';
import 'hero_act.dart';
import 'map_scene.dart';
import 'orrery.dart';
import 'project_card.dart';
import 'villagers.dart';

class WorldMap extends StatefulWidget {
  const WorldMap({
    super.key,
    required this.selected,
    required this.matches,
    required this.onSelect,
  });
  final String selected;
  final Set<String> matches;
  final ValueChanged<String> onSelect;
  @override
  State<WorldMap> createState() => _WorldMapState();
}

class _WorldMapState extends State<WorldMap>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this, value: 1);
  late Walk _route = Walk([places[widget.selected]!.stop]);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Sem isso o personagem pisca na primeira vez que muda de lado.
    for (final face in ['front', 'back', 'side']) {
      for (int i = 0; i < 3; i++) {
        precacheImage(AssetImage('assets/rpg/jc-$face$i.png'), context);
      }
    }
  }

  @override
  void didUpdateWidget(WorldMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected == oldWidget.selected) return;
    _route = Walk.between(
      _route.at(_clock.value).position,
      places[widget.selected]!.stop,
    );
    if (MediaQuery.disableAnimationsOf(context) || _route.length == 0) {
      _clock.value = 1;
      return;
    }
    _clock.duration = Duration(
      milliseconds: (_route.length * 2.4).round().clamp(360, 5600),
    );
    _clock.forward(from: 0);
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = night(context);
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppPalette.of(context).border, width: 4),
      ),
      child: AspectRatio(
        aspectRatio: 1216 / 720,
        child: FittedBox(
          child: SizedBox(
            width: 1216,
            height: 720,
            child: Stack(
              children: [
                RepaintBoundary(
                  child: Stack(
                    children: [
                      sprite(dark ? 'world-night' : 'world-day', 1216, 720),
                      Positioned.fill(
                        child: CustomPaint(painter: _RoadPainter(dark)),
                      ),
                      Positioned.fill(child: MapScenery(dark: dark)),
                      for (final (i, name) in regions.values.indexed)
                        Positioned(
                          left: i.isEven ? 14 : 648,
                          top: i < 2 ? 14 : 380,
                          child: Container(
                            color: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            child: Text(name, style: pixel(19, ink)),
                          ),
                        ),
                    ],
                  ),
                ),
                const Positioned.fill(child: Villagers()),
                AnimatedBuilder(
                  animation: _clock,
                  builder: (_, _) =>
                      Observatory(position: _route.at(_clock.value).position),
                ),
                if (widget.matches.contains('sistema-solar'))
                  Positioned(
                    left: 1008,
                    top: 388,
                    width: 192,
                    height: 176,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        key: const Key('tower-entrance'),
                        excludeFromSemantics: true,
                        behavior: HitTestBehavior.opaque,
                        onTap: () => widget.onSelect('sistema-solar'),
                      ),
                    ),
                  ),
                for (final entry in places.entries)
                  Positioned(
                    // O Sistema Solar flutua acima da torre, com o nome no topo.
                    left: entry.key == 'sistema-solar'
                        ? 1036
                        : entry.value.building.dx - 82,
                    top: entry.key == 'sistema-solar'
                        ? 208
                        : entry.value.building.dy - 38,
                    width: entry.key == 'sistema-solar'
                        ? Orrery.size.width
                        : 164,
                    child: Opacity(
                      opacity: widget.matches.contains(entry.key) ? 1 : .27,
                      child: Semantics(
                        selected: widget.selected == entry.key,
                        button: true,
                        child: TextButton(
                          key: Key('project-${entry.key}'),
                          onPressed: widget.matches.contains(entry.key)
                              ? () => widget.onSelect(entry.key)
                              : null,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: const LinearBorder(),
                          ),
                          child: Column(
                            verticalDirection: entry.key == 'sistema-solar'
                                ? VerticalDirection.up
                                : VerticalDirection.down,
                            children: [
                              if (entry.key == 'sistema-solar')
                                const Orrery()
                              else ...[
                                sprite(entry.key, 64),
                                const SizedBox(height: 12),
                              ],
                              Container(
                                color: widget.selected == entry.key
                                    ? selectedGold
                                    : ink,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                child: Text(
                                  entry.value.name,
                                  style: pixel(
                                    16,
                                    widget.selected == entry.key
                                        ? ink
                                        : Colors.white,
                                    600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _clock,
                      builder: (context, child) {
                        final t = _clock.value;
                        final (:position, :heading) = _route.at(t);
                        final holdingCube =
                            widget.selected == 'cubix' && t == 1;
                        final inTower = insideTower(position);
                        final atRoof = inTower && towerProgress(position) > .5;
                        final foot = inTower
                            ? (atRoof ? towerRoof : towerDoor)
                            : position;
                        final doors = [
                          for (final door in [towerDoor, towerRoof])
                            (door: door, state: towerPassage(door, position)),
                        ];
                        final inside = inTower
                            ? doors[atRoof ? 1 : 0].state.inside
                            : 0.0;
                        // Na porta ele anda para o fundo (de costas) ou sai
                        // de frente, nos dois andares.
                        // Parado numa porta ou lugar, vira para o que faz.
                        final arrived = t == 1;
                        final face = inTower && !arrived
                            ? ((heading.dy < 0) == atRoof ? 'front' : 'back')
                            : holdingCube || arrived || heading.dx != 0
                            ? 'side'
                            : heading.dy < 0
                            ? 'back'
                            : 'front';
                        final frame = _clock.isAnimating
                            ? [0, 1, 0, 2][(t * _route.length / 24).floor() % 4]
                            : 0;
                        List<Widget> leaves({required bool front}) => [
                          for (final (:door, :state) in doors)
                            if ((state.inside > 0) == front)
                              TowerDoor(
                                key: ValueKey(door),
                                door: door,
                                open: state.open,
                              ),
                        ];
                        return Stack(
                          children: [
                            if (_clock.isAnimating)
                              Positioned.fill(
                                child: CustomPaint(painter: _Trail(_route, t)),
                              ),
                            ...leaves(front: false),
                            _Hero(
                              key: const ValueKey('hero'),
                              hidden: inside >= 1,
                              foot: foot,
                              inside: inside,
                              flip: !arrived && !holdingCube && heading.dx < 0,
                              image: 'jc-$face$frame',
                            ),
                            if (t == 1 && widget.selected != 'cubix')
                              Positioned(
                                key: Key('act-${widget.selected}'),
                                left: foot.dx + 16,
                                top: foot.dy - 60,
                                child: HeroAct(widget.selected),
                              ),
                            if (holdingCube)
                              Positioned(
                                key: const Key('hero-cubix'),
                                left: foot.dx + 7,
                                top: foot.dy - 36,
                                child: const ProjectIcon('cubix', 22),
                              ),
                            ...leaves(front: true),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Personagem no mapa. Ao passar de uma porta, afasta, escurece e é recortado
/// pelo batente.
class _Hero extends StatelessWidget {
  const _Hero({
    super.key,
    required this.hidden,
    required this.foot,
    required this.inside,
    required this.flip,
    required this.image,
  });
  // Lá dentro ele fica montado, só sem aparecer, para não piscar na volta.
  final bool hidden;
  final Offset foot;
  final double inside;
  final bool flip;
  final String image;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: Offstage(
      offstage: hidden,
      child: ClipRect(
        clipper: inside > 0 ? _Doorway(foot) : null,
        clipBehavior: inside > 0 ? Clip.hardEdge : Clip.none,
        child: Stack(
          children: [
            Positioned(
              left: foot.dx - 27,
              top: foot.dy - 62 - (10 * inside).roundToDouble(),
              child: Transform.scale(
                scale: 1 - .22 * inside,
                alignment: Alignment.bottomCenter,
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(
                    Colors.black.withValues(alpha: .65 * inside),
                    BlendMode.srcATop,
                  ),
                  child: Column(
                    children: [
                      Transform.flip(
                        key: const Key('map-hero'),
                        flipX: flip,
                        child: sprite(image, 54, 66),
                      ),
                      Container(width: 36, height: 4, color: Colors.black38),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Doorway extends CustomClipper<Rect> {
  const _Doorway(this.foot);
  final Offset foot;
  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(foot.dx - 28, foot.dy - 64, foot.dx + 28, foot.dy + 4);
  @override
  bool shouldReclip(_Doorway old) => old.foot != foot;
}

class _Trail extends CustomPainter {
  _Trail(this.route, this.t);
  final Walk route;
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = selectedGold;
    for (double d = route.length - 8; d > route.length * t; d -= 22) {
      final point = route.at(d / route.length).position;
      if (insideTower(point)) continue;
      canvas.drawRect(
        Rect.fromCenter(center: point, width: 6, height: 6),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Trail old) => old.t != t || old.route != route;
}

class _RoadPainter extends CustomPainter {
  _RoadPainter(this.dark);
  final bool dark;
  @override
  void paint(Canvas c, Size size) {
    final paint = Paint()..isAntiAlias = false;
    void rect(Offset center, double w, double h, Color color) {
      c.drawRect(
        Rect.fromCenter(center: center, width: w, height: h),
        paint..color = color,
      );
    }

    for (final width in [28.0, 20.0]) {
      for (final road in roads) {
        for (int i = 1; i < road.length; i++) {
          final a = road[i - 1], b = road[i], v = b - a, mid = (a + b) / 2;
          if (insideTower(mid)) continue;
          final pier = mid.dx >= 720 && mid.dy < 360;
          final rail = mid.dy >= 496 && mid.dx < 608;
          final stone = mid.dy > 360 && !rail;
          final color = width == 28
              ? ink.withValues(alpha: .72)
              : pier
              ? (dark ? const Color(0xff704844) : const Color(0xffcb8746))
              : stone
              ? (dark ? const Color(0xff525eae) : const Color(0xffa5aeec))
              : rail
              ? const Color(0xff39293b)
              : (dark ? const Color(0xff817379) : const Color(0xffdfb882));
          rect(mid, v.dx.abs() + width, v.dy.abs() + width, color);
          if (width == 28) continue;
          for (double d = 0; d < v.distance; d += pier ? 8 : 12) {
            final p = a + v * (d / v.distance);
            if (rail || pier || stone) {
              rect(
                p,
                v.dx == 0 ? 20 : 3,
                v.dx == 0 ? 3 : 20,
                rail ? const Color(0xff876350) : Colors.black26,
              );
            } else {
              rect(p + Offset(0, math.sin(d) * 5), 4, 3, Colors.black12);
            }
          }
          if (rail) {
            for (final dy in [-7.0, 7.0]) {
              rect(mid + Offset(0, dy), v.distance, 3, const Color(0xffa49ac7));
            }
          }
        }
      }
    }
    for (final x in [692.0, 748.0]) {
      rect(Offset(x, 294), 8, 86, ink);
      for (final y in [252.0, 334.0]) {
        rect(Offset(x, y), 16, 16, ink);
        rect(Offset(x, y - 2), 10, 8, const Color(0xffb88b69));
      }
    }
    for (double y = 256; y <= 332; y += 8) {
      rect(
        Offset(720, y),
        48,
        6,
        dark ? const Color(0xff815952) : const Color(0xffca944c),
      );
    }
    for (final (radius, color) in [
      (42.0, ink),
      (38.0, const Color(0xff5868ac)),
      (24.0, const Color(0xff233968)),
      (19.0, const Color(0xff298dcc)),
    ]) {
      for (double dy = -radius; dy <= radius; dy += 4) {
        rect(
          Offset(608, 360 + dy),
          math.sqrt(radius * radius - dy * dy).roundToDouble() * 2,
          4,
          color,
        );
      }
    }
    rect(const Offset(608, 360), 8, 22, skyColor);
  }

  static const skyColor = Color(0xff98eeff);
  @override
  bool shouldRepaint(_RoadPainter old) => old.dark != dark;
}
