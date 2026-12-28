import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../city/brush.dart';
import '../city/vignettes.dart';
import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../widgets/game_ui.dart';

const _firstYear = 2021, _years = 7;

typedef Quest = ({
  String title,
  String where,
  String period,
  bool active,
  List<String> points,
  List<String> tags,
  int from,
  int to,
  String building,
});

/// As sete missões: as em andamento primeiro, depois as concluídas.
final List<Quest> quests = () {
  final [masters, bachelor, ..._] = PortfolioData.educationItems;
  final [dep, eldorado, pet, codifica, gemp] = PortfolioData.experiences;
  return <Quest>[
    (
      title: masters.title,
      where: masters.institution,
      period: masters.period,
      active: true,
      points: masters.highlights,
      tags: const [],
      from: 2027,
      to: 2028,
      building: 'ensalamento',
    ),
    (
      title: pet.role,
      where: pet.organization,
      period: pet.period,
      active: true,
      points: pet.bullets,
      tags: pet.tags,
      from: 2024,
      to: 2028,
      building: 'mobicode',
    ),
    (
      title: gemp.role,
      where: gemp.organization,
      period: gemp.period,
      active: true,
      points: gemp.bullets,
      tags: gemp.tags,
      from: 2024,
      to: 2028,
      building: 'ensalamento',
    ),
    (
      title: 'Ciência da Computação',
      where: bachelor.institution,
      period: bachelor.period,
      active: false,
      points: bachelor.highlights,
      tags: const [],
      from: 2021,
      to: 2027,
      building: 'ensalamento',
    ),
    (
      title: codifica.organization,
      where: codifica.role,
      period: codifica.period,
      active: false,
      points: codifica.bullets,
      tags: codifica.tags,
      from: 2023,
      to: 2026,
      building: 'sdwb',
    ),
    (
      title: 'Estágio no Dep de CC - UEL',
      where: '${dep.role} · ${dep.organization}',
      period: dep.period,
      active: false,
      points: dep.bullets,
      tags: dep.tags,
      from: 2026,
      to: 2027,
      building: 'ensalamento',
    ),
    (
      title: eldorado.role,
      where: eldorado.organization,
      period: eldorado.period,
      active: false,
      points: eldorado.bullets,
      tags: eldorado.tags,
      from: 2026,
      to: 2027,
      building: 'omarchy',
    ),
  ];
}();

const _activeIcon = [
  '..kkkkkkkk..',
  '.kyyyyyyyyk.',
  'kyyyykkyyyyk',
  'kyyyykkyyyyk',
  'kyyyykkyyyyk',
  'kyyyykkyyyyk',
  'kyyyyyyyyyyk',
  'kyyyykkyyyyk',
  'kyyyykkyyyyk',
  'kooooooooook',
  '.kooooooook.',
  '..kkkkkkkk..',
];
const _doneIcon = [
  '..kkkkkkkk..',
  '.kggggggggk.',
  'kggggggggggk',
  'kggggggggwgk',
  'kgggggggwwgk',
  'kgwggggwwggk',
  'kgwwggwwgggk',
  'kggwwwwggggk',
  'kgggwwgggggk',
  'kvvvvvvvvvvk',
  '.kvvvvvvvvk.',
  '..kkkkkkkk..',
];

class ExperienceSection extends StatefulWidget {
  const ExperienceSection({super.key});
  @override
  State<ExperienceSection> createState() => _ExperienceSectionState();
}

class _ExperienceSectionState extends State<ExperienceSection> {
  int _open = 0;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final wide = screen.width > 1180, compact = screen.width <= 700;
    const title = TitleBlock(
      'Diário de missões',
      'Minha trajetória. Escolha uma missão para ler o registro.',
    );
    if (wide) {
      return SizedBox(
        height: (screen.height - 52).clamp(692.0, 860.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            title,
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  Expanded(flex: 112, child: _log(context, fill: true)),
                  Expanded(flex: 100, child: _entry(context, scene: true)),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: compact ? 0 : 14,
      children: [
        title,
        _log(context, fill: false, compact: compact),
        if (!compact) _entry(context, scene: false),
      ],
    );
  }

  /// Lista das missões com a linha do tempo.
  Widget _log(
    BuildContext context, {
    required bool fill,
    bool compact = false,
  }) {
    final p = AppPalette.of(context);
    final lead = compact ? 28.0 : 38.0;
    Widget heading(String text, Color color) => Padding(
      padding: const EdgeInsets.fromLTRB(0, 6, 0, 3),
      child: Text(text, style: pixel(14, color)),
    );
    Widget mission(int i) {
      final row = _mission(context, i, compact);
      if (fill) return Flexible(child: SizedBox(height: 92, child: row));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: compact ? 90 : 70, child: row),
          // No celular o registro abre logo abaixo da missão escolhida.
          if (compact && i == _open) _entry(context, scene: false),
        ],
      );
    }

    final active = [
      for (final (i, q) in quests.indexed)
        if (q.active) i,
    ];
    final done = [
      for (final (i, q) in quests.indexed)
        if (!q.active) i,
    ];
    return PixelFrame(
      child: Column(
        mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                SizedBox(width: compact ? lead : lead + 276),
                for (var y = 0; y < _years; y++)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.only(left: 4),
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(color: p.border, width: 2),
                        ),
                      ),
                      child: Text(
                        '${_firstYear + y}',
                        softWrap: false,
                        style: mono(17, p.textSecondary),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          heading('Em andamento', p.accent),
          for (final i in active) mission(i),
          heading('Concluídas', p.textSecondary),
          for (final i in done) mission(i),
        ],
      ),
    );
  }

  Widget _mission(BuildContext context, int i, bool compact) {
    final p = AppPalette.of(context);
    final quest = quests[i];
    final selected = i == _open;
    final icon = Padding(
      padding: const EdgeInsets.only(left: 4),
      child: PixelIcon(quest.active ? _activeIcon : _doneIcon),
    );
    final name = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          quest.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: pixel(compact ? 14 : 15),
        ),
        Text(quest.period, style: mono(17, p.textSecondary)),
      ],
    );
    final bar = CustomPaint(
      painter: _BarPainter(quest, selected, p.border),
      child: const SizedBox.expand(),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Semantics(
        button: true,
        selected: selected,
        label: '${quest.title}, ${quest.period}, '
            '${quest.active ? 'Em andamento' : 'Concluída'}',
        excludeSemantics: true,
        onTap: () => setState(() => _open = i),
        child: Material(
          color: selected ? p.border : p.surfaceAlt,
          child: InkWell(
            key: Key('mission-$i'),
            onTap: () => setState(() => _open = i),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: selected ? selectedGold : Colors.transparent,
                  width: 2,
                ),
              ),
              child: compact
                  ? Row(
                      spacing: 6,
                      children: [
                        icon,
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(0, 4, 6, 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                name,
                                Expanded(child: bar),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      spacing: 8,
                      children: [
                        SizedBox(width: 30, child: icon),
                        SizedBox(width: 260, child: name),
                        Expanded(child: bar),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  /// O registro da missão escolhida. Sobrando altura, aparece o lugar.
  Widget _entry(BuildContext context, {required bool scene}) {
    final p = AppPalette.of(context);
    final quest = quests[_open];
    Widget seal(String text, {bool gold = false}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: gold ? selectedGold : p.surfaceAlt,
        border: Border(
          bottom: BorderSide(
            color: gold ? const Color(0xffb37a00) : p.border,
            width: 2,
          ),
        ),
      ),
      child: Text(text, style: mono(18, gold ? ink : null)),
    );
    final text = Column(
      key: const Key('quest-entry'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            seal(
              quest.active ? 'Em andamento' : 'Concluída',
              gold: quest.active,
            ),
            seal(quest.period),
          ],
        ),
        const SizedBox(height: 10),
        Semantics(
          header: true,
          child: Text(quest.title, style: pixel(24)),
        ),
        const SizedBox(height: 4),
        Text(quest.where, style: mono(19, p.textSecondary)),
        const SizedBox(height: 12),
        for (final point in quest.points)
          CustomPaint(
            painter: _DashPainter(p.border),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(2, 8, 0, 0),
                    child: Transform.rotate(
                      angle: math.pi / 4,
                      child: ColoredBox(
                        color: p.accent,
                        child: const SizedBox.square(dimension: 7),
                      ),
                    ),
                  ),
                  Expanded(child: Text(point, style: body(15.5))),
                ],
              ),
            ),
          ),
        if (quest.tags.isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: p.border, width: 2)),
            ),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final tag in quest.tags) seal(tag)],
            ),
          ),
      ],
    );
    const inner = EdgeInsets.fromLTRB(10, 4, 10, 4);
    if (!scene) return PixelFrame(padding: inner, child: text);
    return PixelFrame(
      padding: inner,
      child: CustomScrollView(
        key: ValueKey(_open),
        primary: false,
        slivers: [
          SliverToBoxAdapter(child: text),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: ExcludeSemantics(
                child: ClipRect(
                  child: CustomPaint(
                    painter: _PlacePainter(quest.building, night(context)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra da missão sobre a grade dos anos; a que segue termina em seta.
class _BarPainter extends CustomPainter {
  const _BarPainter(this.quest, this.selected, this.grid);
  final Quest quest;
  final bool selected;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    final year = size.width / _years;
    for (var y = 0; y < _years; y++) {
      canvas.drawRect(
        Rect.fromLTWH(y * year, 0, 2, size.height),
        paint..color = grid,
      );
    }
    final left = (quest.from - _firstYear) * year + 2;
    final width = math.max(
      6.0,
      (quest.to - quest.from) * year - (quest.active ? 12 : 2),
    );
    final mid = size.height / 2;
    final bar = Rect.fromLTWH(left, mid - 8, width, 16);
    canvas.drawRect(bar, paint..color = const Color(0xff0b0c1c));
    canvas.drawRect(
      bar.deflate(2),
      paint
        ..color = quest.active
            ? selectedGold
            : selected
            ? const Color(0xffaab4ff)
            : const Color(0xff6f79c4),
    );
    canvas.drawRect(
      Rect.fromLTWH(left + 2, mid - 6, width - 4, 3),
      paint..color = const Color(0x47ffffff),
    );
    if (!quest.active) return;
    canvas.drawPath(
      Path()
        ..moveTo(left + width, mid - 10)
        ..lineTo(left + width + 10, mid)
        ..lineTo(left + width, mid + 10)
        ..close(),
      Paint()..color = selectedGold,
    );
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.quest != quest || old.selected != selected || old.grid != grid;
}

/// Linha tracejada no alto de cada item.
class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += 12) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 7, 2), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// O lugar da missão, com os prédios do mapa. Só se couber.
class _PlacePainter extends CustomPainter {
  const _PlacePainter(this.building, this.dark);
  final String building;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height < 120) return;
    final k = math.min(3.0, math.min(size.width / 200, size.height / 76));
    canvas.translate((size.width - 200 * k) / 2, size.height - 76 * k);
    canvas.scale(k);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 200, 76));
    paintQuestPlace(Brush(canvas, night: dark), building);
  }

  @override
  bool shouldRepaint(_PlacePainter old) =>
      old.building != building || old.dark != dark;
}
