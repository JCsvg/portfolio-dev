import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/portfolio_data.dart';
import '../platform/download_resume.dart';
import '../theme/app_theme.dart';

/// Visão direta, sem mapa: currículo, projetos com links e onde cada
/// tecnologia aparece.
class RecruiterView extends StatelessWidget {
  const RecruiterView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    // Primeiro o que dá para abrir na hora.
    final projects = [
      ...PortfolioData.projects.where((e) => e.liveUrl != null),
      ...PortfolioData.projects.where((e) => e.liveUrl == null),
    ];
    final skills = [
      for (final category in PortfolioData.skillCategories)
        for (final skill in category.skills)
          (
            skill,
            [
              for (final project in PortfolioData.projects)
                if (project.techStack.any(
                  (t) =>
                      t == skill ||
                      t.startsWith('$skill ') ||
                      (skill == 'Rails' && t == 'Ruby on Rails') ||
                      (skill == 'Ruby' && t == 'Ruby on Rails') ||
                      (skill == 'Pytest' && t == 'pytest') ||
                      (skill == 'Pygame' && t == 'pygame'),
                ))
                  project.title,
            ],
          ),
    ].where((s) => s.$2.isNotEmpty);
    void open(String url) => launchUrl(Uri.parse(url));
    Widget link(String label, String url) => TextButton(
      onPressed: () => open(url),
      child: Text(label, style: pixel(17, p.textPrimary)),
    );
    return Scaffold(
      appBar: AppBar(
        backgroundColor: p.surface,
        title: Text('Modo recrutador', style: pixel(22)),
      ),
      body: SelectionArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${PortfolioData.profile.name} · ${PortfolioData.profile.roleHeadline}',
                      style: pixel(24),
                    ),
                    Text(PortfolioData.profile.availabilityLabel),
                    Wrap(
                      spacing: 4,
                      children: [
                        TextButton(
                          onPressed: downloadResume,
                          child: Text('Currículo (PDF)', style: pixel(17)),
                        ),
                        link('GitHub', PortfolioData.profile.githubUrl),
                        link('LinkedIn', PortfolioData.profile.linkedinUrl),
                        link('E-mail', 'mailto:${PortfolioData.profile.email}'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('Projetos', style: pixel(22)),
                    for (final project in projects)
                      Container(
                        key: Key('recruiter-${project.id}'),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: p.border, width: 2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(project.title, style: pixel(19)),
                            Text(
                              '${project.subtitle}. ${project.techStack.join(', ')}.',
                              style: body(19, p.textSecondary),
                            ),
                            Wrap(
                              children: [
                                if (project.liveUrl case final url?)
                                  link('Demo', url),
                                if (project.repoUrl case final url?)
                                  link('Código', url),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),
                    Text('Onde usei cada tecnologia', style: pixel(22)),
                    for (final (skill, used) in skills)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('$skill: ${used.join(', ')}.'),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void openRecruiter(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const RecruiterView()));
