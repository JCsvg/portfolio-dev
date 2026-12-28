import 'package:flutter/material.dart';

import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../widgets/game_ui.dart';
import '../widgets/hero_sprite.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});
  @override
  Widget build(BuildContext context) {
    const profile = PortfolioData.profile;
    final p = AppPalette.of(context);
    final compact = MediaQuery.sizeOf(context).width < 860;
    final data = [
      ('Nome', '${profile.name} (${profile.shortName})'),
      ('Classe', profile.roleHeadline),
      ('Formação', 'Ciência da Computação (UEL)\nMestrando em CC (UEL)'),
      ('Cidade', profile.location),
      ('Guilda', PortfolioData.experiences[2].role),
    ];
    final card = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Semantics(
          image: true,
          label: 'Personagem em pixel art',
          child: const HeroSprite(width: 128),
        ),
        const SizedBox(height: 6),
        for (final (label, value) in data)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              SizedBox(
                width: 92,
                child: Text(label, style: pixel(15, p.textSecondary)),
              ),
              Expanded(child: Text(value, style: body(15))),
            ],
          ),
      ],
    );
    final skills = [
      for (final category in PortfolioData.skillCategories)
        (category.title, category.skills.join(', ')),
      ('Conquistas', 'Flutter (Udemy), Docker (Udemy), MySQL (Udemy)'),
    ];
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final text in const [
          'Concluí Ciência da Computação na UEL em dezembro de 2026, com um TCC de diretrizes de IHC para jogos de RPG. No mestrado, continuo essa pesquisa.',
          'Nas horas livres, procuro criar e estudar alguns jogos e estudar game design.',
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Text(text, style: body(16)),
            ),
          ),
        const SizedBox(height: 16),
        Text('Habilidades', style: pixel(20)),
        const SizedBox(height: 8),
        for (final (title, list) in skills)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Flex(
              direction: compact ? Axis.vertical : Axis.horizontal,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: compact ? 0 : 16,
              children: [
                SizedBox(
                  width: compact ? null : 230,
                  child: Text(title, style: pixel(15, null)),
                ),
                if (compact)
                  Text(list, style: body(16))
                else
                  Expanded(child: Text(list, style: body(16))),
              ],
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TitleBlock('Ficha do personagem', 'Quem está jogando.'),
        if (compact)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 28,
            children: [card, details],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 56,
            children: [
              SizedBox(width: 300, child: card),
              Expanded(child: details),
            ],
          ),
      ],
    );
  }
}
