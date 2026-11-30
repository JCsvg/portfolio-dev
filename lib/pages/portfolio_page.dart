import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/portfolio_data.dart';
import '../sections/about_section.dart';
import '../sections/contact_section.dart';
import '../sections/experience_section.dart';
import '../sections/hero_section.dart';
import '../sections/projects_section.dart';
import '../sections/stack_section.dart';
import '../theme/app_theme.dart';
import '../widgets/navbar.dart';
import '../widgets/ambient_background.dart';

/// Página principal do portfólio em rolagem única com navegação por âncoras.
class PortfolioPage extends StatefulWidget {
  const PortfolioPage({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();

  final FocusNode _projectSearch = FocusNode();

  final Map<String, GlobalKey> _sectionKeys = {
    'hero': GlobalKey(),
    'projects': GlobalKey(),
    'about': GlobalKey(),
    'stack': GlobalKey(),
    'experience': GlobalKey(),
    'contact': GlobalKey(),
  };

  static const List<NavSectionItem> _navItems = [
    NavSectionItem(id: 'projects', label: 'Projetos'),
    NavSectionItem(id: 'about', label: 'Sobre'),
    NavSectionItem(id: 'stack', label: 'Stack'),
    NavSectionItem(id: 'experience', label: 'Experiência'),
    NavSectionItem(id: 'contact', label: 'Contato'),
  ];

  String _activeSectionId = 'hero';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _projectSearch.dispose();
    super.dispose();
  }

  void _onScroll() {
    String current = 'hero';
    for (final entry in _sectionKeys.entries) {
      final ctx = entry.value.currentContext;
      if (ctx == null) continue;
      final renderObj = ctx.findRenderObject();
      if (renderObj is! RenderBox || !renderObj.hasSize) continue;
      final top = renderObj.localToGlobal(Offset.zero).dy;
      if (top <= 160) {
        current = entry.key;
      }
    }
    if (_scrollController.position.extentAfter < 1) current = 'contact';
    if (current != _activeSectionId && mounted) {
      setState(() => _activeSectionId = current);
    }
  }

  KeyEventResult _handleShortcut(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        (event.character ?? event.logicalKey.keyLabel) != '/' ||
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed ||
        HardwareKeyboard.instance.isAltPressed ||
        _projectSearch.hasFocus) {
      return KeyEventResult.ignored;
    }
    _projectSearch.requestFocus();
    _scrollToSection('projects');
    return KeyEventResult.handled;
  }

  Future<void> _scrollToSection(String id) async {
    final targetContext = _sectionKeys[id]?.currentContext;
    if (targetContext == null) return;
    if (_scaffoldKey.currentState?.isEndDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
    setState(() => _activeSectionId = id);
    await Scrollable.ensureVisible(
      targetContext,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      alignment: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width < 640 ? 16.0 : 28.0;
    final sectionGap = width < 640 ? 48.0 : 66.0;

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: Drawer(
        backgroundColor: palette.surface,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      PortfolioData.profile.brandMark,
                      style: AppTypography.mono(
                        context,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: palette.accent,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(color: palette.border),
                const SizedBox(height: 12),
                for (final item in _navItems)
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    selected: _activeSectionId == item.id,
                    selectedTileColor: palette.accentSoft,
                    title: Text(
                      item.label,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _activeSectionId == item.id
                            ? palette.accent
                            : palette.textPrimary,
                      ),
                    ),
                    onTap: () => _scrollToSection(item.id),
                  ),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: widget.onToggleTheme,
                  icon: Icon(
                    widget.isDarkMode
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                  label: Text(
                    widget.isDarkMode ? 'Usar tema claro' : 'Usar tema escuro',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Focus(
        autofocus: true,
        skipTraversal: true,
        onKeyEvent: _handleShortcut,
        child: Column(
          children: [
            PortfolioNavbar(
              brandMark: PortfolioData.profile.brandMark,
              items: _navItems,
              activeSectionId: _activeSectionId,
              isDarkMode: widget.isDarkMode,
              onSelectSection: _scrollToSection,
              onToggleTheme: widget.onToggleTheme,
              onOpenMobileMenu: () =>
                  _scaffoldKey.currentState?.openEndDrawer(),
            ),
            Expanded(
              child: AmbientBackground(
                scroll: _scrollController,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    width < 640 ? 32 : 58,
                    horizontalPadding,
                    48,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          KeyedSubtree(
                            key: _sectionKeys['hero'],
                            child: TickerMode(
                              enabled: _activeSectionId == 'hero',
                              child: HeroSection(
                                profile: PortfolioData.profile,
                                onViewProjects: () =>
                                    _scrollToSection('projects'),
                                onGoToContact: () =>
                                    _scrollToSection('contact'),
                              ),
                            ),
                          ),
                          SizedBox(height: sectionGap),
                          KeyedSubtree(
                            key: _sectionKeys['projects'],
                            child: ProjectsSection(
                              searchFocus: _projectSearch,
                              projects: PortfolioData.projects,
                            ),
                          ),
                          SizedBox(height: sectionGap),
                          KeyedSubtree(
                            key: _sectionKeys['about'],
                            child: AboutSection(
                              profile: PortfolioData.profile,
                              metrics: PortfolioData.metrics,
                            ),
                          ),
                          SizedBox(height: sectionGap),
                          KeyedSubtree(
                            key: _sectionKeys['stack'],
                            child: const StackSection(
                              categories: PortfolioData.skillCategories,
                            ),
                          ),
                          SizedBox(height: sectionGap),
                          KeyedSubtree(
                            key: _sectionKeys['experience'],
                            child: const ExperienceSection(
                              experiences: PortfolioData.experiences,
                              educationItems: PortfolioData.educationItems,
                            ),
                          ),
                          SizedBox(height: sectionGap),
                          KeyedSubtree(
                            key: _sectionKeys['contact'],
                            child: const ContactSection(
                              profile: PortfolioData.profile,
                              contacts: PortfolioData.contacts,
                            ),
                          ),
                        ],
                      ),
                    ),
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
