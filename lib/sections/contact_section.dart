import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/portfolio_data.dart';
import '../models/portfolio_models.dart';
import '../platform/contact_action.dart';
import '../theme/app_theme.dart';
import '../widgets/game_ui.dart';
import '../widgets/skill_icon.dart';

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
    final mobile = MediaQuery.sizeOf(context).width < 840;
    final p = AppPalette.of(context);
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text('Ponto de salvamento', style: pixel(mobile ? 26 : 40)),
        Text(
          'Quer salvar meu contato antes de sair?',
          style: body(mobile ? 21 : 25),
        ),
      ],
    );
    final links = Column(
      children: [
        for (final item in PortfolioData.contacts)
          Row(
            children: [
              Expanded(
                child: TextButton(
                  key: Key('open-${item.label}'),
                  onPressed: () => openContact(item),
                  style: TextButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    foregroundColor: p.textPrimary,
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: Row(
                    spacing: 10,
                    children: [
                      SkillIcon(
                        item.label,
                        color: p.accent,
                        size: mobile ? 21 : 25,
                      ),
                      Expanded(
                        child: Text(
                          item.label == 'E-mail' ||
                                  item.url == PortfolioData.resumeFile
                              ? item.value
                              : item.label,
                          style: item.label == 'E-mail' && mobile
                              ? body(18)
                              : pixel(mobile ? 16 : 21, null, 600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                key: Key('copy-${item.label}'),
                tooltip: switch (item.label) {
                  'E-mail' => 'Copiar e-mail',
                  'Currículo Lattes' => 'Copiar código Lattes',
                  'Currículo' => 'Copiar link da pasta no Drive',
                  _ => 'Copiar link do ${item.label}',
                },
                onPressed: () => _copy(context, item),
                icon: Icon(
                  Icons.copy_rounded,
                  size: 19,
                  color: p.textSecondary,
                ),
              ),
            ],
          ),
      ],
    );
    return Panel(
      padding: EdgeInsets.all(mobile ? 14 : 32),
      child: mobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [heading, links],
            )
          : Row(
              spacing: 24,
              children: [
                Expanded(child: heading),
                Expanded(child: links),
              ],
            ),
    );
  }
}
