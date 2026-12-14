import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

typedef ProjectPhoto = ({String asset, String caption});

class ProjectGallery extends StatefulWidget {
  const ProjectGallery({super.key, required this.photos});
  final List<ProjectPhoto> photos;

  @override
  State<ProjectGallery> createState() => _ProjectGalleryState();
}

class _ProjectGalleryState extends State<ProjectGallery> {
  final _pages = PageController();
  Timer? _timer;
  int _current = 0;
  bool _hovered = false;
  bool _viewingPhoto = false;
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    if (widget.photos.length < 2 ||
        _reduceMotion ||
        _hovered ||
        _viewingPhoto) {
      return;
    }
    _timer = Timer(const Duration(seconds: 5), () => _go(_current + 1));
  }

  void _go(int index) {
    if (!_pages.hasClients) return;
    final next = index % widget.photos.length;
    if (_reduceMotion) {
      _pages.jumpToPage(next);
    } else {
      _pages.animateToPage(
        next,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _openPhoto(ProjectPhoto photo) async {
    _viewingPhoto = true;
    _schedule();
    await showDialog<void>(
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
    if (!mounted) return;
    _viewingPhoto = false;
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final photos = widget.photos;
    return MouseRegion(
      onEnter: (_) {
        _hovered = true;
        _schedule();
      },
      onExit: (_) {
        _hovered = false;
        _schedule();
      },
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.zero,
            child: ColoredBox(
              color: palette.background,
              child: AspectRatio(
                aspectRatio: 1.6,
                child: PageView.builder(
                  controller: _pages,
                  itemCount: photos.length,
                  onPageChanged: (i) {
                    setState(() => _current = i);
                    _schedule();
                  },
                  itemBuilder: (context, i) => Tooltip(
                    message: 'Ampliar imagem',
                    child: InkWell(
                      onTap: () => _openPhoto(photos[i]),
                      child: Image.asset(
                        photos[i].asset,
                        fit: BoxFit.contain,
                        semanticLabel: photos[i].caption,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (photos.length > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Imagem anterior',
                    onPressed: () => _go(_current - 1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (var i = 0; i < photos.length; i++)
                          Semantics(
                            selected: i == _current,
                            child: Tooltip(
                              message: 'Imagem ${i + 1} de ${photos.length}',
                              child: InkWell(
                                onTap: () => _go(i),
                                child: Container(
                                  width: MediaQuery.sizeOf(context).width < 460
                                      ? 44
                                      : 58,
                                  height: 42,
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.zero,
                                    border: Border.all(
                                      color: i == _current
                                          ? selectedGold
                                          : palette.border,
                                      width: 2,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(2),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.zero,
                                    child: Image.asset(
                                      photos[i].asset,
                                      fit: BoxFit.cover,
                                      alignment: Alignment.topCenter,
                                      semanticLabel: photos[i].caption,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Próxima imagem',
                    onPressed: () => _go(_current + 1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
          if (photos.length > 1) ...[
            const SizedBox(height: 4),
            Text(
              photos[_current].caption,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: palette.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
