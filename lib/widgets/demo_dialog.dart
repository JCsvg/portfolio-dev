import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/portfolio_models.dart';
import '../platform/embedded_demo.dart';
import '../theme/app_theme.dart';

/// Abre a demo publicada dentro do portfólio.
Future<void> showDemo(BuildContext context, ProjectItem project) => showDialog(
  context: context,
  builder: (context) => Dialog(
    insetPadding: const EdgeInsets.all(12),
    constraints: const BoxConstraints(maxWidth: 1200),
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(project.title, style: pixel(19))),
              IconButton(
                tooltip: 'Abrir em outra aba',
                onPressed: () => launchUrl(Uri.parse(project.liveUrl!)),
                icon: const Icon(Icons.open_in_new),
              ),
              IconButton(
                tooltip: 'Fechar demo',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          Expanded(child: embeddedDemo(project.liveUrl!)),
        ],
      ),
    ),
  ),
);
