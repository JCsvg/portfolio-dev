import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  final _projects = GlobalKey<ProjectsSectionState>();

  /// Leva a seção ao topo, com uma folga pequena acima do título.
  void _go(String label) =>
      reveal(_keys[label]!.currentContext!, alignment: .02);

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    final projects = _projects.currentState;
    if (event is KeyUpEvent ||
        projects == null ||
        projects.searching ||
        keyboard.isMetaPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    if ((event.character ?? event.logicalKey.keyLabel) == '/') {
      projects.openSearch();
      return KeyEventResult.handled;
    }
    // As setas andam no mapa quando ele está na tela.
    final arrow = arrowKeys[event.logicalKey];
    if (arrow != null && projects.move(arrow.$1, arrow.$2)) {
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 860;
    final p = AppPalette.of(context);
    final side = compact ? 16.0 : 24.0;
    return Scaffold(
      body: SafeArea(
        child: Focus(
          autofocus: true,
          onKeyEvent: _onKey,
          child: SingleChildScrollView(
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1180),
                padding: EdgeInsets.fromLTRB(side, 0, side, 64),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Row(
                        spacing: 4,
                        children: [
                          const HeroSprite(key: Key('brand-hero'), width: 32),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              PortfolioData.profile.brandMark,
                              style: pixel(22),
                            ),
                          ),
                          if (!compact)
                            for (final name in _keys.keys)
                              TextButton(
                                onPressed: () => _go(name),
                                child: Text(
                                  name,
                                  style: pixel(18, p.textSecondary, 400),
                                ),
                              ),
                          TextButton(
                            key: const Key('theme-toggle-button'),
                            onPressed: widget.onToggleTheme,
                            child: Text(
                              night(context) ? 'Modo dia' : 'Modo noite',
                              style: pixel(17, p.textSecondary),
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
                    ),
                    HeroSection(explore: () => _go('Mapa')),
                    for (final entry in _keys.entries)
                      Padding(
                        padding: EdgeInsets.only(top: compact ? 64 : 96),
                        child: KeyedSubtree(
                          key: entry.value,
                          child: switch (entry.key) {
                            'Mapa' => ProjectsSection(
                              key: _projects,
                              initial: Uri.base.queryParameters['projeto'],
                            ),
                            'Missões' => const ExperienceSection(),
                            'Ficha' => const AboutSection(),
                            _ => const ContactSection(),
                          },
                        ),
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
