import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.compactSubtitle,
  });
  final String title;
  final String? subtitle;
  final String? compactSubtitle;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(height: 1, color: palette.border),
        const SizedBox(height: 22),
        Semantics(
          header: true,
          child: Text(
            title,
            style: Theme.of(context).textTheme.headlineLarge
                ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -1.6),
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final text = constraints.maxWidth < 700
                  ? compactSubtitle ?? subtitle!
                  : subtitle!;
              return Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    text,
                    maxLines: 1,
                    semanticsLabel: subtitle,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: palette.textSecondary, height: 1.5),
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
