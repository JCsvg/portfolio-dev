import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../data/portfolio_data.dart';
import '../platform/contact_action.dart';
import 'skill_icon.dart';

/// Item de navegação da barra superior.
class NavSectionItem {
  const NavSectionItem({required this.id, required this.label});

  final String id;
  final String label;
}

/// Barra superior fixa com desfoque, links âncora e alternância de tema.
class PortfolioNavbar extends StatefulWidget {
  const PortfolioNavbar({
    super.key,
    required this.brandMark,
    required this.items,
    required this.activeSectionId,
    required this.isDarkMode,
    required this.onSelectSection,
    required this.onToggleTheme,
    required this.onOpenMobileMenu,
  });

  final String brandMark;
  final List<NavSectionItem> items;
  final String activeSectionId;
  final bool isDarkMode;
  final ValueChanged<String> onSelectSection;
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenMobileMenu;

  @override
  State<PortfolioNavbar> createState() => _PortfolioNavbarState();
}

class _PortfolioNavbarState extends State<PortfolioNavbar> {
  String? _selectedContact;
  @override
  void didUpdateWidget(PortfolioNavbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeSectionId != widget.activeSectionId) {
      _selectedContact = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final showInlineLinks = width >= 1160;
    final compact = width < 580;
    void selectSection(String id) {
      setState(() => _selectedContact = null);
      widget.onSelectSection(id);
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: palette.background.withValues(alpha: 0.84),
            border: Border(bottom: BorderSide(color: palette.border)),
          ),
          padding: EdgeInsets.symmetric(horizontal: width < 640 ? 16 : 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () => selectSection('hero'),
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: palette.accent,
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(5),
                                  child: Icon(
                                    Icons.terminal,
                                    size: 21,
                                    color: palette.background,
                                  ),
                                ),
                              ),
                              if (!compact) const SizedBox(width: 10),
                              if (!compact)
                                Text(
                                  widget.brandMark,
                                  style: AppTypography.mono(
                                    context,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: palette.textPrimary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (showInlineLinks)
                        _SectionTabs(
                          items: widget.items,
                          activeId: _selectedContact == null
                              ? widget.activeSectionId
                              : '',
                          onSelect: selectSection,
                        ),
                      const SizedBox(width: 8),
                      if (!compact)
                        Tooltip(
                          message: widget.isDarkMode
                              ? 'Mudar para tema claro'
                              : 'Mudar para tema escuro',
                          child: IconButton(
                            key: const Key('theme-toggle-button'),
                            onPressed: widget.onToggleTheme,
                            style: IconButton.styleFrom(
                              backgroundColor: palette.surface,
                              foregroundColor: palette.textPrimary,
                              side: BorderSide(color: palette.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: Icon(
                              widget.isDarkMode
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                              size: 18,
                            ),
                          ),
                        ),
                      if (!showInlineLinks) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          key: const Key('mobile-menu-button'),
                          onPressed: widget.onOpenMobileMenu,
                          tooltip: 'Abrir menu',
                          style: IconButton.styleFrom(
                            backgroundColor: palette.surface,
                            foregroundColor: palette.textPrimary,
                            side: BorderSide(color: palette.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.menu_rounded, size: 20),
                        ),
                      ],
                    ],
                  ),
                  Row(
                    key: const Key('navbar-contacts'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final label in [
                        'LinkedIn',
                        'E-mail',
                        'Currículo Lattes',
                        'Currículo',
                      ])
                        _NavbarButton(
                          label: switch (label) {
                            'Currículo' => 'Baixar currículo em PDF',
                            'E-mail' => 'Gmail',
                            _ => label,
                          },
                          isActive: _selectedContact == label,
                          iconOnly: true,
                          onTap: () {
                            setState(() => _selectedContact = label);
                            openContact(
                              PortfolioData.contacts.firstWhere(
                                (item) => item.label == label,
                              ),
                            );
                          },
                          child: SkillIcon(label, size: 24, inheritColor: true),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavbarButton extends StatefulWidget {
  const _NavbarButton({
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.child,
    this.iconOnly = false,
  });
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final Widget child;
  final bool iconOnly;

  @override
  State<_NavbarButton> createState() => _NavbarButtonState();
}

class _NavbarButtonState extends State<_NavbarButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final active = widget.isActive || _hovered || _focused;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 150);
    final button = Semantics(
      button: true,
      selected: widget.isActive,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (v) => setState(() => _hovered = v),
        onFocusChange: (v) => setState(() => _focused = v),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOut,
          constraints: widget.iconOnly
              ? const BoxConstraints.tightFor(width: 40, height: 40)
              : null,
          alignment: Alignment.center,
          padding: widget.iconOnly
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(
              color: active ? palette.accent : Colors.transparent,
              width: active ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(10),
            color: active ? palette.accent : Colors.transparent,
          ),
          child: DefaultTextStyle.merge(
            style: TextStyle(
              color: active ? palette.background : palette.textSecondary,
              fontWeight: FontWeight.w700,
            ),
            child: IconTheme(
              data: IconThemeData(
                color: active ? palette.background : palette.accent,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
    return widget.iconOnly
        ? Tooltip(message: widget.label, child: button)
        : button;
  }
}

class _SectionTabs extends StatefulWidget {
  const _SectionTabs({
    required this.items,
    required this.activeId,
    required this.onSelect,
  });
  final List<NavSectionItem> items;
  final String activeId;
  final ValueChanged<String> onSelect;
  @override
  State<_SectionTabs> createState() => _SectionTabsState();
}

class _SectionTabsState extends State<_SectionTabs> {
  int? hovered;
  int? focused;
  @override
  Widget build(BuildContext context) {
    const width = 81.0;
    final palette = AppPalette.of(context);
    final index =
        hovered ??
        focused ??
        widget.items.indexWhere((item) => item.id == widget.activeId);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    return SizedBox(
      width: widget.items.length * width,
      height: 68,
      child: MouseRegion(
        onExit: (_) => setState(() => hovered = null),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedPositioned(
              duration: duration,
              curve: Curves.easeOutCubic,
              left: (index < 0 ? 0 : index) * width - 5,
              top: 0,
              height: 54,
              width: width + 10,
              child: AnimatedOpacity(
                opacity: index < 0 ? 0 : 1,
                duration: duration,
                child: ClipPath(
                  clipper: _TabClipper(),
                  child: ColoredBox(color: palette.accent),
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < widget.items.length; i++)
                  Semantics(
                    button: true,
                    selected: widget.items[i].id == widget.activeId,
                    child: InkWell(
                      onHover: (value) {
                        if (value) setState(() => hovered = i);
                      },
                      onFocusChange: (value) => setState(
                        () => focused = value
                            ? i
                            : (focused == i ? null : focused),
                      ),
                      onTap: () => widget.onSelect(widget.items[i].id),
                      child: SizedBox(
                        width: width,
                        height: 54,
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: duration,
                            style: Theme.of(context).textTheme.labelLarge!
                                .copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: index == i
                                      ? palette.background
                                      : palette.textSecondary,
                                ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  widget.items[i].label,
                                  maxLines: 1,
                                  softWrap: false,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TabClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(8, 0, 8, 9)
    ..lineTo(8, s.height - 9)
    ..quadraticBezierTo(8, s.height, 17, s.height)
    ..lineTo(s.width - 17, s.height)
    ..quadraticBezierTo(s.width - 8, s.height, s.width - 8, s.height - 9)
    ..lineTo(s.width - 8, 9)
    ..quadraticBezierTo(s.width - 8, 0, s.width, 0)
    ..close();
  @override
  bool shouldReclip(_TabClipper oldClipper) => false;
}
