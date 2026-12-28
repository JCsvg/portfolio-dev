import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../city/city_controller.dart';
import '../city/city_map.dart';
import '../data/portfolio_data.dart';
import '../sections/about_section.dart';
import '../sections/contact_section.dart';
import '../sections/experience_section.dart';
import '../sections/hero_section.dart';
import '../sections/projects_section.dart';
import '../theme/app_theme.dart';
import '../widgets/city_view.dart';
import '../widgets/game_ui.dart';
import '../widgets/hero_sprite.dart';

/// Teclas que pulam de prédio em prédio.
final _directions = {
  LogicalKeyboardKey.arrowUp: (0, -1),
  LogicalKeyboardKey.arrowDown: (0, 1),
  LogicalKeyboardKey.arrowLeft: (-1, 0),
  LogicalKeyboardKey.arrowRight: (1, 0),
  LogicalKeyboardKey.keyW: (0, -1),
  LogicalKeyboardKey.keyS: (0, 1),
  LogicalKeyboardKey.keyA: (-1, 0),
  LogicalKeyboardKey.keyD: (1, 0),
};

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key, required this.onToggleTheme, this.initial});
  final VoidCallback onToggleTheme;

  /// Projeto pedido no endereço (`?projeto=id`).
  final String? initial;
  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  final _keys = {
    for (final label in ['Mapa', 'Diário', 'Ficha', 'Salvamento'])
      label: GlobalKey(),
  };
  final _scroll = ScrollController();
  final _stack = GlobalKey();
  final _board = GlobalKey<CityBoardState>();
  final _chips = GlobalKey();
  final _drawer = GlobalKey();
  late final CityController _city = CityController(
    initial: widget.initial ?? Uri.base.queryParameters['projeto'],
  );

  /// No celular: a gaveta e os bairros só aparecem com o mapa na tela.
  bool _drawerShown = false, _chipsPinned = false;

  /// Onde o personagem estava na última vez que a página o acompanhou.
  Offset? _followed;

  bool get _compact => MediaQuery.sizeOf(context).width < 860;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_measure);
    _followed = _city.walker.position;
    _city.frame.addListener(_follow);
    if (_city.current == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _compact ? _showPlace() : _go('Mapa');
    });
  }

  /// No celular, o endereço com projeto já abre no prédio dele.
  void _showPlace() {
    final board = _place(_board);
    if (board == null) return;
    final y =
        board.top +
        _city.walker.position.dy * board.width / _city.plan.width;
    _scroll.jumpTo(
      (_scroll.offset + y - MediaQuery.sizeOf(context).height * .45).clamp(
        0,
        _scroll.position.maxScrollExtent,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _city.reduceMotion = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _city.dispose();
    super.dispose();
  }

  /// Leva a seção ao topo.
  void _go(String label) => reveal(_keys[label]!.currentContext!);

  /// Onde o alto de um widget está em relação à janela.
  Rect? _place(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    final page = _stack.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || page == null || !box.attached || !box.hasSize) {
      return null;
    }
    return box.localToGlobal(Offset.zero, ancestor: page) & box.size;
  }

  void _measure() {
    if (!mounted) return;
    final map = _place(_keys['Mapa']!);
    if (map == null) return;
    final height = (_stack.currentContext!.findRenderObject() as RenderBox)
        .size
        .height;
    final shown = _compact && map.top < height - 240 && map.bottom > height * .55;
    final chips = _place(_chips);
    final pinned =
        _compact && chips != null && chips.top < -24 && map.bottom > 200;
    if (shown == _drawerShown && pinned == _chipsPinned) return;
    setState(() {
      _drawerShown = shown;
      _chipsPinned = pinned;
    });
    if (!shown) _city.openDrawer(false);
  }

  /// No celular a página acompanha o personagem.
  void _follow() {
    final at = _city.walker.position;
    if (at == _followed) return;
    _followed = at;
    if (!mounted || !_drawerShown) return;
    // Depois do quadro: a gaveta já fechada tem outra altura.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _scrollTo(at))
      ..scheduleFrame();
  }

  void _scrollTo(Offset at) {
    if (!mounted || !_scroll.hasClients) return;
    final board = _place(_board);
    if (board == null) return;
    final height = (_stack.currentContext!.findRenderObject() as RenderBox)
        .size
        .height;
    final drawer = _place(_drawer)?.height ?? 0;
    final y =
        board.top + at.dy * board.width / _city.plan.width;
    final off = y - (height - drawer) * .6;
    if (off.abs() <= 40) return;
    final position = _scroll.position;
    _scroll.jumpTo(
      (position.pixels + off * (_city.reduceMotion ? 1 : .18)).clamp(
        0,
        position.maxScrollExtent,
      ),
    );
  }

  /// Sobe o mapa para o alto da tela quando ele está fora de posição.
  void _showMap() {
    final map = _place(_keys['Mapa']!);
    if (map == null) return;
    if (map.top < -6 || map.top > MediaQuery.sizeOf(context).height * .15) {
      _go('Mapa');
    }
  }

  void _pick(String id) {
    if (_compact) {
      _city.openDrawer(false);
    } else {
      _showMap();
    }
    _city.go(id);
  }

  void _district(District district) {
    _city.dismissHint();
    final board = _place(_board);
    if (board == null) return;
    final sign =
        _city.plan.blockOf(district).sign.dy *
        board.width /
        _city.plan.width;
    final target = (_scroll.offset + board.top + sign - 56).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(
        target,
        duration: const Duration(milliseconds: 430),
        curve: Curves.easeOutCubic,
      );
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        keyboard.isMetaPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _city.dismissHint();
      _city.openDrawer(false);
      return KeyEventResult.handled;
    }
    final direction = _directions[event.logicalKey];
    if (direction == null) return KeyEventResult.ignored;
    // As setas andam no mapa quando boa parte dele está na tela.
    final board = _place(_board);
    if (board == null) return KeyEventResult.ignored;
    final height = MediaQuery.sizeOf(context).height;
    final visible =
        board.bottom.clamp(0, height) - board.top.clamp(0, height);
    if (visible < board.height.clamp(0, height) / 2) {
      return KeyEventResult.ignored;
    }
    final next = _city.goTowards(
      direction.$1,
      direction.$2,
      from: _board.currentState!.focused,
    );
    if (next == null) return KeyEventResult.ignored;
    _board.currentState!.focus(next);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < 860;
    final side = compact ? 16.0 : 24.0;
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());

    Widget column(double maxWidth, double side, Widget child) => Center(
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth),
        padding: EdgeInsets.symmetric(horizontal: side),
        child: child,
      ),
    );
    final sectionSide = compact ? 8.0 : 14.0;
    Widget section(String label, Widget child) => Padding(
      padding: EdgeInsets.only(top: compact ? 56 : 80),
      child: KeyedSubtree(
        key: _keys[label],
        child: column(1340, sectionSide, child),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Focus(
          autofocus: true,
          onKeyEvent: _onKey,
          child: Stack(
            key: _stack,
            children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  controller: _scroll,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      column(1180, side, _header(context, compact)),
                      column(
                        1180,
                        side,
                        Align(
                          alignment: Alignment.centerLeft,
                          child: HeroSection(explore: () => _go('Mapa')),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: compact ? 56 : 80),
                        child: KeyedSubtree(
                          key: _keys['Mapa'],
                          child: ProjectsSection(
                            controller: _city,
                            board: _board,
                            chips: _chips,
                            onPick: _pick,
                            onPickFromPanel: _pick,
                            onDistrict: _district,
                          ),
                        ),
                      ),
                      section('Diário', const ExperienceSection()),
                      section('Ficha', const AboutSection()),
                      section('Salvamento', const ContactSection()),
                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ),
              if (_chipsPinned)
                Positioned(
                  left: 6,
                  right: 6,
                  top: 0,
                  child: DistrictChips(onTap: _district, prefix: 'pinned'),
                ),
              if (_drawerShown)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _overlay(context),
                ),
              // O aviso de chegada para leitores de tela.
              Positioned(
                left: 0,
                top: 0,
                child: ListenableBuilder(
                  listenable: _city,
                  builder: (context, _) {
                    final here = _city.place;
                    return Semantics(
                      liveRegion: true,
                      label: here == null
                          ? ''
                          : 'Cheguei: ${projectsById[here]!.title}. A '
                                'descrição está no painel.',
                      child: const SizedBox(width: 1, height: 1),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Instrução e gaveta presas ao pé da janela, no celular.
  Widget _overlay(BuildContext context) => ListenableBuilder(
    listenable: _city,
    builder: (context, _) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_city.showHint && _city.current == null && !_city.drawerOpen)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: HintBox(controller: _city),
          ),
        ConstrainedBox(
          key: _drawer,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .82,
          ),
          child: ProjectPanel(
            controller: _city,
            mode: PanelMode.drawer,
            onPick: _pick,
          ),
        ),
      ],
    ),
  );

  Widget _header(BuildContext context, bool compact) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        spacing: 4,
        children: [
          const HeroHead(key: Key('brand-hero'), size: 40),
          const SizedBox(width: 2),
          Expanded(
            child: Text(PortfolioData.profile.brandMark, style: pixel(20)),
          ),
          if (!compact)
            for (final name in _keys.keys)
              TextButton(
                onPressed: () => _go(name),
                child: Text(name, style: pixel(16, p.textSecondary)),
              ),
          TextButton(
            key: const Key('theme-toggle-button'),
            onPressed: widget.onToggleTheme,
            child: Text(
              night(context) ? 'Modo dia' : 'Modo noite',
              style: pixel(15, p.textSecondary),
            ),
          ),
          if (compact)
            PopupMenuButton<String>(
              key: const Key('mobile-menu-button'),
              tooltip: 'Seções',
              icon: const Icon(Icons.menu),
              onSelected: _go,
              itemBuilder: (_) => [
                for (final name in _keys.keys)
                  PopupMenuItem(
                    value: name,
                    child: Text(name, style: pixel(18)),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
