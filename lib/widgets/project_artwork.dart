import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';

/// Renderiza a captura de tela do projeto quando configurada ou um diagrama
/// vetorial específico para o domínio enquanto não houver imagem real.
class ProjectArtwork extends StatelessWidget {
  const ProjectArtwork({
    super.key,
    required this.project,
    this.height = 176,
    this.borderRadius = 14,
  });

  final ProjectItem project;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    final cover = project.imageAsset ?? project.gallery.firstOrNull?.asset;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: palette.surfaceElevated,
          border: Border.all(color: palette.border),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: cover != null
            ? Image.asset(
                cover,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    _PlaceholderDiagram(project: project, palette: palette),
              )
            : _PlaceholderDiagram(project: project, palette: palette),
      ),
    );
  }
}

class _PlaceholderDiagram extends StatelessWidget {
  const _PlaceholderDiagram({required this.project, required this.palette});

  final ProjectItem project;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _ArtworkPainter(
              kind: project.visualKind,
              accent: palette.accent,
              secondary: palette.accentSecondary,
              border: palette.border,
              surface: palette.surface,
              textMuted: palette.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _ArtworkPainter extends CustomPainter {
  const _ArtworkPainter({
    required this.kind,
    required this.accent,
    required this.secondary,
    required this.border,
    required this.surface,
    required this.textMuted,
  });

  final ProjectVisualKind kind;
  final Color accent;
  final Color secondary;
  final Color border;
  final Color surface;
  final Color textMuted;

  @override
  void paint(Canvas canvas, Size size) {
    final bgGrad = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          accent.withValues(alpha: 0.12),
          secondary.withValues(alpha: 0.08),
          surface.withValues(alpha: 0.4),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgGrad);

    final gridPaint = Paint()
      ..color = border.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (double x = 24; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 24; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    switch (kind) {
      case ProjectVisualKind.mobileScreens:
        _paintMobileScreens(canvas, size);
      case ProjectVisualKind.cinemaSeats:
        _paintCinemaSeats(canvas, size);
      case ProjectVisualKind.p2pWhiteboard:
        _paintP2pGraph(canvas, size);
      case ProjectVisualKind.databaseSchema:
        _paintDatabaseSchema(canvas, size);
      case ProjectVisualKind.sparkPipeline:
        _paintSparkPipeline(canvas, size);
      case ProjectVisualKind.licensePlate:
        _paintLicensePlate(canvas, size);
      case ProjectVisualKind.solarSystem:
        _paintSolarSystem(canvas, size);
      case ProjectVisualKind.fightingGame:
        _paintFightingGame(canvas, size);
    }
  }

  void _paintMobileScreens(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.52;
    for (var i = -1; i <= 1; i++) {
      final w = size.height * 0.36;
      final h = size.height * 0.66;
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx + i * (w * 0.85), cy + (i == 0 ? -4 : 6)),
          width: w,
          height: h,
        ),
        const Radius.circular(10),
      );
      canvas.drawRRect(rect, Paint()..color = surface.withValues(alpha: 0.92));
      canvas.drawRRect(
        rect,
        Paint()
          ..color = (i == 0 ? accent : border).withValues(alpha: 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      canvas.drawCircle(
        Offset(rect.outerRect.center.dx, rect.outerRect.top + 14),
        4,
        Paint()..color = i == 0 ? accent : secondary,
      );
    }
  }

  void _paintCinemaSeats(Canvas canvas, Size size) {
    final screenRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.26),
        width: size.width * 0.48,
        height: 8,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      screenRect,
      Paint()..color = secondary.withValues(alpha: 0.7),
    );

    const cols = 6;
    const rows = 3;
    final startX = size.width * 0.5 - (cols - 1) * 12.0;
    final startY = size.height * 0.44;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final selected = (r == 1 && (c == 2 || c == 3));
        final occupied = (r == 0 && c == 1) || (r == 2 && c == 4);
        final color = selected
            ? accent
            : (occupied
                  ? secondary.withValues(alpha: 0.55)
                  : border.withValues(alpha: 0.9));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(startX + c * 24.0, startY + r * 20.0),
              width: 15,
              height: 13,
            ),
            const Radius.circular(3),
          ),
          Paint()..color = color,
        );
      }
    }
  }

  void _paintP2pGraph(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.52;
    final r = math.min(size.width, size.height) * 0.28;
    final nodes = List<Offset>.generate(5, (i) {
      final angle = -math.pi / 2 + i * (2 * math.pi / 5);
      return Offset(cx + math.cos(angle) * r, cy + math.sin(angle) * r);
    });

    final edgePaint = Paint()
      ..color = secondary.withValues(alpha: 0.55)
      ..strokeWidth = 1.4;

    for (var i = 0; i < nodes.length; i++) {
      for (var j = i + 1; j < nodes.length; j++) {
        if ((i + j) % 2 == 1 || i == 0) {
          canvas.drawLine(nodes[i], nodes[j], edgePaint);
        }
      }
    }

    for (var i = 0; i < nodes.length; i++) {
      canvas.drawCircle(
        nodes[i],
        i == 0 ? 9 : 7,
        Paint()..color = i == 0 ? accent : surface,
      );
      canvas.drawCircle(
        nodes[i],
        i == 0 ? 9 : 7,
        Paint()
          ..color = i == 0 ? accent : secondary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
  }

  void _paintDatabaseSchema(Canvas canvas, Size size) {
    final boxes = [
      Rect.fromCenter(
        center: Offset(size.width * 0.3, size.height * 0.38),
        width: 78,
        height: 44,
      ),
      Rect.fromCenter(
        center: Offset(size.width * 0.7, size.height * 0.38),
        width: 78,
        height: 44,
      ),
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.68),
        width: 96,
        height: 44,
      ),
    ];

    final linePaint = Paint()
      ..color = accent.withValues(alpha: 0.7)
      ..strokeWidth = 1.5;
    canvas.drawLine(boxes[0].center, boxes[2].topCenter, linePaint);
    canvas.drawLine(boxes[1].center, boxes[2].topCenter, linePaint);

    for (var i = 0; i < boxes.length; i++) {
      final rrect = RRect.fromRectAndRadius(boxes[i], const Radius.circular(7));
      canvas.drawRRect(rrect, Paint()..color = surface);
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = i == 2 ? accent : secondary.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
  }

  void _paintSparkPipeline(Canvas canvas, Size size) {
    final start = Offset(size.width * 0.2, size.height * 0.52);
    final mid = Offset(size.width * 0.5, size.height * 0.52);
    final end = Offset(size.width * 0.8, size.height * 0.52);

    final linePaint = Paint()
      ..color = accent.withValues(alpha: 0.7)
      ..strokeWidth = 2;
    canvas.drawLine(start, end, linePaint);

    final stages = [
      (start, secondary, 14.0),
      (mid, accent, 18.0),
      (end, secondary, 14.0),
    ];
    for (final (pos, color, radius) in stages) {
      canvas.drawCircle(pos, radius, Paint()..color = surface);
      canvas.drawCircle(
        pos,
        radius,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  void _paintLicensePlate(Canvas canvas, Size size) {
    final plate = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.52),
        width: size.width * 0.56,
        height: size.width * 0.19,
      ),
      const Radius.circular(8),
    );
    canvas.drawRRect(plate, Paint()..color = surface.withValues(alpha: 0.95));
    canvas.drawRRect(
      plate,
      Paint()
        ..color = secondary.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    final inner = plate.outerRect;
    const chars = 7;
    final slot = inner.width * 0.8 / chars;
    for (var i = 0; i < chars; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            inner.left + inner.width * 0.1 + i * slot + slot * 0.18,
            inner.top + inner.height * 0.28,
            slot * 0.64,
            inner.height * 0.5,
          ),
          const Radius.circular(2),
        ),
        Paint()..color = accent.withValues(alpha: i == 3 ? 0.45 : 0.85),
      );
    }
    canvas.drawRect(
      inner.inflate(10),
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _paintSolarSystem(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.52);
    final maxR = math.min(size.width, size.height) * 0.38;
    final orbitPaint = Paint()
      ..color = border.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, maxR * 0.16, Paint()..color = secondary);
    for (var i = 1; i <= 3; i++) {
      final r = maxR * (0.18 + i * 0.27);
      canvas.drawCircle(center, r, orbitPaint);
      final angle = -math.pi / 4 + i * 2.1;
      canvas.drawCircle(
        center + Offset(math.cos(angle) * r, math.sin(angle) * r),
        4.0 + i * 1.5,
        Paint()..color = i == 2 ? accent : accent.withValues(alpha: 0.6),
      );
    }
  }

  void _paintFightingGame(Canvas canvas, Size size) {
    final ground = size.height * 0.74;
    canvas.drawLine(
      Offset(size.width * 0.16, ground),
      Offset(size.width * 0.84, ground),
      Paint()
        ..color = border
        ..strokeWidth = 2,
    );
    for (final (x, color) in [
      (size.width * 0.36, accent),
      (size.width * 0.64, secondary),
    ]) {
      final body = Paint()
        ..color = color
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      final hip = Offset(x, ground - size.height * 0.16);
      final neck = Offset(x, ground - size.height * 0.34);
      canvas.drawLine(hip, neck, body);
      canvas.drawLine(hip, Offset(x - 12, ground), body);
      canvas.drawLine(hip, Offset(x + 12, ground), body);
      final reach = x < size.width / 2 ? 22.0 : -22.0;
      canvas.drawLine(
        neck + const Offset(0, 8),
        neck + Offset(reach, 2),
        body,
      );
      canvas.drawCircle(neck - const Offset(0, 11), 9, Paint()..color = color);
    }
    for (var i = 0; i < 2; i++) {
      final bar = Rect.fromLTWH(
        i == 0 ? size.width * 0.14 : size.width * 0.56,
        size.height * 0.16,
        size.width * 0.3,
        8,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(bar, const Radius.circular(4)),
        Paint()..color = (i == 0 ? accent : secondary).withValues(alpha: 0.7),
      );
    }
  }

  @override
  bool shouldRepaint(_ArtworkPainter oldDelegate) {
    return oldDelegate.kind != kind ||
        oldDelegate.accent != accent ||
        oldDelegate.secondary != secondary ||
        oldDelegate.border != border ||
        oldDelegate.surface != surface;
  }
}
