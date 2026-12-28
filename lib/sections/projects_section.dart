import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../city/city_map.dart';
import '../data/portfolio_data.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import '../widgets/city_view.dart';
import '../widgets/demo_dialog.dart';
import '../widgets/game_ui.dart';
import '../widgets/project_gallery.dart';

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

/// Endereço que abre o portfólio já neste projeto.
String projectLink(String id) =>
    'https://jcsvg.github.io/portfolio-dev/?projeto=$id';

final _byId = {for (final p in PortfolioData.projects) p.id: p};

/// Porto Ipê: o mapa, a descrição do lugar e a lista de todos os projetos.
class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key, this.initial});

  /// Projeto pedido no endereço (`?projeto=id`).
  final String? initial;
  @override
  State<ProjectsSection> createState() => ProjectsSectionState();
}

class ProjectsSectionState extends State<ProjectsSection> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _map = GlobalKey();
  final _city = GlobalKey<CityViewState>();
  late String _shown = places.containsKey(widget.initial)
      ? widget.initial!
      : places.keys.first;
  late final _visited = <String>{if (_shown == widget.initial) _shown};
  ProjectCategory _category = ProjectCategory.all;
  String? _tool;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    if (_shown != widget.initial) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _map.currentContext != null) {
        reveal(_map.currentContext!, alignment: .01);
      }
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  bool get searching => _searchFocus.hasFocus;

  /// Atalho `/`: abre a lista e leva o foco para a pesquisa.
  void openSearch() {
    setState(() => _open = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _searchFocus.requestFocus();
      final context = _searchFocus.context;
      if (context != null) reveal(context, alignment: .18);
    });
  }

  /// Seta do teclado. Só vale com boa parte do mapa na tela.
  bool move(int dc, int dl) {
    final box = _city.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return false;
    final top = box.localToGlobal(Offset.zero).dy;
    final height = MediaQuery.sizeOf(context).height;
    final visible = math.min(top + box.size.height, height) - math.max(top, 0);
    if (visible < math.min(box.size.height, height) / 2) return false;
    return _city.currentState!.step(dc, dl);
  }

  /// Escolha de um projeto: o mapa sobe para o topo da tela, a descrição fica
  /// à vista e o personagem vai até a porta.
  void _pick(String id) {
    final box = _map.currentContext?.findRenderObject() as RenderBox?;
    if (box != null) {
      final top = box.localToGlobal(Offset.zero).dy;
      if (top < -6 || top > MediaQuery.sizeOf(context).height * .15) {
        reveal(_map.currentContext!, alignment: .01);
      }
    }
    _city.currentState!.goTo(id);
  }

  void _arrive(String id) => setState(() {
    _shown = id;
    _visited.add(id);
  });

  String _normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp('[áàâã]'), 'a')
      .replaceAll(RegExp('[éê]'), 'e')
      .replaceAll('í', 'i')
      .replaceAll(RegExp('[óôõ]'), 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ç', 'c');

  /// Projetos que passam pela pesquisa e pelos filtros, na ordem do mapa.
  List<String> get _matches {
    final terms = _normalize(_search.text.trim()).split(RegExp(r'\s+'));
    return places.keys.where((id) {
      final p = _byId[id]!;
      if (_category != ProjectCategory.all && p.category != _category) {
        return false;
      }
      if (_tool != null && !_uses(p, _tool!)) return false;
      final text = _normalize(
        [
          places[id]!.name,
          p.title,
          p.impact,
          ...p.points,
          p.discipline ?? '',
          p.status,
          p.category.label,
          ...p.techStack,
        ].join(' '),
      );
      return terms.every(text.contains);
    }).toList();
  }

  void _clear() => setState(() {
    _search.clear();
    _tool = null;
    _category = ProjectCategory.all;
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final matches = _matches;
    // Anterior e próximo seguem o filtro quando o lugar atual está nele.
    final around = matches.contains(_shown) && matches.length > 1
        ? matches
        : places.keys.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            children: [
              Semantics(
                header: true,
                child: Text('Porto Ipê', style: pixel(30)),
              ),
              Text(
                'Cada construção é um projeto. Toque numa e eu vou até lá.',
                style: mono(19, p.textSecondary),
              ),
            ],
          ),
        ),
        KeyedSubtree(
          key: _map,
          child: CityView(
            key: _city,
            start: _shown,
            onPick: _pick,
            onArrive: _arrive,
          ),
        ),
        const SizedBox(height: 16),
        ProjectDetails(
          project: _byId[_shown]!,
          previous: around[(around.indexOf(_shown) - 1) % around.length],
          next: around[(around.indexOf(_shown) + 1) % around.length],
          select: _pick,
        ),
        const SizedBox(height: 24),
        _index(context, matches),
      ],
    );
  }

  Widget _index(BuildContext context, List<String> matches) {
    final p = AppPalette.of(context);
    Widget chip(String label, bool selected, VoidCallback onTap, Key key) =>
        Semantics(
          selected: selected,
          button: true,
          child: InkWell(
            key: key,
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? p.accent : null,
                border: Border.all(
                  color: selected ? p.accent : p.border,
                  width: 2,
                ),
              ),
              child: Text(
                label,
                style: mono(18, selected ? p.onAccent : p.textPrimary),
              ),
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 18,
          children: [
            Semantics(
              button: true,
              expanded: _open,
              child: InkWell(
                key: const Key('project-index'),
                onTap: () => setState(() => _open = !_open),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      Icon(
                        _open ? Icons.arrow_drop_down : Icons.arrow_right,
                        size: 24,
                      ),
                      Text(
                        'Todos os ${places.length} projetos',
                        style: pixel(18, null),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Text(
              'Lugares visitados: ${_visited.length} de ${places.length}',
              style: mono(18, p.textSecondary),
            ),
          ],
        ),
        if (_open) ...[
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: TextField(
              controller: _search,
              focusNode: _searchFocus,
              onChanged: (_) => setState(() {}),
              style: body(15, p.textPrimary),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Pesquisar por nome ou ferramenta (atalho /)',
                hintStyle: body(15, p.textSecondary),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: p.border, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: p.accent, width: 2),
                ),
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar pesquisa',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(_search.clear),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in ProjectCategory.values)
                chip(
                  c.label,
                  _category == c,
                  () => setState(() => _category = c),
                  Key('category-${c.name}'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tool in _tools)
                chip(
                  '$tool (${_byId.values.where((e) => _uses(e, tool)).length})',
                  _tool == tool,
                  () => setState(() => _tool = tool == _tool ? null : tool),
                  Key('tool-$tool'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (matches.isEmpty)
            Wrap(
              spacing: 20,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Nenhum projeto encontrado.', style: body(16)),
                GameLink('Limpar filtros', _clear),
              ],
            )
          else
            LayoutBuilder(
              builder: (context, box) {
                final cols = math.max(2, (box.maxWidth / 178).floor());
                final width = (box.maxWidth - 24 * (cols - 1)) / cols;
                return Wrap(
                  spacing: 24,
                  runSpacing: 16,
                  children: [
                    for (final district in District.values)
                      if (matches.any((id) => places[id]!.district == district))
                        SizedBox(
                          width: width,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                district.label,
                                style: mono(18, p.textSecondary),
                              ),
                              for (final id in matches)
                                if (places[id]!.district == district)
                                  Semantics(
                                    selected: id == _shown,
                                    button: true,
                                    child: InkWell(
                                      key: Key('project-$id'),
                                      onTap: () => _pick(id),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 5,
                                        ),
                                        child: Text(
                                          places[id]!.name,
                                          style: pixel(
                                            16,
                                            id == _shown
                                                ? p.accent
                                                : p.textPrimary,
                                            id == _shown ? 500 : 400,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                            ],
                          ),
                        ),
                  ],
                );
              },
            ),
        ],
      ],
    );
  }
}

/// Descrição do lugar em que o personagem chegou.
class ProjectDetails extends StatelessWidget {
  const ProjectDetails({
    super.key,
    required this.project,
    required this.previous,
    required this.next,
    required this.select,
  });
  final ProjectItem project;
  final String previous, next;
  final ValueChanged<String> select;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final compact = MediaQuery.sizeOf(context).width < 860;
    void open(String url) => launchUrl(Uri.parse(url));
    final live = project.liveUrl, repo = project.repoUrl;
    final extra = project.extraRepo;
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          [
            places[project.id]!.district.label,
            project.status,
            if (project.discipline != null)
              'Projeto de ${project.discipline}, UEL',
          ].join(' · '),
          style: mono(18, p.textSecondary),
        ),
        Semantics(
          header: true,
          child: Text(project.title, style: pixel(compact ? 23 : 28)),
        ),
        const SizedBox(height: 4),
        Text(project.impact, style: pixel(compact ? 17 : 18, p.accent)),
        const SizedBox(height: 6),
        Semantics(
          label: 'Tecnologias',
          child: Wrap(
            spacing: 18,
            children: [
              for (final tech in project.techStack)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 7,
                  children: [
                    ColoredBox(
                      color: p.accent,
                      child: const SizedBox.square(dimension: 6),
                    ),
                    Text(tech, style: mono(19)),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        for (final point in project.points)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(2, 8, 10, 0),
                  child: ColoredBox(
                    color: p.accent,
                    child: const SizedBox.square(dimension: 5),
                  ),
                ),
                Expanded(child: Text(point, style: body(15))),
              ],
            ),
          ),
        const SizedBox(height: 6),
        Text('Na demo: ${project.demoNote}', style: body(14, p.textSecondary)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 18,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (live != null) ...[
              GameButton('Abrir demo', () => open(live)),
              GameLink('Testar aqui', () => showDemo(context, project)),
              if (repo != null) GameLink(project.repoLabel, () => open(repo)),
            ] else if (repo != null)
              GameButton(project.repoLabel, () => open(repo)),
            if (extra != null)
              GameButton(extra.label, () => open(extra.url), light: true),
            GameLink('Copiar link', () {
              Clipboard.setData(ClipboardData(text: projectLink(project.id)));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Link do projeto copiado.')),
              );
            }),
          ],
        ),
      ],
    );
    Widget neighbor(String id, {required bool back}) => InkWell(
      key: Key(back ? 'previous-project' : 'next-project'),
      onTap: () => select(id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (back) Icon(Icons.arrow_left, size: 22, color: p.textSecondary),
            Text(places[id]!.name, style: pixel(15, p.textSecondary)),
            if (!back)
              Icon(Icons.arrow_right, size: 22, color: p.textSecondary),
          ],
        ),
      ),
    );
    final figure = Column(
      children: [
        ProjectGallery(key: ValueKey(project.id), photos: project.gallery),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            neighbor(previous, back: true),
            neighbor(next, back: false),
          ],
        ),
      ],
    );
    if (compact) return Column(spacing: 18, children: [info, figure]);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 330),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 36,
        children: [
          Expanded(child: info),
          SizedBox(width: 420, child: figure),
        ],
      ),
    );
  }
}
