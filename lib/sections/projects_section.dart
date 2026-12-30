import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../city/city_controller.dart';
import '../city/city_map.dart';
import '../data/portfolio_data.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import '../widgets/city_view.dart';
import '../widgets/demo_dialog.dart';
import '../widgets/game_ui.dart';
import '../widgets/project_gallery.dart';

final projectsById = {for (final p in PortfolioData.projects) p.id: p};

/// Porto Ipê: a cidade e o painel do lugar escolhido. No computador o painel
/// fica ao lado, em tela média embaixo, e no celular vira uma gaveta presa à
/// janela (desenhada pela página).
class ProjectsSection extends StatelessWidget {
  const ProjectsSection({
    super.key,
    required this.controller,
    required this.board,
    required this.chips,
    required this.onPick,
    required this.onPickFromPanel,
    required this.onDistrict,
  });
  final CityController controller;

  /// Chaves que a página usa para rolar até o mapa e até os bairros.
  final GlobalKey<CityBoardState> board;
  final GlobalKey chips;
  final ValueChanged<String> onPick, onPickFromPanel;
  final ValueChanged<District> onDistrict;

  static const panelWidth = 374.0;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final compact = screen.width < 860;
    final side = screen.width > 1100;
    final title = Padding(
      padding: const EdgeInsets.only(top: 6),
      child: TitleBlock(
        'Porto Ipê',
        side
            ? 'Cada prédio é um projeto. Clique num e eu ando até a porta. '
                  'Setas também andam.'
            : null,
        center: true,
      ),
    );
    Widget city(CityPlan plan, double scale, {Widget? hint}) {
      controller.usePlan(plan);
      return Semantics(
        explicitChildNodes: true,
        label: 'Mapa de Porto Ipê. Cada prédio é um projeto.',
        child: CityBoard(
          key: board,
          controller: controller,
          scale: scale,
          onPick: onPick,
          hint: hint,
        ),
      );
    }

    final hint = ListenableBuilder(
      listenable: controller,
      builder: (context, _) => controller.showHint && controller.current == null
          ? HintBox(controller: controller)
          : const SizedBox.shrink(),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (compact) {
          final s = fitScale(narrowPlan, width - 12, double.infinity);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                title,
                DistrictChips(key: chips, onTap: onDistrict),
                Center(child: city(narrowPlan, s)),
                // Folga para a última fileira subir acima da gaveta.
                const SizedBox(height: 150),
              ],
            ),
          );
        }
        if (!side) {
          final s = fitScale(widePlan, width - 20, widePlan.height * 2);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                title,
                Center(child: city(widePlan, s, hint: hint)),
                ProjectPanel(
                  controller: controller,
                  mode: PanelMode.below,
                  onPick: onPickFromPanel,
                ),
              ],
            ),
          );
        }
        final height = math.max(656.0, screen.height - 52);
        final area = width - 32 - panelWidth;
        final s = fitScale(widePlan, area, height - 8);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              title,
              SizedBox(
                key: const Key('map-area'),
                height: height,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Center(child: city(widePlan, s, hint: hint)),
                    SizedBox(
                      width: panelWidth,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ProjectPanel(
                          controller: controller,
                          mode: PanelMode.side,
                          onPick: onPickFromPanel,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Botões dos bairros no celular.
class DistrictChips extends StatelessWidget {
  const DistrictChips({super.key, required this.onTap, this.prefix = 'chip'});
  final ValueChanged<District> onTap;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return ColoredBox(
      color: p.background,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(bottom: 8, top: 2),
        child: Row(
          spacing: 6,
          children: [
            for (final d in District.values)
              Material(
                color: p.surface,
                child: InkWell(
                  key: Key('$prefix-${d.name}'),
                  onTap: () => onTap(d),
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      spacing: 6,
                      children: [
                        ColoredBox(
                          color: Color(d.color),
                          child: const SizedBox.square(dimension: 9),
                        ),
                        Text(d.label, style: pixel(14)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Instrução da primeira visita.
class HintBox extends StatelessWidget {
  const HintBox({super.key, required this.controller});
  final CityController controller;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final platform = Theme.of(context).platform;
    final touch =
        width < 860 ||
        platform == TargetPlatform.android ||
        platform == TargetPlatform.iOS;
    final where = width < 860
        ? 'aqui embaixo'
        : width > 1100
        ? 'ao lado'
        : 'logo abaixo';
    return Container(
      key: const Key('hint'),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: ink, width: 3),
        boxShadow: const [
          BoxShadow(color: Color(0x59000000), offset: Offset(0, 5)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Flexible(
            child: Text(
              '${touch ? 'Toque' : 'Clique'} num prédio. Eu vou andando até '
              'a porta e a descrição abre $where.',
              style: body(width < 860 ? 14 : 15, ink),
            ),
          ),
          Material(
            color: ink,
            child: InkWell(
              key: const Key('hint-ok'),
              onTap: controller.dismissHint,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Text('Entendi', style: pixel(15, Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// [side] ocupa a altura e rola por dentro; [below] cresce com o texto;
/// [drawer] é a gaveta do celular, resumida até ser aberta.
enum PanelMode { side, below, drawer }

class ProjectPanel extends StatelessWidget {
  const ProjectPanel({
    super.key,
    required this.controller,
    required this.mode,
    required this.onPick,
  });
  final CityController controller;
  final PanelMode mode;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final p = AppPalette.of(context);
    final drawer = mode == PanelMode.drawer;
    final open = !drawer || controller.drawerOpen;
    final current = controller.current;
    final tab = controller.tab;
    final showPlace = !open || tab == PanelTab.place;
    final walking =
        current != null &&
        controller.destination == current &&
        controller.walking;

    Widget tabButton(PanelTab value, String label, Key key) => Expanded(
      child: Semantics(
        selected: tab == value,
        button: true,
        child: InkWell(
          key: key,
          onTap: () => controller.showTab(value),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: tab == value ? p.accent : p.border,
                  width: 3,
                ),
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: pixel(15, tab == value ? p.textPrimary : p.textSecondary),
            ),
          ),
        ),
      ),
    );

    final Widget? content = !showPlace
        ? _ProjectList(current: current, onPick: onPick)
        : current != null
        ? ProjectDetails(
            key: ValueKey(current),
            project: projectsById[current]!,
            controller: controller,
            walking: walking,
            summary: !open,
          )
        : open
        ? const _Empty()
        : null;

    Widget? neighbors;
    if (open && showPlace && current != null) {
      final ids = places.keys.toList();
      final i = ids.indexOf(current);
      Widget neighbor(String id, {required bool back}) => InkWell(
        key: Key(back ? 'previous-project' : 'next-project'),
        onTap: () => onPick(id),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (back) Icon(Icons.arrow_left, size: 20, color: p.textSecondary),
              Text(places[id]!.name, style: pixel(14, p.textSecondary)),
              if (!back)
                Icon(Icons.arrow_right, size: 20, color: p.textSecondary),
            ],
          ),
        ),
      );
      neighbors = Container(
        padding: const EdgeInsets.only(top: 4),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: p.border, width: 2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            neighbor(ids[(i - 1) % ids.length], back: true),
            neighbor(ids[(i + 1) % ids.length], back: false),
          ],
        ),
      );
    }

    Widget? scroll;
    if (content != null) {
      if (!open) {
        // Gaveta fechada: só o resumo, sem rolar.
        scroll = ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 134),
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: content,
          ),
        );
      } else if (mode == PanelMode.below) {
        scroll = content;
      } else {
        scroll = SingleChildScrollView(
          // Trocar de projeto ou de aba volta ao alto.
          key: ValueKey((tab, current)),
          primary: false,
          padding: const EdgeInsets.only(right: 6, bottom: 4),
          child: content,
        );
      }
    }

    return PixelFrame(
      key: Key('panel-${mode.name}'),
      child: Column(
        mainAxisSize: mode == PanelMode.side
            ? MainAxisSize.max
            : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (drawer)
            InkWell(
              key: const Key('drawer-toggle'),
              onTap: () => controller.openDrawer(!controller.drawerOpen),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  open
                      ? 'Fechar ▼'
                      : current != null
                      ? 'Ver mais ▲'
                      : 'Ver os ${places.length} projetos ▲',
                  textAlign: TextAlign.center,
                  style: pixel(14, p.textSecondary),
                ),
              ),
            ),
          if (open)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                spacing: 4,
                children: [
                  tabButton(PanelTab.place, 'Lugar', const Key('tab-place')),
                  tabButton(
                    PanelTab.list,
                    'Todos os ${places.length}',
                    const Key('tab-list'),
                  ),
                ],
              ),
            ),
          if (scroll != null)
            if (mode == PanelMode.side)
              Expanded(child: scroll)
            else if (drawer && open)
              Flexible(child: scroll)
            else
              scroll,
          ?neighbors,
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text('Nenhum lugar escolhido', style: pixel(21)),
        Text(
          'Clique num prédio do mapa, ou abra "Todos os ${places.length}" e '
          'escolha pelo nome.',
          style: body(13, p.textSecondary),
        ),
      ],
    );
  }
}

/// Os 17 nomes, por bairro.
class _ProjectList extends StatelessWidget {
  const _ProjectList({required this.current, required this.onPick});
  final String? current;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    Widget item(String id, District district) {
      final selected = id == current;
      return Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? selectedGold : p.surfaceAlt,
          child: InkWell(
            key: Key('project-$id'),
            onTap: () => onPick(id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: Color(district.color), width: 4),
                ),
              ),
              child: Text(
                places[id]!.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: pixel(13, selected ? ink : p.textPrimary),
              ),
            ),
          ),
        ),
      );
    }

    Widget group(District district) {
      final ids = [
        for (final MapEntry(:key, :value) in places.entries)
          if (value.district == district) key,
      ];
      return Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                ColoredBox(
                  color: Color(district.color),
                  child: const SizedBox.square(dimension: 10),
                ),
                Text(district.label, style: pixel(14)),
                Text(district.theme, style: mono(16, p.textSecondary)),
              ],
            ),
            for (var i = 0; i < ids.length; i += 2)
              Row(
                spacing: 4,
                children: [
                  Expanded(child: item(ids[i], district)),
                  Expanded(
                    child: i + 1 < ids.length
                        ? item(ids[i + 1], district)
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Onde você quer ir?', style: pixel(21)),
        const SizedBox(height: 2),
        Text(
          'Escolha um nome e o personagem vai até o prédio.',
          style: body(14, p.textSecondary).copyWith(height: 1.4),
        ),
        const SizedBox(height: 8),
        for (final district in District.values) group(district),
      ],
    );
  }
}

/// O projeto aberto: capturas, botões e o que ele faz.
class ProjectDetails extends StatelessWidget {
  const ProjectDetails({
    super.key,
    required this.project,
    required this.controller,
    required this.walking,
    this.summary = false,
  });
  final ProjectItem project;
  final CityController controller;
  final bool walking;

  /// Só nome, caminho e botões (gaveta fechada).
  final bool summary;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final compact = MediaQuery.sizeOf(context).width < 860;
    final district = places[project.id]!.district;
    void open(String url) => launchUrl(Uri.parse(url));
    final live = project.liveUrl, repo = project.repoUrl;
    final extra = project.extraRepo;
    final actions = [
      if (live != null) GameButton('Abrir demo', () => open(live), small: true),
      if (repo != null)
        GameButton(
          project.repoLabel,
          () => open(repo),
          light: live != null,
          small: true,
        ),
      if (extra != null)
        GameButton(
          extra.label,
          () => open(extra.url),
          light: true,
          small: true,
        ),
      if (live != null)
        GameButton(
          'Testar aqui',
          () => showDemo(context, project),
          light: true,
          small: true,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          children: [
            ColoredBox(
              color: Color(district.color),
              child: const SizedBox.square(dimension: 10),
            ),
            Text(district.label, style: mono(17)),
            Text(project.status, style: mono(17, p.textSecondary)),
            if (project.discipline != null)
              Text(
                'Projeto de ${project.discipline}, UEL',
                style: mono(17, p.textSecondary),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 3, bottom: 6),
          child: Semantics(
            header: true,
            child: Text(project.title, style: pixel(compact ? 19 : 21)),
          ),
        ),
        if (walking) _Walking(controller),
        if (!summary)
          ProjectGallery(
            key: ValueKey(project.id),
            photos: project.gallery,
            height: compact ? 200 : 214,
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _Actions(actions),
        ),
        if (!summary) ...[
          Text(
            project.impact,
            style: body(
              15,
              p.accent,
            ).copyWith(fontWeight: FontWeight.w600, height: 1.4),
          ),
          const SizedBox(height: 8),
          Semantics(
            label: 'Tecnologias',
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final tech in project.techStack)
                  Container(
                    padding: const EdgeInsets.fromLTRB(6, 3, 6, 1),
                    decoration: BoxDecoration(
                      color: p.surfaceAlt,
                      border: Border(
                        bottom: BorderSide(color: p.border, width: 2),
                      ),
                    ),
                    child: Text(tech, style: mono(17)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final point in project.points)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(1, 7, 8, 0),
                    child: ColoredBox(
                      color: p.accent,
                      child: const SizedBox.square(dimension: 5),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      point,
                      style: body(13.5).copyWith(height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: p.border, width: 2)),
            ),
            child: Text(
              'Na demo: ${project.demoNote}',
              style: body(13, p.textSecondary).copyWith(height: 1.45),
            ),
          ),
        ],
      ],
    );
  }
}

/// Botões lado a lado, dividindo a largura; o que sobra ocupa a linha.
class _Actions extends StatelessWidget {
  const _Actions(this.buttons);
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = math.max(1, ((box.maxWidth + 8) / 138).floor());
      return Column(
        spacing: 8,
        children: [
          for (var i = 0; i < buttons.length; i += columns)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                for (final button in buttons.skip(i).take(columns))
                  Expanded(child: button),
              ],
            ),
        ],
      );
    },
  );
}

/// Aviso enquanto ele anda, com a barra do caminho.
class _Walking extends StatelessWidget {
  const _Walking(this.controller);
  final CityController controller;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      color: p.surfaceAlt,
      child: Row(
        spacing: 10,
        children: [
          Text('Andando até a porta', style: mono(18)),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: controller.frame,
              builder: (context, _, _) => LinearProgressIndicator(
                value: controller.walker.progress,
                minHeight: 8,
                color: selectedGold,
                backgroundColor: p.border,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
