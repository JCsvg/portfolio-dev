import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/portfolio_data.dart';
import '../models/portfolio_models.dart';
import '../platform/download_resume.dart';
import '../theme/app_theme.dart';
import '../widgets/game_ui.dart';

/// Apresentação e os três projetos em destaque.
class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.explore});
  final VoidCallback explore;

  @override
  Widget build(BuildContext context) {
    const profile = PortfolioData.profile;
    final compact = MediaQuery.sizeOf(context).width < 860;
    final p = AppPalette.of(context);
    final cards = [
      for (final highlight in PortfolioData.highlights)
        _Highlight(highlight, compact: compact),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: compact ? 20 : 40),
        Semantics(
          header: true,
          child: Text(
            profile.name,
            key: const Key('hero-name'),
            style: pixel(compact ? 36 : 60),
          ),
        ),
        const SizedBox(height: 2),
        Text(profile.roleHeadline, style: pixel(22, p.accent)),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(profile.heroSummary, style: body(compact ? 15 : 18)),
              Text(
                profile.availabilityLabel,
                style: body(compact ? 15 : 16, p.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            GameButton('Explorar o mapa', explore),
            const GameButton('Baixar currículo', downloadResume, light: true),
          ],
        ),
        SizedBox(height: compact ? 24 : 44),
        if (compact)
          Column(spacing: 18, children: cards)
        else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 28,
              children: [for (final card in cards) Expanded(child: card)],
            ),
          ),
      ],
    );
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight(this.data, {required this.compact});
  final Highlight data;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final project = PortfolioData.projects.firstWhere((e) => e.id == data.id);
    final image = Image.asset(
      data.image,
      fit: BoxFit.cover,
      alignment: compact ? Alignment.centerLeft : Alignment.topCenter,
      semanticLabel: 'Captura de ${data.name}',
    );
    final title = Text(data.name, style: pixel(compact ? 17 : 20));
    final phrase = Text(
      data.phrase,
      style: body(compact ? 14 : 15, p.textSecondary),
    );
    final demo = GameButton(
      'Abrir demo',
      () => launchUrl(Uri.parse(project.liveUrl!)),
      key: Key('highlight-${data.id}'),
      small: true,
    );
    if (compact) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          SizedBox.square(dimension: 96, child: image),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [title, phrase, demo],
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Altura fixa: o IntrinsicHeight da linha não mede a imagem.
        SizedBox(height: 180, width: double.infinity, child: image),
        const SizedBox(height: 12),
        title,
        const SizedBox(height: 8),
        phrase,
        const Spacer(),
        const SizedBox(height: 10),
        demo,
      ],
    );
  }
}
