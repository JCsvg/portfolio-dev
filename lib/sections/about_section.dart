import 'package:flutter/material.dart';

import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';

/// Seção Sobre com resumo pessoal e grade 2x2 de métricas concretas.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.profile, required this.metrics});

  final ProfileData profile;
  final List<MetricItem> metrics;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 960;
    final isSmallMobile = width < 560;

    final bioCard = Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < profile.aboutParagraphs.length; i++) ...[
            Text(
              profile.aboutParagraphs[i],
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: palette.textSecondary, height: 1.65),
            ),
            if (i < profile.aboutParagraphs.length - 1)
              const SizedBox(height: 16),
          ],
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _FactTag(label: 'Base: ${profile.location}'),
              const _FactTag(label: 'SO diário: Arch Linux (Omarchy)'),
              const _FactTag(label: 'Meta 2027: Mestrado + estágio ou júnior'),
            ],
          ),
        ],
      ),
    );

    final metricsGrid = _MetricsGrid(
      metrics: metrics,
      singleColumn: isSmallMobile,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Sobre',
          compactSubtitle: 'Minha trajetória na UEL',
          subtitle:
              'Trajetória na UEL combinando sistemas web, aplicativos móveis, '
              'bancos relacionais e pesquisa em compiladores.',
        ),
        const SizedBox(height: 28),
        if (isDesktop)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 6, child: bioCard),
                const SizedBox(width: 24),
                Expanded(flex: 5, child: metricsGrid),
              ],
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [bioCard, const SizedBox(height: 20), metricsGrid],
          ),
      ],
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({required this.metrics, required this.singleColumn});

  final List<MetricItem> metrics;
  final bool singleColumn;

  @override
  Widget build(BuildContext context) {
    if (singleColumn) {
      return Column(
        children: [
          for (var i = 0; i < metrics.length; i++) ...[
            _MetricCard(item: metrics[i]),
            if (i < metrics.length - 1) const SizedBox(height: 14),
          ],
        ],
      );
    }

    final rows = <List<MetricItem>>[];
    for (var i = 0; i < metrics.length; i += 2) {
      rows.add(metrics.sublist(i, (i + 2).clamp(0, metrics.length)));
    }

    return Column(
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _MetricCard(item: rows[r][0])),
                const SizedBox(width: 14),
                Expanded(
                  child: rows[r].length > 1
                      ? _MetricCard(item: rows[r][1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          if (r < rows.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.item});

  final MetricItem item;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            item.value,
            style: AppTypography.mono(
              context,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: palette.accent,
            ),
          ),
          const SizedBox(height: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.detail,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: palette.textSecondary, height: 1.4),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FactTag extends StatelessWidget {
  const _FactTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.border),
      ),
      child: Text(
        label,
        style: AppTypography.mono(
          context,
          fontSize: 11.5,
          color: palette.textSecondary,
        ),
      ),
    );
  }
}
