import 'package:flutter/material.dart';

import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../widgets/game_ui.dart';
import '../widgets/console_portrait.dart';
import '../widgets/skill_icon.dart';

const _categories = [
  (Icons.code, 0xff6d3aa0, 0xffefe0ff),
  (Icons.widgets_outlined, 0xffa44806, 0xffffe7cc),
  (Icons.storage_rounded, 0xff257334, 0xffdcf1dd),
  (Icons.build_outlined, 0xff215bb3, 0xffdbe8fb),
  (Icons.fact_check_outlined, 0xff9d3026, 0xfffbdcd9),
  (Icons.schema_outlined, 0xff146777, 0xffccf4fb),
];

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});
  @override
  Widget build(BuildContext context) {
    const profile = PortfolioData.profile;
    const skills = PortfolioData.skillCategories;
    final mobile = MediaQuery.sizeOf(context).width < 900;
    final stats = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ColoredBox(
          color: ink,
          child: Padding(padding: EdgeInsets.all(4), child: ConsolePortrait()),
        ),
        const SizedBox(height: 14),
        for (final (icon, label, value, tint) in [
          (
            'name',
            'Nome',
            '${profile.name} (${profile.shortName})',
            0xffe3cff2,
          ),
          ('class', 'Classe', profile.roleHeadline, 0xfffde3cc),
          (
            'education',
            'Formação',
            'Ciência da Computação (UEL)\nMestrando em CC (UEL)',
            0xffdbe8fb,
          ),
          ('city', 'Cidade', profile.location, 0xfffbdcd9),
          ('flag', 'Guilda', PortfolioData.experiences[2].role, 0xffdcf1dd),
        ]) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  color: Color(tint),
                  padding: const EdgeInsets.all(7),
                  child: sprite(icon, 24),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: pixel(16)),
                      Text(value),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 2, color: AppPalette.of(context).border),
        ],
      ],
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        const Text(
          'Concluí Ciência da Computação na UEL em dezembro de 2026, com um TCC de diretrizes de IHC para jogos de RPG. No mestrado, continuo essa pesquisa.',
        ),
        const Text(
          'Nas horas livres, procuro criar e estudar alguns jogos e estudar game design.',
        ),
        Text('Habilidades', style: pixel(26)),
        LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth < 566
                ? box.maxWidth
                : (box.maxWidth - 18) / 2;
            return Wrap(
              spacing: 18,
              runSpacing: 18,
              children: [
                for (final (i, c) in _categories.indexed)
                  SizedBox(
                    width: width,
                    child: _Skills(
                      title: skills[i].title,
                      labels: skills[i].skills,
                      colors: c,
                    ),
                  ),
              ],
            );
          },
        ),
        const _Skills(
          title: 'Conquistas',
          labels: ['Flutter (Udemy)', 'Docker (Udemy)', 'MySQL (Udemy)'],
          colors: (Icons.emoji_events_outlined, 0xff795700, 0xffffefbb),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TitleBlock('Ficha do personagem', 'Quem está jogando.'),
        Panel(
          padding: EdgeInsets.all(mobile ? 16 : 28),
          child: mobile
              ? Column(spacing: 20, children: [stats, details])
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 36,
                  children: [
                    SizedBox(width: 300, child: stats),
                    Expanded(child: details),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Skills extends StatelessWidget {
  const _Skills({
    required this.title,
    required this.labels,
    required this.colors,
  });
  final String title;
  final List<String> labels;
  final (IconData, int, int) colors;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      border: Border.all(color: AppPalette.of(context).border, width: 3),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: Color(colors.$2),
          padding: const EdgeInsets.all(8),
          child: Row(
            spacing: 10,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                color: Colors.white,
                child: Icon(colors.$1, color: Color(colors.$2), size: 24),
              ),
              Expanded(child: Text(title, style: pixel(19, Colors.white))),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in labels)
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 3,
                    horizontal: 8,
                  ),
                  color: Color(colors.$3),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      SkillIcon(
                        item.split(' (').first,
                        size: 21,
                        color: Color(colors.$2),
                      ),
                      Flexible(child: Text(item, style: body(19, ink))),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
