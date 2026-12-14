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

  final _grid = ScrollController(keepScrollOffset: false);

  void _resetGrid() {
    if (_grid.hasClients) _grid.jumpTo(0);
  }

  final _search = TextEditingController();

  @override
  void dispose() {
    _grid.dispose();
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
          item.summary,
          if (item.discipline != null) item.discipline!,
          if (item.status != null) item.status!,
          item.category.label,
          ...item.techStack,
        ].join(' '),
      );
      return terms.every(text.contains);
    }).toList();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final filters = Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final category in ProjectCategory.values)
          ChoiceChip(
            key: Key('filter-${category.name}'),
            label: Text(category.label),
            selected: _selected == category,
            onSelected: (_) {
              _resetGrid();
              setState(() => _selected = category);
            },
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
    final heading = Semantics(
      header: true,
      child: Text(
        'Projetos',
        style: Theme.of(context).textTheme.headlineLarge
            ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -1.6),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 840
            ? 3
            : constraints.maxWidth >= 500
            ? 2
            : 1;
        // Reserve a lateral da barra sem cobrir os cartões da última coluna.
        final scrollable = projects.length > columns * 3;
        final gutter = scrollable ? 16.0 : 0.0;
        final cardWidth =
            (constraints.maxWidth - gutter - 20 * (columns - 1)) / columns;
        final cards = Wrap(
          spacing: 20,
          runSpacing: 20,
          children: [
            for (final item in projects)
              SizedBox(
                key: ValueKey(item.id),
                width: cardWidth,
                child: ProjectCard(project: item),
              ),
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Divider(height: 1, color: palette.border),
            const SizedBox(height: 22),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 22,
              runSpacing: 12,
              children: [heading, filters],
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _search,
              focusNode: widget.searchFocus,
              onChanged: (_) {
                _resetGrid();
                setState(() {});
              },
              decoration: InputDecoration(
                labelText: 'Pesquisar projetos',
                hintText: 'Nome, descrição ou ferramenta',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: _search.text.isEmpty
                    ? const Tooltip(
                        message: 'Atalho de pesquisa: /',
                        child: Center(widthFactor: 1, child: Text('/')),
                      )
                    : IconButton(
                        tooltip: 'Limpar pesquisa',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _resetGrid();
                          setState(_search.clear);
                          widget.searchFocus.requestFocus();
                        },
                      ),
              ),
            ),
            const SizedBox(height: 18),
            if (projects.isEmpty)
              Semantics(
                liveRegion: true,
                child: const Text('Nenhum projeto encontrado.'),
              )
            else
              TweenAnimationBuilder<double>(
                key: ValueKey(_selected),
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 280),
                tween: Tween(begin: reduceMotion ? 1.0 : 0.0, end: 1.0),
                curve: Curves.easeOutCubic,
                builder: (context, progress, child) => Opacity(
                  opacity: progress,
                  child: Transform.translate(
                    offset: Offset(0, 12 * (1 - progress)),
                    child: child,
                  ),
                ),
                child: !scrollable
                    ? cards
                    : SizedBox(
                        key: const Key('projects-viewport'),
                        height: 3 * cardWidth + 40,
                        child: ScrollConfiguration(
                          behavior: ScrollConfiguration.of(context)
                              .copyWith(scrollbars: false),
                          child: Scrollbar(
                            controller: _grid,
                            thumbVisibility: true,
                            trackVisibility: true,
                            interactive: true,
                            thickness: 8,
                            child: SingleChildScrollView(
                              controller: _grid,
                              primary: false,
                              padding: EdgeInsets.only(right: gutter),
                              child: cards,
                            ),
                          ),
                        ),
                      ),
              ),
          ],
        );
      },
    );
  }
}
