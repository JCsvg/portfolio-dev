import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AmbientBackground extends StatefulWidget {
  const AmbientBackground({
    super.key,
    required this.child,
    required this.scroll,
  });
  final Widget child;
  final ScrollController scroll;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final _cycle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _cycle.stop();
    } else if (!_cycle.isAnimating) {
      _cycle.repeat();
    }
  }

  @override
  void dispose() {
    _cycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _CircuitPainter(
                  _cycle,
                  AppPalette.of(context),
                  widget.scroll,
                  MediaQuery.disableAnimationsOf(context),
                ),
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _CircuitPainter extends CustomPainter {
  _CircuitPainter(this.cycle, this.palette, this.scroll, this.reduceMotion)
    : super(repaint: Listenable.merge([cycle, scroll]));
  final ScrollController scroll;
  final bool reduceMotion;
  final Animation<double> cycle;
  final AppPalette palette;

  // Coordinates are local to the left edge. Mirroring reuses the same traces on the right.
  static final List<Path> tracks = [
    for (var i = 0; i < 3; i++)
      Path()
        ..moveTo(-8, i * 9)
        ..relativeLineTo(48.0 + i * 13, 0)
        ..relativeLineTo(38, 38)
        ..relativeLineTo(40.0 + i * 10, 0),
  ];
  static final List<PathMetric> metrics = [
    for (final track in tracks) track.computeMetrics().first,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final offset = !reduceMotion && scroll.hasClients ? scroll.offset : 0.0;
    final phase = cycle.value * math.pi * 2 + offset / 380;
    final radius = math.min(size.width * .66, 490.0);
    final centers = [
      (
        Offset(
          size.width * (.14 + .10 * math.sin(phase)),
          size.height * (.23 + .08 * math.cos(phase)),
        ),
        palette.accent,
      ),
      (
        Offset(
          size.width * (.85 + .09 * math.cos(phase)),
          size.height * (.72 + .08 * math.sin(phase)),
        ),
        palette.accentSecondary,
      ),
    ];
    for (final (center, color) in centers) {
      final region = Rect.fromCircle(center: center, radius: radius);
      canvas.drawRect(
        region,
        Paint()
          ..shader = RadialGradient(
            colors: [color.withValues(alpha: .17), color.withValues(alpha: 0)],
          ).createShader(region),
      );
    }

    final scale = (size.width / 1150).clamp(.52, 1.35);
    for (final (index, height) in [.12, .32, .69, .87].indexed) {
      final right = index.isOdd;
      final color = right ? palette.accentSecondary : palette.accent;
      canvas.save();
      canvas.translate(
        right ? size.width : 0,
        size.height * height + 55 * math.sin(offset / 300 + index),
      );
      canvas.scale(right ? -scale : scale, index < 2 ? scale : -scale);
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..color = color.withValues(alpha: .18);
      for (var i = 0; i < tracks.length; i++) {
        final route = metrics[i];
        canvas.drawPath(tracks[i], stroke);
        canvas.drawCircle(
          route.getTangentForOffset(route.length)!.position,
          2.8,
          stroke,
        );
        final progress = (cycle.value * 2 + index * .23 + i * .17) % 1;
        final distance = route.length * progress;
        final fade = math.sin(progress * math.pi);
        final signal = Paint()..color = color.withValues(alpha: .78 * fade);
        canvas.drawCircle(
          route.getTangentForOffset(distance)!.position,
          2.3,
          signal,
        );
        signal
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = color.withValues(alpha: .36 * fade);
        canvas.drawPath(
          route.extractPath(math.max(0, distance - 14), distance),
          signal,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CircuitPainter old) =>
      old.palette != palette ||
      old.cycle != cycle ||
      old.reduceMotion != reduceMotion ||
      old.scroll != scroll;
}
