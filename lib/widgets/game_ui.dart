import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

bool night(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Widget sprite(String name, double width, [double? height]) => Image.asset(
  'assets/rpg/$name.png',
  width: width,
  height: height ?? width,
  fit: BoxFit.fill,
  filterQuality: FilterQuality.none,
  gaplessPlayback: true,
  excludeFromSemantics: true,
);

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.color,
    this.edge,
    this.padding = EdgeInsets.zero,
    this.shadow = true,
  });
  final Widget child;
  final Color? color, edge;
  final EdgeInsetsGeometry padding;
  final bool shadow;
  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      margin: const EdgeInsets.all(4),
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.surface,
        boxShadow: [
          if (shadow)
            const BoxShadow(offset: Offset(7, 8), color: Color(0x50000000)),
          for (final offset in const [
            Offset(4, 0),
            Offset(-4, 0),
            Offset(0, 4),
            Offset(0, -4),
          ])
            BoxShadow(offset: offset, color: edge ?? p.border),
        ],
      ),
      child: child,
    );
  }
}

class GameButton extends StatelessWidget {
  const GameButton(
    this.label,
    this.onTap, {
    super.key,
    this.primary = false,
    this.icon,
    this.compact = false,
  });
  final String label;
  final Widget? icon;
  final VoidCallback onTap;
  final bool primary, compact;
  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Panel(
      color: primary ? p.accent : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: compact ? 40 : 48),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 20,
              vertical: 6,
            ),
            child: Center(
              widthFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  ?icon,
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: pixel(
                        compact ? 16 : 18,
                        primary
                            ? (night(context) ? ink : Colors.white)
                            : p.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TitleBlock extends StatelessWidget {
  const TitleBlock(this.title, this.description, {super.key});
  final String title, description;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          style: pixel(MediaQuery.sizeOf(context).width < 700 ? 29 : 40),
        ),
      ),
      const SizedBox(height: 6),
      Text(description, style: body(21, AppPalette.of(context).textSecondary)),
      const SizedBox(height: 24),
    ],
  );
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

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (symbol, tint) = switch (status) {
      'Concluído' ||
      'Concluída' => (Icons.check_rounded, const Color(0xff83efb2)),
      'Em andamento' => (Icons.hourglass_top, const Color(0xff85dbff)),
      'Próxima' => (Icons.double_arrow, const Color(0xffd7b6ff)),
      'Em revisão' => (Icons.search, const Color(0xffffb978)),
      _ => (Icons.info_outline, const Color(0xffdae2ff)),
    };
    return Container(
      decoration: BoxDecoration(
        color: tint,
        border: Border.all(color: ink, width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x55000000), offset: Offset(0, 2)),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          Icon(symbol, size: 16, color: ink),
          Flexible(
            child: Text(status, style: body(18, ink).copyWith(height: 1.1)),
          ),
        ],
      ),
    );
  }
}
