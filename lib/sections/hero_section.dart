import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/portfolio_models.dart';
import '../widgets/profile_terminal.dart';
import '../widgets/skill_icon.dart';
import '../platform/download_resume.dart';
import '../theme/app_theme.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
    required this.profile,
    required this.onViewProjects,
    required this.onGoToContact,
  });

  final ProfileData profile;
  final VoidCallback onViewProjects;
  final VoidCallback onGoToContact;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context).textTheme;
    bool hot(Set<WidgetState> states) => states.any(
      {WidgetState.hovered, WidgetState.focused, WidgetState.pressed}.contains,
    );
    final interaction = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) => hot(s) ? palette.accent : null,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => hot(s) ? palette.background : palette.textPrimary,
      ),
      iconColor: WidgetStateProperty.resolveWith(
        (s) => hot(s) ? palette.background : palette.accent,
      ),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontWeight: FontWeight.w700),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 840;
        final intro = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text.rich(
                key: const Key('hero-name'),
                TextSpan(
                  text: profile.name,
                  children: [
                    TextSpan(
                      text: '.',
                      style: TextStyle(color: palette.accent),
                    ),
                  ],
                ),
                style: theme.displayLarge?.copyWith(
                  fontSize: wide ? 84 : 60,
                  letterSpacing: wide ? -5 : -3.8,
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                ),
              ),
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Text(
                profile.roleHeadline,
                style: theme.headlineSmall?.copyWith(
                  fontSize: wide ? 27 : 22,
                  letterSpacing: -0.7,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: onViewProjects,
                  icon: const Icon(Icons.grid_view_rounded, size: 17),
                  label: const Text('Ver projetos'),
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.accent,
                    foregroundColor: palette.background,
                    minimumSize: const Size(0, 46),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                  ),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.contact_mail_outlined, size: 18),
                  onPressed: onGoToContact,
                  style: interaction.merge(
                    OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      foregroundColor: palette.textPrimary,
                      side: BorderSide(color: palette.border),
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                    ),
                  ),
                  label: const Text('Contato'),
                ),
                OutlinedButton.icon(
                  onPressed: downloadResume,
                  icon: const SkillIcon(
                    'Currículo',
                    size: 22,
                    inheritColor: true,
                  ),
                  label: const Text('Baixar currículo'),
                  style: interaction.merge(
                    OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      foregroundColor: palette.textPrimary,
                      side: BorderSide(color: palette.border),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              children: [
                for (final (label, url) in [
                  ('GitHub', profile.githubUrl),
                  ('LinkedIn', profile.linkedinUrl),
                  ('Lattes', profile.lattesUrl),
                ])
                  TextButton.icon(
                    onPressed: () => launchUrl(Uri.parse(url)),
                    icon: SkillIcon(label, size: 20, inheritColor: true),
                    label: Text(label),
                    style: interaction,
                  ),
              ],
            ),
          ],
        );
        final terminal = ProfileTerminal(profile: profile);
        if (wide) {
          return Row(
            children: [
              Expanded(flex: 11, child: intro),
              const SizedBox(width: 40),
              Expanded(flex: 10, child: terminal),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [intro, const SizedBox(height: 20), terminal],
        );
      },
    );
  }
}
