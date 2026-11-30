import 'package:flutter/material.dart';

import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import '../widgets/skill_icon.dart';

class StackSection extends StatelessWidget {
  const StackSection({super.key, required this.categories});
  final List<SkillCategory> categories;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 660;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader(
              title: 'Stack técnica',
              compactSubtitle: 'Tecnologias e práticas que utilizo',
              subtitle: 'Ferramentas usadas em projetos entregues, estágio, pesquisa e extensão universitária.',
            ),
            const SizedBox(height: 16),
            for (final category in categories) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 6,
                  children: [
                    SizedBox(
                      width: wide ? 200 : constraints.maxWidth,
                      child: Text(
                        category.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    SizedBox(
                      width: wide
                          ? constraints.maxWidth - 216
                          : constraints.maxWidth,
                      child: Wrap(
                        spacing: 18,
                        runSpacing: 12,
                        children: [
                          for (final name in category.skills)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SkillIcon(name),
                                const SizedBox(width: 7),
                                Text(
                                  name,
                                  style: AppTypography.mono(
                                    context,
                                    fontSize: 13,
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: palette.border),
            ],
          ],
        );
      },
    );
  }
}
