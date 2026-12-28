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

class TitleBlock extends StatelessWidget {
  const TitleBlock(this.title, this.description, {super.key});
  final String title, description;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Semantics(header: true, child: Text(title, style: pixel(30))),
        Text(
          description,
          style: mono(19, AppPalette.of(context).textSecondary),
        ),
      ],
    ),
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
