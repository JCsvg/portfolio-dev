import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/world.dart';
import '../theme/app_theme.dart';
import 'game_ui.dart';
import 'map_painter.dart';

/// Mapa do Brasil. Tocar num ponto ou rótulo escolhe o projeto e o personagem
/// vai até lá pela estrada. No celular a câmera acompanha o personagem.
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
  State<WorldMap> createState() => WorldMapState();
}

class WorldMapState extends State<WorldMap>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this, value: 1)
    ..addStatusListener((_) => setState(() {}));
  late List<Cell> _path = [places[widget.selected]!.cell];
  var _facing = 1, _steps = 0;
  ui.Image? _ground;
  bool? _groundDark;
  MapLayout? _layout;

  bool get walking => _clock.isAnimating;

  int get _index => (_clock.value * (_path.length - 1)).floor();

  /// Célula em que o personagem está agora.
  Cell get position => _path[_index];

  /// Onde o ponto de um projeto aparece dentro do mapa.
  @visibleForTesting
  Offset screenOf(String id) => _layout!.center(id) - _layout!.camera;

  /// Retângulo do rótulo de um projeto dentro do mapa.
  @visibleForTesting
  Rect labelOf(String id) => _layout!.labels[id]!.shift(-_layout!.camera);

  @override
  void didUpdateWidget(WorldMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected == oldWidget.selected) return;
    _steps += _index;
    _path = pathBetween(position, places[widget.selected]!.cell);
    if (MediaQuery.disableAnimationsOf(context) || _path.length == 1) {
      _path = [_path.last];
      _clock.value = 1;
      return;
    }
    _clock.duration = Duration(milliseconds: 28 * (_path.length - 1));
    _clock.forward(from: 0);
  }

  /// Seta do teclado ou do direcional.
  void move(int dx, int dy) {
    if (walking) return;
    final next = cityToward(widget.selected, dx, dy, widget.matches);
    if (next != null) {
      widget.onSelect(next);
    } else {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            duration: Duration(seconds: 2),
            content: Text('Não há estrada para esse lado.'),
          ),
        );
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _ground?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = night(context);
    final p = AppPalette.of(context);
    if (_groundDark != dark) {
      _ground?.dispose();
      _ground = paintGround(dark);
      _groundDark = dark;
    }
    final screen = MediaQuery.sizeOf(context);
    final follow = screen.width < 700;
    final height = follow
        ? math.max(screen.height * .56, 340.0)
        : (screen.height * .68).clamp(420.0, 760.0);
    final city = places[widget.selected]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: height,
          decoration: BoxDecoration(
            border: Border.all(color: p.border, width: 4),
          ),
          child: LayoutBuilder(
            builder: (context, box) => Semantics(
              label: 'Mapa do Brasil com um ponto por projeto. A lista completa está abaixo.',
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  key: const Key('map-canvas'),
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) {
                    Focus.maybeOf(context)?.requestFocus();
                    final id = _layout!.hit(details.localPosition);
                    if (id != null && widget.matches.contains(id)) {
                      widget.onSelect(id);
                    }
                  },
                  child: AnimatedBuilder(
                    animation: _clock,
                    builder: (context, _) {
                      final at = position;
                      final layout = _layout = MapLayout.of(
                        box.biggest,
                        follow: follow,
                        hero: at,
                        previous: _layout,
                      );
                      final before = _path[math.max(0, _index - 1)];
                      if (at.x != before.x) _facing = (at.x - before.x).sign;
                      return CustomPaint(
                        size: box.biggest,
                        painter: MapPainter(
                          ground: _ground!,
                          layout: layout,
                          dark: dark,
                          hero: at,
                          facing: _facing,
                          step: _steps + _index,
                          selected: walking ? null : widget.selected,
                          matches: widget.matches,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          spacing: 12,
          children: [
            if (follow ||
                Theme.of(context).platform == TargetPlatform.android ||
                Theme.of(context).platform == TargetPlatform.iOS)
              _Pad(move),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  walking
                      ? 'A caminho de ${city.name}...'
                      : '${city.city}: ${city.name}. A descrição está abaixo do mapa.',
                  style: body(21, p.textPrimary),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Pad extends StatelessWidget {
  const _Pad(this.move);
  final void Function(int dx, int dy) move;
  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    Widget arrow(String label, IconData icon, int dx, int dy) => Positioned(
      left: (dx + 1) * 44,
      top: (dy + 1) * 36,
      width: 42,
      height: 34,
      child: IconButton(
        key: Key('pad-$label'),
        tooltip: label,
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          backgroundColor: p.surface,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: p.border, width: 2),
          ),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () => move(dx, dy),
        icon: Icon(icon, size: 22),
      ),
    );
    return SizedBox(
      width: 130,
      height: 106,
      child: Stack(
        children: [
          arrow('Norte', Icons.arrow_drop_up, 0, -1),
          arrow('Oeste', Icons.arrow_left, -1, 0),
          arrow('Leste', Icons.arrow_right, 1, 0),
          arrow('Sul', Icons.arrow_drop_down, 0, 1),
        ],
      ),
    );
  }
}
