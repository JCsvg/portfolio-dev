import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/portfolio_data.dart';
import '../models/portfolio_models.dart';
import '../platform/contact_action.dart';
import '../theme/app_theme.dart';
import '../widgets/game_ui.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  Future<void> _copy(BuildContext context, ContactItem item) async {
    var message = 'Copiado!';
    try {
      await Clipboard.setData(ClipboardData(text: item.copyableValue));
    } on PlatformException {
      message = 'Não foi possível copiar.';
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TitleBlock(
          'Ponto de salvamento',
          'Quer salvar meu contato antes de sair?',
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              for (final item in PortfolioData.contacts) ...[
                Divider(height: 1, thickness: 1, color: p.border),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    spacing: 12,
                    children: [
                      Expanded(
                        child: InkWell(
                          key: Key('open-${item.label}'),
                          onTap: () => openContact(item),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              item.label == 'E-mail' ||
                                      item.url == PortfolioData.resumeFile
                                  ? item.value
                                  : item.label,
                              style: item.label == 'E-mail'
                                  // O "@" da Pixelify não se lê.
                                  ? body(16)
                                  : pixel(16),
                            ),
                          ),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: switch (item.label) {
                          'E-mail' => 'Copiar e-mail',
                          'Currículo Lattes' => 'Copiar código Lattes',
                          'Currículo' => 'Copiar link da pasta no Drive',
                          _ => 'Copiar link do ${item.label}',
                        },
                        excludeSemantics: true,
                        onTap: () => _copy(context, item),
                        child: InkWell(
                          key: Key('copy-${item.label}'),
                          onTap: () => _copy(context, item),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Text(
                              'Copiar',
                              style: pixel(15, p.textSecondary),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
