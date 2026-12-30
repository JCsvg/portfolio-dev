import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

bool night(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// Botão principal (cheio) ou leve (só contorno).
class GameButton extends StatelessWidget {
  const GameButton(
    this.label,
    this.onTap, {
    super.key,
    this.light = false,
    this.small = false,
  });
  final String label;
  final VoidCallback onTap;
  final bool light, small;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final color = light ? p.textPrimary : p.onAccent;
    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: [
          if (!light)
            const BoxShadow(color: Color(0x47000000), offset: Offset(0, 4)),
        ],
      ),
      child: Material(
        color: light ? Colors.transparent : p.accent,
        shape: light
            ? Border.all(color: p.border, width: 2)
            : const RoundedRectangleBorder(),
        child: InkWell(
          onTap: onTap,
          hoverColor: color.withValues(alpha: .1),
          focusColor: color.withValues(alpha: .25),
          child: Container(
            constraints: BoxConstraints(minHeight: small ? 38 : 44),
            padding: EdgeInsets.symmetric(
              horizontal: small ? 16 : 18,
              vertical: 6,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: pixel(small ? 16 : 17, color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ação secundária, com sublinhado na cor de destaque.
class GameLink extends StatelessWidget {
  const GameLink(this.label, this.onTap, {super.key});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        child: Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: p.accent, width: 2)),
          ),
          padding: const EdgeInsets.only(bottom: 2),
          child: Text(label, style: pixel(17, p.textPrimary)),
        ),
      ),
    );
  }
}

/// Título de seção com a frase ao lado.
class TitleBlock extends StatelessWidget {
  const TitleBlock(
    this.title,
    this.description, {
    super.key,
    this.center = false,
  });
  final String title;
  final String? description;

  /// No mapa, o título fica sobre o meio do bloco, que também é centralizado.
  final bool center;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 860;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Wrap(
        alignment: center ? WrapAlignment.center : WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: 16,
        runSpacing: 4,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: pixel(compact ? 24 : 28)),
          ),
          if (description != null)
            Text(
              description!,
              style: mono(
                compact ? 18 : 20,
                AppPalette.of(context).textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

/// Janela de jogo: moldura de pixels com os cantos chanfrados.
class PixelFrame extends StatelessWidget {
  const PixelFrame({
    super.key,
    this.child,
    this.padding = EdgeInsets.zero,
    this.gold = false,
  });
  final Widget? child;

  /// Espaço por dentro da moldura de 10.
  final EdgeInsets padding;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return CustomPaint(
      painter: _FramePainter(
        p.frameEdge,
        gold ? selectedGold : p.frameRing,
        p.surface,
      ),
      child: Padding(
        padding: const EdgeInsets.all(10) + padding,
        child: child,
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter(this.edge, this.ring, this.fill);
  final Color edge, ring, fill;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final paint = Paint()..isAntiAlias = false;
    void rect(double x, double y, double width, double height, Color color) =>
        canvas.drawRect(
          Rect.fromLTWH(x, y, width, height),
          paint..color = color,
        );
    rect(4, 0, w - 8, h, edge);
    rect(0, 4, w, h - 8, edge);
    rect(2, 2, w - 4, h - 4, edge);
    rect(4, 2, w - 8, h - 4, ring);
    rect(2, 4, w - 4, h - 8, ring);
    rect(6, 4, w - 12, h - 8, fill);
    rect(4, 6, w - 8, h - 12, fill);
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.edge != edge || old.ring != ring || old.fill != fill;
}

/// Desenho pequeno feito de linhas de texto, um caractere por ponto.
class PixelIcon extends StatelessWidget {
  const PixelIcon(this.rows, {super.key, this.size = 2});
  final List<String> rows;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(rows.first.length * size, rows.length * size),
    painter: _IconPainter(rows, size),
  );
}

const _iconColors = {
  'k': 0xff12102a,
  'w': 0xfff4f1ff,
  'y': 0xffffd23f,
  'o': 0xffe8952b,
  'g': 0xff4fc474,
  'v': 0xff2f8a58,
  'b': 0xff4c92ff,
  'a': 0xff2a55b8,
  'r': 0xffe2592b,
  'p': 0xffb694ff,
  'c': 0xff7cf0ff,
  'm': 0xff8d879c,
};

class _IconPainter extends CustomPainter {
  const _IconPainter(this.rows, this.size_);
  final List<String> rows;
  final double size_;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        final color = _iconColors[rows[y][x]];
        if (color == null) continue;
        canvas.drawRect(
          Rect.fromLTWH(x * size_, y * size_, size_, size_),
          paint..color = Color(color),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.rows != rows;
}

void reveal(BuildContext context, {double alignment = 0}) {
  Scrollable.ensureVisible(
    context,
    alignment: alignment,
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 430),
    curve: Curves.easeOutCubic,
  );
}
