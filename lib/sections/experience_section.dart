import 'package:flutter/material.dart';

import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../widgets/game_ui.dart';

typedef _Quest = ({
  String title,
  String icon,
  Color tint,
  String where,
  String period,
  String status,
  List<String> points,
});

final _quests = () {
  const education = PortfolioData.educationItems;
  const jobs = PortfolioData.experiences;
  _Quest job(
    int index,
    String name,
    String organization,
    String status,
    String icon,
    Color tint,
  ) {
    final item = jobs[index];
    return (
      title: name,
      icon: icon,
      tint: tint,
      where: organization,
      period: item.period,
      status: status,
      points: item.bullets,
    );
  }

  return <_Quest>[
    (
      title: 'Ciência da Computação',
      icon: 'education',
      tint: const Color(0xffa7d3ff),
      where: education[1].institution,
      period: education[1].period,
      status: 'Concluída',
      points: education[1].highlights,
    ),
    job(
      3,
      jobs[3].organization,
      jobs[3].role,
      'Concluída',
      'trophy',
      const Color(0xffffdc88),
    ),
    job(
      2,
      jobs[2].role,
      jobs[2].organization,
      'Em andamento',
      'flag',
      const Color(0xff9dedbc),
    ),
    job(
      0,
      'Estágio no Dep de CC - UEL',
      '${jobs[0].role} · ${jobs[0].organization}',
      'Concluída',
      'class',
      const Color(0xff90e7fb),
    ),
    job(
      1,
      jobs[1].role,
      jobs[1].organization,
      'Concluída',
      'chip',
      const Color(0xffffaca0),
    ),
    (
      title: education[0].title,
      icon: 'languages',
      tint: const Color(0xffd4b2ff),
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
  int? _active = 0;
  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final mobile = MediaQuery.sizeOf(context).width < 900;
    final active = _active ?? (mobile ? null : 0);
    final quest = _quests[active ?? 0];
    final details = Padding(
      padding: EdgeInsets.all(mobile ? 14 : 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          if (!mobile) Text(quest.title, style: pixel(28)),
          Text(quest.where, style: body(21, p.textSecondary)),
          for (final point in quest.points)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: body(22, p.accent)),
                Expanded(child: Text(point, style: body(mobile ? 21 : 23))),
              ],
            ),
        ],
      ),
    );
    final list = Panel(
      padding: EdgeInsets.all(mobile ? 0 : 8),
      child: Column(
        children: [
          for (final (i, q) in _quests.indexed) ...[
            _MissionRow(
              key: Key('mission-$i'),
              quest: q,
              selected: active == i,
              onTap: () =>
                  setState(() => _active = mobile && active == i ? null : i),
            ),
            if (active == i && mobile) details,
          ],
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TitleBlock(
          'Diário de missões',
          mobile
              ? 'Toque numa missão para ler o registro.'
              : 'Minha trajetória. Escolha uma missão para ler o registro.',
        ),
        if (mobile)
          list
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 24,
            children: [
              Expanded(flex: 45, child: list),
              Expanded(flex: 55, child: Panel(child: details)),
            ],
          ),
      ],
    );
  }
}

class _MissionRow extends StatelessWidget {
  const _MissionRow({
    super.key,
    required this.quest,
    required this.selected,
    required this.onTap,
  });
  final _Quest quest;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final badge = StatusBadge(quest.status);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? selectedGold : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: LayoutBuilder(
            builder: (context, box) {
              final narrow = box.maxWidth < 450;
              return Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 11,
                  horizontal: 10,
                ),
                child: Row(
                  spacing: 10,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: quest.tint,
                        border: Border.all(color: ink, width: 2),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x60000000),
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: sprite(quest.icon, narrow ? 24 : 30),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 3,
                        children: [
                          Text(
                            quest.title,
                            style: pixel(
                              narrow ? 17 : 19,
                              selected ? ink : p.textPrimary,
                            ),
                          ),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 10,
                            runSpacing: 4,
                            children: [
                              Text(
                                quest.period,
                                style: body(
                                  19,
                                  selected ? ink : p.textSecondary,
                                ),
                              ),
                              if (narrow) badge,
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (!narrow) badge,
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
