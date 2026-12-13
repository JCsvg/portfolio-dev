import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'project_artwork.dart';
import 'project_gallery.dart';

class ProjectCard extends StatefulWidget {
  const ProjectCard({super.key, required this.project});
  final ProjectItem project;

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    final palette = AppPalette.of(context);
    final theme = Theme.of(context).textTheme;
    final hot = _hovered || _focused;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 240);
    return AspectRatio(
      aspectRatio: 1,
      child: Material(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: ProjectArtwork(project: project, borderRadius: 0),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Color(0x10000000),
                    Color(0xEE101114),
                  ],
                  stops: [0, .47, 1],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  project.title,
                  style: theme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.12,
                  ),
                ),
              ),
            ),
            if (project.status case final status?)
              Positioned(top: 12, left: 12, child: _ProjectStatus(status)),
            AnimatedContainer(
              duration: duration,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: hot ? palette.accent : palette.border,
                  width: hot ? 2 : 1,
                ),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: Semantics(
                label: 'Abrir projeto ${project.title}',
                button: true,
                child: InkWell(
                  key: Key('project-${project.id}'),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => _ProjectDialog(project: project),
                  ),
                  onHover: (value) => setState(() => _hovered = value),
                  onFocusChange: (value) => setState(() => _focused = value),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectDialog extends StatelessWidget {
  const _ProjectDialog({required this.project});
  final ProjectItem project;

  Widget _media(BuildContext context) {
    final palette = AppPalette.of(context);
    if (project.gallery.isNotEmpty) {
      return ProjectGallery(photos: project.gallery);
    }
    final cover = project.imageAsset;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: ColoredBox(
        color: palette.background,
        child: AspectRatio(
          aspectRatio: 2,
          child: cover != null
              ? Image.asset(
                  cover,
                  key: const Key('project-dialog-cover'),
                  fit: BoxFit.contain,
                  semanticLabel: project.title,
                )
              : ExcludeSemantics(
                  child: ProjectArtwork(
                    project: project,
                    height: double.infinity,
                    borderRadius: 10,
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = project.repoUrl;
    final live = project.liveUrl;
    final palette = AppPalette.of(context);
    final theme = Theme.of(context).textTheme;
    return Dialog(
      backgroundColor: palette.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      constraints: const BoxConstraints(maxWidth: 680),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: 'Fechar projeto',
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _media(context),
                    if (project.status case final status?)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _ProjectStatus(status),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Semantics(
                      header: true,
                      child: Text(
                        project.title,
                        style: theme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (project.discipline case final discipline?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Projeto de $discipline · UEL',
                          style: theme.labelLarge?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                    Text(
                      project.summary,
                      style: theme.bodyLarge?.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Ferramentas usadas',
                      style: theme.labelLarge?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 7,
                      runSpacing: 6,
                      children: [
                        for (final tech in project.techStack)
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: palette.surfaceElevated,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              child: Text(
                                tech,
                                style: AppTypography.mono(
                                  context,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (repo != null || live != null) ...[
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          if (repo != null)
                            OutlinedButton.icon(
                              onPressed: () => launchUrl(Uri.parse(repo)),
                              icon: const Icon(Icons.north_east, size: 16),
                              label: const Text('Ver repositório'),
                            ),
                          if (live != null)
                            OutlinedButton.icon(
                              onPressed: () => launchUrl(Uri.parse(live)),
                              icon: const Icon(Icons.play_arrow, size: 16),
                              label: const Text('Ver demo'),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          status,
          style: TextStyle(
            color: foreground,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
