import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import '../widgets/project_card.dart';

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({
    super.key,
    required this.projects,
    required this.searchFocus,
  });
  final FocusNode searchFocus;
  final List<ProjectItem> projects;

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  ProjectCategory _selected = ProjectCategory.all;

  String? _current;
  final _search = TextEditingController();

  void _filter(ProjectCategory category) {
    setState(() {
      _selected = category;
      _current = null;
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

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final terms = _normalize(_search.text).trim().split(RegExp(r'\s+'));
    final projects = widget.projects.where((item) {
      if (_selected != ProjectCategory.all && item.category != _selected) {
        return false;
      }
      final text = _normalize(
        [
          item.title,
          item.subtitle,
          item.summary,
          if (item.discipline != null) item.discipline!,
          if (item.status != null) item.status!,
          item.category.label,
          ...item.techStack,
        ].join(' '),
      );
      return terms.every(text.contains);
    }).toList();
    final groups = {
      for (final category in ProjectCategory.values.skip(1))
        category: projects.where((item) => item.category == category).toList(),
    };
    final ordered = groups.values.expand((items) => items);
    final chosen = ordered.where((item) => item.id == _current).firstOrNull;
    final preview = chosen ?? ordered.firstOrNull;
    int count(ProjectCategory category) => category == ProjectCategory.all
        ? widget.projects.length
        : widget.projects.where((item) => item.category == category).length;
    final filters = Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final category in ProjectCategory.values)
          ChoiceChip(
            key: Key('filter-${category.name}'),
            label: Text('${category.label}  ${count(category)}'),
            selected: _selected == category,
            onSelected: (_) => _filter(category),
            showCheckmark: false,
            labelStyle: AppTypography.mono(
              context,
              fontSize: 12,
              color: _selected == category
                  ? palette.background
                  : palette.textSecondary,
            ),
            selectedColor: palette.textPrimary,
            backgroundColor: palette.background,
            side: BorderSide(
              color: _selected == category
                  ? palette.textPrimary
                  : palette.border,
            ),
            shape: const StadiumBorder(),
          ),
      ],
    );
    final search = TextField(
      controller: _search,
      focusNode: widget.searchFocus,
      onChanged: (_) {
        _filter(_selected);
      },
      decoration: InputDecoration(
        filled: true,
        fillColor: palette.surface,
        hintText: 'Pesquisar por nome ou ferramenta',
        hintStyle: const TextStyle(fontSize: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        suffixIcon: _search.text.isEmpty
            ? const Tooltip(
                message: 'Atalho de pesquisa: /',
                child: Center(widthFactor: 1, child: Text('/')),
              )
            : IconButton(
                tooltip: 'Limpar pesquisa',
                icon: const Icon(Icons.close),
                onPressed: () {
                  _search.clear();
                  _filter(_selected);
                  widget.searchFocus.requestFocus();
                },
              ),
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final compact = box.maxWidth < 890;
        final list = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final group in groups.entries)
              if (group.value.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  child: Row(
                    children: [
                      Text(
                        group.key.label,
                        style: AppTypography.mono(
                          context,
                          fontSize: 13,
                          color: palette.textSecondary,
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          indent: 12,
                          endIndent: 12,
                          color: palette.border,
                        ),
                      ),
                      Text(
                        '${group.value.length}',
                        style: AppTypography.mono(
                          context,
                          fontSize: 12,
                          color: palette.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                for (final item in group.value)
                  Padding(
                    key: ValueKey(item.id),
                    padding: const EdgeInsets.only(bottom: 6),
                    child: ProjectCard(
                      project: item,
                      compact: compact,
                      selected: (compact ? chosen : preview) == item,
                      onSelect: () {
                        setState(
                          () => _current = compact && chosen == item
                              ? null
                              : item.id,
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 20),
              ],
          ],
        );
        final heading = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Projetos',
                style: TextStyle(
                  fontSize: compact ? 38 : 54,
                  height: 1.1,
                  letterSpacing: -1.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (!compact)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${widget.projects.length} projetos · passe o mouse para ver cada um',
                  style: TextStyle(color: palette.textSecondary, fontSize: 16),
                ),
              ),
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Divider(height: 1, color: palette.border),
            const SizedBox(height: 22),
            if (compact) ...[
              heading,
              const SizedBox(height: 16),
              search,
            ] else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: heading),
                  SizedBox(width: 350, child: search),
                ],
              ),
            const SizedBox(height: 16),
            filters,
            const SizedBox(height: 28),
            if (preview == null)
              Semantics(
                liveRegion: true,
                child: const Text('Nenhum projeto encontrado.'),
              )
            else if (compact)
              list
            else
              _DesktopProjects(list: list, project: preview),
          ],
        );
      },
    );
  }
}

/// A prévia acompanha a rolagem da página até o fim da lista.
/// Quando for mais alta que a janela, deixa o rodapé dela visível.
class _DesktopProjects extends StatefulWidget {
  const _DesktopProjects({required this.list, required this.project});
  final Widget list;
  final ProjectItem project;
  @override
  State<_DesktopProjects> createState() => _DesktopProjectsState();
}

class _DesktopProjectsState extends State<_DesktopProjects> {
  final _row = GlobalKey();
  final _panel = GlobalKey();
  final _offset = ValueNotifier(0.0);
  ScrollPosition? _scroll;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroll?.removeListener(_pin);
    _scroll = Scrollable.of(context).position..addListener(_pin);
  }

  @override
  void dispose() {
    _scroll?.removeListener(_pin);
    _offset.dispose();
    super.dispose();
  }

  void _pin() {
    if (!mounted) return;
    final row = _row.currentContext?.findRenderObject() as RenderBox?;
    final panel = _panel.currentContext?.findRenderObject() as RenderBox?;
    if (row == null || panel == null || !row.hasSize || !panel.hasSize) return;
    final viewport =
        Scrollable.of(context).context.findRenderObject() as RenderBox;
    final top = row.localToGlobal(Offset.zero, ancestor: viewport).dy;
    final limit = math.min(16.0, viewport.size.height - panel.size.height - 12);
    _offset.value = (limit - top).clamp(
      0.0,
      row.size.height - panel.size.height,
    );
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _pin());
    return Row(
      key: _row,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: widget.list),
        const SizedBox(width: 36),
        Expanded(
          child: ValueListenableBuilder<double>(
            key: _panel,
            valueListenable: _offset,
            builder: (_, y, child) =>
                Transform.translate(offset: Offset(0, y), child: child),
            child: ProjectPreview(
              key: ValueKey(widget.project.id),
              project: widget.project,
            ),
          ),
        ),
      ],
    );
  }
}
