import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/portfolio_data.dart';
import '../sections/about_section.dart';
import '../sections/contact_section.dart';
import '../sections/experience_section.dart';
import '../sections/hero_section.dart';
import '../sections/projects_section.dart';
import '../theme/app_theme.dart';
import '../widgets/game_ui.dart';
import '../widgets/pixel_loop.dart';

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key, required this.onToggleTheme});
  final VoidCallback onToggleTheme;
  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  final _keys = {
    for (final label in ['Mapa', 'Missões', 'Ficha', 'Contato'])
      label: GlobalKey(),
  };
  final _search = FocusNode();
  final _projects = GlobalKey<ProjectsSectionState>();
  static final _arrows = {
    LogicalKeyboardKey.arrowUp: (0, -1),
    LogicalKeyboardKey.arrowDown: (0, 1),
    LogicalKeyboardKey.arrowLeft: (-1, 0),
    LogicalKeyboardKey.arrowRight: (1, 0),
  };
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _go(String label) => reveal(_keys[label]!.currentContext!);
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;
    final p = AppPalette.of(context);
    return Scaffold(
      body: SafeArea(
        child: Focus(
          autofocus: true,
          onKeyEvent: (node, event) {
            final keyboard = HardwareKeyboard.instance;
            if (event is KeyDownEvent &&
                (event.character ?? event.logicalKey.keyLabel) == '/' &&
                !_search.hasFocus &&
                !keyboard.isMetaPressed &&
                !keyboard.isControlPressed &&
                !keyboard.isAltPressed) {
              _search.requestFocus();
              reveal(_search.context!, alignment: .18);
              return KeyEventResult.handled;
            }
            // As setas andam no mapa quando ele está na tela.
            final arrow = _arrows[event.logicalKey];
            if (arrow != null &&
                event is KeyDownEvent &&
                !_search.hasFocus &&
                !keyboard.isMetaPressed &&
                !keyboard.isControlPressed &&
                !keyboard.isAltPressed &&
                (_projects.currentState?.move(arrow.$1, arrow.$2) ?? false)) {
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: SingleChildScrollView(
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1280),
                padding: EdgeInsets.fromLTRB(
                  mobile ? 16 : 28,
                  0,
                  mobile ? 16 : 28,
                  72,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: mobile ? 14 : 20),
                      child: Row(
                        children: [
                          SizedBox(
                            key: const Key('brand-hero'),
                            width: mobile ? 30 : 39,
                            height: mobile ? 37 : 48,
                            child: PixelLoop(
                              stepMs: 160,
                              builder: (tick) => sprite(
                                'jc-front${const [0, 1, 0, 2][tick % 4]}',
                                mobile ? 30 : 39,
                                mobile ? 37 : 48,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                PortfolioData.profile.brandMark,
                                style: pixel(22),
                              ),
                            ),
                          ),
                          if (!mobile)
                            for (final name in _keys.keys)
                              TextButton(
                                onPressed: () => _go(name),
                                child: Text(
                                  name,
                                  style: pixel(21, p.textPrimary, 400),
                                ),
                              ),
                          const SizedBox(width: 8),
                          GameButton(
                            night(context) ? 'Modo dia' : 'Modo noite',
                            widget.onToggleTheme,
                            key: const Key('theme-toggle-button'),
                            icon: Icon(
                              night(context)
                                  ? Icons.wb_sunny_rounded
                                  : Icons.nightlight_round,
                              color: night(context)
                                  ? selectedGold
                                  : const Color(0xff464ba0),
                              size: mobile ? 18 : 22,
                            ),
                            compact: mobile,
                          ),
                          if (mobile)
                            PopupMenuButton<String>(
                              key: const Key('mobile-menu-button'),
                              icon: const Icon(Icons.menu),
                              onSelected: _go,
                              itemBuilder: (_) => [
                                for (final name in _keys.keys)
                                  PopupMenuItem(
                                    value: name,
                                    child: Text(name, style: pixel(19)),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    HeroSection(explore: () => _go('Mapa')),
                    for (final entry in _keys.entries)
                      Padding(
                        key: entry.value,
                        padding: EdgeInsets.only(top: mobile ? 46 : 76),
                        child: switch (entry.key) {
                          'Mapa' => ProjectsSection(
                            key: _projects,
                            searchFocus: _search,
                            initial: Uri.base.queryParameters['projeto'],
                          ),
                          'Missões' => const ExperienceSection(),
                          'Ficha' => const AboutSection(),
                          _ => const ContactSection(),
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
