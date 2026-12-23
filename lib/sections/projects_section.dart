import 'package:flutter/material.dart';

import '../data/portfolio_data.dart';
import '../models/portfolio_models.dart';
import '../models/world.dart';
import '../theme/app_theme.dart';
import '../widgets/game_ui.dart';
import '../widgets/project_card.dart';
import '../widgets/skill_icon.dart';
import '../widgets/world_map.dart';

const _tools = [
  'Flutter',
  'React',
  'TypeScript',
  'PostgreSQL',
  'Python',
  'Docker',
  'FastAPI',
  'Ruby on Rails',
];
bool _uses(ProjectItem project, String tool) =>
    project.techStack.any((tech) => tech == tool || tech.startsWith('$tool '));

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key, required this.searchFocus, this.initial});

  /// Projeto pedido no endereço (`?projeto=id`).
  final String? initial;
  final FocusNode searchFocus;
  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  final _search = TextEditingController();
  final _map = GlobalKey();
  final _preview = GlobalKey();
  String? _tool;
  late String _selected = places.containsKey(widget.initial)
      ? widget.initial!
      : 'cinetela';
  late final _visited = <String>{if (_selected == widget.initial) _selected};
  ProjectCategory _category = ProjectCategory.all;
  bool _expanded = true;
  bool _mobileMap = false;
  final _ordered = [
    for (final id in places.keys)
      PortfolioData.projects.firstWhere((p) => p.id == id),
  ];

  @override
  void initState() {
    super.initState();
    if (_selected != widget.initial) return;
    _mobileMap = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _map.currentContext != null) {
        reveal(_map.currentContext!, alignment: .1);
      }
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp('[áàâã]'), 'a')
      .replaceAll(RegExp('[éê]'), 'e')
      .replaceAll('í', 'i')
      .replaceAll(RegExp('[óôõ]'), 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ç', 'c');

  List<ProjectItem> get _matches {
    final terms = _normalize(_search.text.trim()).split(RegExp(r'\s+'));
    return _ordered.where((p) {
      if (_category != ProjectCategory.all && p.category != _category) {
        return false;
      }
      if (_tool != null && !_uses(p, _tool!)) return false;
      final text = _normalize(
        [
          p.title,
          p.summary,
          p.subtitle,
          p.discipline ?? '',
          p.status ?? '',
          p.category.label,
          ...p.techStack,
        ].join(' '),
      );
      return terms.every(text.contains);
    }).toList();
  }

  void _filter(VoidCallback change) {
    setState(() {
      change();
      final matches = _matches;
      if (matches.isNotEmpty && !matches.any((p) => p.id == _selected)) {
        _selected = matches.first.id;
      }
      _expanded = true;
    });
  }

  void _select(String id, {bool details = false}) {
    final inList = MediaQuery.sizeOf(context).width < 960 && !_mobileMap;
    final again = id == _selected;
    setState(() {
      _expanded = !inList || !again || !_expanded;
      _selected = id;
      _visited.add(id);
    });
    if (!_expanded) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = (details || inList || again) ? _preview : _map;
      if (target.currentContext != null) {
        reveal(target.currentContext!, alignment: target == _map ? 0.25 : 0.1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final mobile = MediaQuery.sizeOf(context).width < 960;
    final matches = _matches;
    final selected = _ordered.firstWhere((item) => item.id == _selected);
    final map = WorldMap(
      key: _map,
      selected: _selected,
      matches: matches.map((p) => p.id).toSet(),
      onSelect: _select,
    );
    final preview = ProjectPreview(
      key: _preview,
      project: selected,
      options: matches,
      select: (id) => _select(id, details: true),
    );
    final search = TextField(
      controller: _search,
      focusNode: widget.searchFocus,
      onChanged: (_) => _filter(() {}),
      style: body(20, p.textPrimary),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: p.surface,
        hintText: mobile ? 'Pesquisar' : 'Pesquisar por nome ou ferramenta',
        hintStyle: body(19, p.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: p.border, width: 2),
        ),
        prefixIcon: const Icon(Icons.search, size: 20),
        suffixIcon: _search.text.isEmpty
            ? const Tooltip(
                message: 'Atalho de pesquisa: /',
                child: Center(widthFactor: 1, child: Text('/')),
              )
            : IconButton(
                tooltip: 'Limpar pesquisa',
                icon: const Icon(Icons.close),
                onPressed: () => _filter(_search.clear),
              ),
      ),
    );
    final category = DropdownButtonHideUnderline(
      child: DropdownButton<ProjectCategory>(
        value: _category,
        dropdownColor: p.surface,
        style: pixel(16, p.textPrimary),
        isExpanded: true,
        items: [
          for (final c in ProjectCategory.values)
            DropdownMenuItem(value: c, child: Text(c.label)),
        ],
        onChanged: (c) => _filter(() => _category = c!),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TitleBlock(
          'Mapa do mundo',
          mobile
              ? 'Toque num lugar para entrar. Escolha um item para ver onde foi usado.'
              : 'Cada construção é um projeto. Clique e o personagem vai até lá. Escolha um item para ver onde ele foi usado.',
        ),
        LayoutBuilder(
          builder: (context, box) {
            final cols = box.maxWidth >= 880
                ? 8
                : box.maxWidth < 280
                ? 2
                : 4;
            const gap = 10.0;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final tool in _tools)
                  SizedBox(
                    width: (box.maxWidth - gap * (cols - 1)) / cols,
                    child: _ToolSlot(
                      tool: tool,
                      count: _ordered.where((item) => _uses(item, tool)).length,
                      selected: _tool == tool,
                      compact: mobile,
                      onTap: () =>
                          _filter(() => _tool = tool == _tool ? null : tool),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        Row(
          spacing: 10,
          children: [
            Expanded(child: search),
            SizedBox(width: mobile ? 108 : 160, child: category),
          ],
        ),
        const SizedBox(height: 16),
        if (mobile && matches.isNotEmpty) ...[
          GameButton(_mobileMap ? 'Ver lista' : 'Explorar mapa', () {
            setState(() {
              _mobileMap = !_mobileMap;
              _expanded = true;
            });
          }, compact: true),
          const SizedBox(height: 16),
        ],
        if (matches.isEmpty)
          Panel(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              spacing: 20,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Nenhum projeto encontrado.'),
                GameButton(
                  'Limpar filtros',
                  () => _filter(() {
                    _search.clear();
                    _tool = null;
                    _category = ProjectCategory.all;
                  }),
                  compact: true,
                ),
              ],
            ),
          )
        else if (!mobile || _mobileMap) ...[
          if (mobile) ...[
            InteractiveViewer(maxScale: 4, child: map),
            Row(
              children: [
                for (final step in [-1, 1]) ...[
                  if (step == 1)
                    Expanded(
                      child: Text(
                        selected.title,
                        style: pixel(17),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  IconButton(
                    tooltip: step < 0 ? 'Projeto anterior' : 'Próximo projeto',
                    onPressed: matches.length < 2
                        ? null
                        : () => _select(
                            matches[(matches.indexOf(selected) + step) %
                                    matches.length]
                                .id,
                          ),
                    icon: Icon(
                      step < 0 ? Icons.chevron_left : Icons.chevron_right,
                    ),
                  ),
                ],
              ],
            ),
          ] else
            map,
          const SizedBox(height: 12),
          _Explored(_visited),
          const SizedBox(height: 12),
          preview,
        ] else ...[
          for (final region in regions.entries)
            if (matches.any((item) => item.category == region.key))
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 88,
                        alignment: Alignment.bottomLeft,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage(
                              'assets/rpg/world-${night(context) ? "night" : "day"}.png',
                            ),
                            filterQuality: FilterQuality.none,
                            fit: BoxFit.none,
                            scale: .25,
                            alignment: switch (region.key) {
                              ProjectCategory.fullStack => const Alignment(
                                -.8,
                                -.82,
                              ),
                              ProjectCategory.mobile => const Alignment(
                                .8,
                                -.44,
                              ),
                              ProjectCategory.dataSql => const Alignment(
                                -.95,
                                .96,
                              ),
                              _ => const Alignment(.98, .25),
                            },
                          ),
                        ),
                        child: Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(5),
                          child: Text(region.value, style: pixel(18, ink)),
                        ),
                      ),
                      for (final item in matches.where(
                        (p) => p.category == region.key,
                      )) ...[
                        Material(
                          color: _selected == item.id && _expanded
                              ? selectedGold
                              : Colors.transparent,
                          child: InkWell(
                            key: Key('project-${item.id}'),
                            onTap: () => _select(item.id),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                spacing: 12,
                                children: [
                                  sprite(item.id, 46),
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: pixel(
                                        17,
                                        _selected == item.id && _expanded
                                            ? ink
                                            : p.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    _selected == item.id && _expanded
                                        ? Icons.expand_less
                                        : Icons.expand_more,
                                    color: _selected == item.id && _expanded
                                        ? ink
                                        : p.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (_selected == item.id && _expanded) preview,
                      ],
                    ],
                  ),
                ),
              ),
        ],
      ],
    );
  }
}

/// Conquistas opcionais da visita: lugares abertos e regiões completas.
class _Explored extends StatelessWidget {
  const _Explored(this.visited);
  final Set<String> visited;
  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final complete = [
      for (final region in regions.entries)
        if (PortfolioData.projects
            .where((e) => e.category == region.key)
            .every((e) => visited.contains(e.id)))
          region.value,
    ];
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 16,
      runSpacing: 4,
      children: [
        Text(
          'Lugares visitados: ${visited.length} de ${places.length}',
          style: body(20, p.textSecondary),
        ),
        for (final region in complete)
          Text('Conquista: $region completa', style: body(20, p.textPrimary)),
        if (visited.contains('sistema-solar'))
          Text('Conquista: topo da torre', style: body(20, p.textPrimary)),
      ],
    );
  }
}

class _ToolSlot extends StatelessWidget {
  const _ToolSlot({
    required this.tool,
    required this.count,
    required this.selected,
    required this.compact,
    required this.onTap,
  });
  final String tool;
  final int count;
  final bool selected, compact;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final color = selected ? ink : p.textPrimary;
    return Semantics(
      selected: selected,
      button: true,
      child: Panel(
        color: selected ? selectedGold : p.surface,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: Key('tool-$tool'),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: compact ? 8 : 12,
                horizontal: 3,
              ),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: p.background,
                      border: Border.all(color: p.border, width: 3),
                    ),
                    padding: EdgeInsets.all(compact ? 4 : 7),
                    child: SkillIcon(
                      tool,
                      size: compact ? 32 : 40,
                      color: night(context)
                          ? switch (tool) {
                              'Flutter' => const Color(0xff5cc7ff),
                              'React' => const Color(0xff6ce4fd),
                              'TypeScript' => const Color(0xff73aeff),
                              'PostgreSQL' => const Color(0xff9ac2ea),
                              'Python' => const Color(0xffffd962),
                              'Docker' => const Color(0xff4ebfff),
                              'FastAPI' => const Color(0xff47e5c9),
                              _ => const Color(0xffff8484),
                            }
                          : const Color(0xff164971),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: compact ? 29 : 21,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          compact && tool == 'Ruby on Rails'
                              ? 'Ruby on\nRails'
                              : tool,
                          textAlign: TextAlign.center,
                          style: pixel(compact ? 13 : 16, color),
                        ),
                      ),
                    ),
                  ),
                  Text('($count)', style: body(20, color)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
