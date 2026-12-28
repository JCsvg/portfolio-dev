import 'package:flutter/material.dart';

import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../widgets/game_ui.dart';

typedef _Quest = ({
  String title,
  String where,
  String period,
  String status,
  List<String> points,
});

final _quests = () {
  const education = PortfolioData.educationItems;
  const jobs = PortfolioData.experiences;
  _Quest job(int index, String name, String organization, String status) {
    final item = jobs[index];
    return (
      title: name,
      where: organization,
      period: item.period,
      status: status,
      points: item.bullets,
    );
  }

  return <_Quest>[
    (
      title: 'Ciência da Computação',
      where: education[1].institution,
      period: education[1].period,
      status: 'Concluída',
      points: education[1].highlights,
    ),
    job(3, jobs[3].organization, jobs[3].role, 'Concluída'),
    job(2, jobs[2].role, jobs[2].organization, 'Em andamento'),
    job(
      0,
      'Estágio no Dep de CC - UEL',
      '${jobs[0].role} · ${jobs[0].organization}',
      'Concluída',
    ),
    job(1, jobs[1].role, jobs[1].organization, 'Concluída'),
    (
      title: education[0].title,
      where: education[0].institution,
      period: education[0].period,
      status: 'Em andamento',
      points: education[0].highlights,
    ),
  ];
}();

class ExperienceSection extends StatefulWidget {
  const ExperienceSection({super.key});
  @override
  State<ExperienceSection> createState() => _ExperienceSectionState();
}

class _ExperienceSectionState extends State<ExperienceSection> {
  final _open = <int>{};

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final compact = MediaQuery.sizeOf(context).width < 860;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TitleBlock(
          'Diário de missões',
          'Minha trajetória. Escolha uma missão para ler o registro.',
        ),
        Divider(height: 1, thickness: 1, color: p.border),
        for (final (i, quest) in _quests.indexed) ...[
          Semantics(
            button: true,
            expanded: _open.contains(i),
            child: InkWell(
              key: Key('mission-$i'),
              onTap: () => setState(
                () => _open.contains(i) ? _open.remove(i) : _open.add(i),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: _summary(p, quest, _open.contains(i), compact),
              ),
            ),
          ),
          if (_open.contains(i))
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Text(quest.where, style: mono(19, p.textSecondary)),
                      for (final point in quest.points)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('•  ', style: body(16, p.accent)),
                            Expanded(child: Text(point, style: body(16))),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          Divider(height: 1, thickness: 1, color: p.border),
        ],
      ],
    );
  }

  Widget _summary(AppPalette p, _Quest quest, bool open, bool compact) {
    final title = Text(quest.title, style: pixel(19));
    final period = Text(quest.period, style: mono(19, p.textSecondary));
    final status = Text(
      quest.status,
      style: mono(
        19,
        quest.status == 'Em andamento' ? p.accent : p.textSecondary,
      ),
    );
    final sign = SizedBox(
      width: 20,
      child: Text(open ? '-' : '+', style: pixel(20, p.accent)),
    );
    if (!compact) {
      return Row(
        spacing: 12,
        children: [
          Expanded(child: title),
          SizedBox(width: 140, child: period),
          SizedBox(width: 130, child: status),
          sign,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [title, period, status],
          ),
        ),
        sign,
      ],
    );
  }
}
