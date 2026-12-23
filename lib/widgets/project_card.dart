import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/portfolio_models.dart';
import '../models/world.dart';
import '../theme/app_theme.dart';
import 'demo_dialog.dart';
import 'game_ui.dart';
import 'pixel_loop.dart';
import 'project_gallery.dart';

/// Endereço que abre o portfólio já neste projeto.
String projectLink(String id) =>
    'https://jcsvg.github.io/portfolio-dev/?projeto=$id';

class ProjectPreview extends StatelessWidget {
  const ProjectPreview({
    super.key,
    required this.project,
    required this.options,
    required this.select,
  });
  final ProjectItem project;
  final List<ProjectItem> options;
  final ValueChanged<String> select;
  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final i = options.indexOf(project);
    final small = MediaQuery.sizeOf(context).width < 960;
    final photos = project.gallery.isNotEmpty
        ? project.gallery
        : [
            if (project.imageAsset != null)
              (asset: project.imageAsset!, caption: project.title),
          ];
    final gallery = photos.isNotEmpty
        ? ProjectGallery(key: ValueKey(project.id), photos: photos)
        : Container(
            color: ink,
            height: 200,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                sprite(project.id, 80),
                Text(
                  'Área em construção, ainda sem tela.',
                  style: body(20, Colors.white),
                ),
              ],
            ),
          );
    final location = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: small ? 8 : 12,
      runSpacing: 5,
      children: [
        Text(
          regions[project.category]!,
          style: body(small ? 18 : 20, p.textSecondary),
        ),
        if (project.status case final status?) StatusBadge(status),
      ],
    );
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Row(
          spacing: 12,
          children: [
            ProjectIcon(project.id, small ? 44 : 64),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    liveRegion: true,
                    header: true,
                    child: Text(project.title, style: pixel(small ? 23 : 30)),
                  ),
                  if (!small) ...[const SizedBox(height: 6), location],
                ],
              ),
            ),
          ],
        ),
        if (small) location,
        if (project.discipline != null)
          Text(
            'Projeto de ${project.discipline}, UEL',
            style: body(20, p.textSecondary),
          ),
        Text(project.summary),
        Text(
          'Itens usados: ${project.techStack.join(', ')}.',
          style: body(21, p.textSecondary),
        ),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (project.liveUrl != null)
              GameButton(
                'Ver demo',
                () => launchUrl(Uri.parse(project.liveUrl!)),
                primary: true,
              ),
            if (project.liveUrl != null)
              GameButton('Testar aqui', () => showDemo(context, project)),
            if (project.repoUrl != null)
              GameButton(
                'Ver repositório',
                () => launchUrl(Uri.parse(project.repoUrl!)),
              ),
            GameButton('Copiar link', () {
              Clipboard.setData(ClipboardData(text: projectLink(project.id)));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Link do projeto copiado.')),
              );
            }),
          ],
        ),
        if (!small && options.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 12,
              children: [
                for (final step in [-1, 1])
                  Flexible(
                    child: GameButton(
                      '${step < 0 ? "Voltar" : "Seguir"}: ${places[options[(i + step) % options.length].id]!.name}',
                      () => select(options[(i + step) % options.length].id),
                      compact: true,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
    return Panel(
      padding: EdgeInsets.all(small ? 12 : 22),
      child: small
          ? Column(spacing: 16, children: [gallery, info])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 28,
              children: [
                Expanded(flex: 11, child: gallery),
                Expanded(flex: 10, child: info),
              ],
            ),
    );
  }
}

/// Ícone do projeto em 4 quadros. O quadro 0 é o desenho parado.
class ProjectIcon extends StatelessWidget {
  const ProjectIcon(this.id, this.size, {super.key});
  final String id;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: PixelLoop(
      stepMs: 220,
      builder: (tick) => sprite(tick % 4 == 0 ? id : '$id-${tick % 4}', size),
    ),
  );
}
