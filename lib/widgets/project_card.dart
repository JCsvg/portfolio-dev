import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'project_artwork.dart';
import 'project_gallery.dart';

class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    required this.selected,
    required this.compact,
    required this.onSelect,
  });
  final ProjectItem project;
  final bool selected, compact;
  final VoidCallback onSelect;
  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final color = selected ? palette.accent : palette.textMuted;
    return Material(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? palette.accent : Colors.transparent),
      ),
      clipBehavior: Clip.antiAlias,
      color: selected ? palette.surface : Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            selected: selected,
            child: InkWell(
              key: Key('project-${project.id}'),
              onHover: compact
                  ? null
                  : (hover) {
                      if (hover && !selected) onSelect();
                    },
              onFocusChange: compact
                  ? null
                  : (focused) {
                      if (focused && !selected) onSelect();
                    },
              onTap: () {
                onSelect();
                if (!compact || selected) return;
                // Fechar a prévia anterior muda a posição das linhas abaixo dela.
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.mounted) Scrollable.ensureVisible(context);
                });
              },
              child: Padding(
                padding: EdgeInsets.all(compact ? 10 : 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: compact ? 68 : 116,
                      child: ProjectArtwork(
                        project: project,
                        height: compact ? 56 : 72,
                        borderRadius: 8,
                      ),
                    ),
                    SizedBox(width: compact ? 10 : 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                project.title,
                                style: TextStyle(
                                  fontSize: compact ? 16 : 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (project.status != null)
                                _ProjectStatus(project.status!),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            project.subtitle,
                            style: TextStyle(
                              color: palette.textSecondary,
                              fontSize: 14,
                              height: 1.3,
                            ),
                          ),
                          if (!compact) ...[
                            const SizedBox(height: 5),
                            Text(
                              project.techStack.take(3).join('  ·  '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.mono(
                                context,
                                fontSize: 12,
                                color: palette.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      compact
                          ? (selected
                                ? Icons.arrow_upward
                                : Icons.arrow_downward)
                          : Icons.arrow_forward,
                      size: 19,
                      color: color,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (compact && selected)
            ProjectPreview(
              key: ValueKey(project.id),
              project: project,
              compact: true,
            ),
        ],
      ),
    );
  }
}

class ProjectPreview extends StatelessWidget {
  const ProjectPreview({
    super.key,
    required this.project,
    this.compact = false,
  });
  final ProjectItem project;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final repo = project.repoUrl, live = project.liveUrl;
    final photos = project.gallery.isNotEmpty
        ? project.gallery
        : [
            if (project.imageAsset != null)
              (asset: project.imageAsset!, caption: project.title),
          ];
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(compact ? 0 : 18),
        border: compact ? null : Border.all(color: palette.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (photos.isNotEmpty)
            ProjectGallery(photos: photos)
          else
            AspectRatio(
              aspectRatio: 1.6,
              child: ProjectArtwork(
                project: project,
                height: double.infinity,
                borderRadius: 0,
              ),
            ),
          Padding(
            padding: EdgeInsets.all(compact ? 14 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!compact) ...[
                  Text(
                    '~/projetos/${project.id}',
                    style: AppTypography.mono(
                      context,
                      color: palette.accent,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Semantics(
                    header: true,
                    child: Text(
                      project.title,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (project.discipline case final discipline?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Projeto de $discipline · UEL',
                      style: TextStyle(color: palette.textMuted, fontSize: 13),
                    ),
                  ),
                Text(
                  project.summary,
                  style: TextStyle(
                    color: palette.textSecondary,
                    height: 1.5,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final tech in project.techStack)
                      Container(
                        decoration: BoxDecoration(
                          color: palette.surfaceElevated,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        child: Text(
                          tech,
                          style: AppTypography.mono(context, fontSize: 12),
                        ),
                      ),
                  ],
                ),
                if (live != null || repo != null) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      if (live != null)
                        FilledButton.icon(
                          onPressed: () => launchUrl(Uri.parse(live)),
                          icon: const Icon(Icons.north_east, size: 16),
                          label: const Text('Ver demo'),
                        ),
                      if (repo != null)
                        OutlinedButton.icon(
                          onPressed: () => launchUrl(Uri.parse(repo)),
                          icon: const Icon(Icons.north_east, size: 16),
                          label: const Text('Ver repositório'),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectStatus extends StatelessWidget {
  const _ProjectStatus(this.status);
  final String status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      'Concluído' => (const Color(0xff093d2d), const Color(0xff87f5bd)),
      'Em revisão' => (const Color(0xff493509), const Color(0xffffde73)),
      'Em andamento' => (const Color(0xff102f5c), const Color(0xff9ed0ff)),
      _ => (const Color(0xff142337), Colors.white),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: foreground.withValues(alpha: .35)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        child: Text(
          status,
          style: TextStyle(
            color: foreground,
            fontWeight: FontWeight.w600,
            fontSize: 11.5,
          ),
        ),
      ),
    );
  }
}
