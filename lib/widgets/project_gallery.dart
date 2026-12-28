import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

typedef ProjectPhoto = ({String asset, String caption});

/// Uma captura por vez, com setas, legenda e "1 de N". Toque amplia.
class ProjectGallery extends StatefulWidget {
  const ProjectGallery({super.key, required this.photos, this.height = 214});
  final List<ProjectPhoto> photos;
  final double height;

  @override
  State<ProjectGallery> createState() => _ProjectGalleryState();
}

class _ProjectGalleryState extends State<ProjectGallery> {
  int _current = 0;

  void _go(int step) =>
      setState(() => _current = (_current + step) % widget.photos.length);

  Future<void> _openPhoto(ProjectPhoto photo) => showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.all(16),
      constraints: const BoxConstraints(maxWidth: 1100),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: Text(photo.caption)),
                IconButton(
                  tooltip: 'Fechar imagem',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Flexible(
              child: InteractiveViewer(
                child: Image.asset(
                  photo.asset,
                  fit: BoxFit.contain,
                  semanticLabel: photo.caption,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final photos = widget.photos;
    final photo = photos[_current];
    Widget arrow(int step, IconData icon, String label) => Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: () => _go(step),
      child: Material(
        color: const Color(0xd90e0f22),
        child: InkWell(
          key: Key(step < 0 ? 'previous-photo' : 'next-photo'),
          onTap: () => _go(step),
          child: SizedBox(
            width: 32,
            height: 40,
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: widget.height,
          color: const Color(0xff0b0c1c),
          child: Stack(
            children: [
              Positioned.fill(
                child: Tooltip(
                  message: 'Ampliar imagem',
                  child: InkWell(
                    key: const Key('project-photo'),
                    onTap: () => _openPhoto(photo),
                    child: Image.asset(
                      photo.asset,
                      fit: BoxFit.contain,
                      semanticLabel: 'Captura: ${photo.caption}',
                    ),
                  ),
                ),
              ),
              if (photos.length > 1) ...[
                Positioned(
                  left: 0,
                  top: widget.height / 2 - 20,
                  child: arrow(-1, Icons.arrow_left, 'Captura anterior'),
                ),
                Positioned(
                  right: 0,
                  top: widget.height / 2 - 20,
                  child: arrow(1, Icons.arrow_right, 'Próxima captura'),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 3, bottom: 8),
          child: Row(
            spacing: 10,
            children: [
              Expanded(
                child: Text(photo.caption, style: body(13, p.textSecondary)),
              ),
              Text(
                '${_current + 1} de ${photos.length}',
                style: body(13, p.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
