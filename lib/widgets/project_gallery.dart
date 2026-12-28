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
          SizedBox(
            height: 250,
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
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    photos[_current].caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: body(13, palette.textSecondary),
                  ),
                ),
                if (photos.length > 1)
                  for (var i = 0; i < photos.length; i++)
                    Semantics(
                      selected: i == _current,
                      button: true,
                      child: Tooltip(
                        message: 'Imagem ${i + 1} de ${photos.length}',
                        child: InkWell(
                          onTap: () => _go(i),
                          child: Padding(
                            padding: const EdgeInsets.all(7),
                            child: ColoredBox(
                              color: i == _current
                                  ? palette.accent
                                  : palette.border,
                              child: const SizedBox.square(dimension: 10),
                            ),
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
