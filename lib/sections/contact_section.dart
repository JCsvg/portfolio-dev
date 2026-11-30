import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/portfolio_models.dart';
import '../widgets/skill_icon.dart';
import '../platform/contact_action.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';

/// Seção Contato com canais diretos, botão de cópia e rodapé.
class ContactSection extends StatelessWidget {
  const ContactSection({
    super.key,
    required this.profile,
    required this.contacts,
  });

  final ProfileData profile;
  final List<ContactItem> contacts;

  Future<void> _copyValue(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copiado: $value'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 960 ? 3 : (width >= 600 ? 2 : 1);

    final rows = <List<ContactItem>>[];
    for (var i = 0; i < contacts.length; i += columns) {
      rows.add(contacts.sublist(i, (i + columns).clamp(0, contacts.length)));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Contato',
          compactSubtitle:
              'Estágio ou vaga júnior em 2027 · Londrina ou remoto',
          subtitle:
              'Aberto a oportunidades de estágio flexível ou júnior em 2027, '
              'em Londrina ou remoto.',
        ),
        const SizedBox(height: 24),
        for (var r = 0; r < rows.length; r++) ...[
          if (columns == 1)
            _ContactCard(
              item: rows[r].first,
              onOpen: () => openContact(rows[r].first),
              onCopy: rows[r].first.copyableValue == null
                  ? null
                  : () => _copyValue(context, rows[r].first.copyableValue!),
            )
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var c = 0; c < columns; c++) ...[
                    Expanded(
                      child: c < rows[r].length
                          ? _ContactCard(
                              item: rows[r][c],
                              onOpen: () => openContact(rows[r][c]),
                              onCopy: rows[r][c].copyableValue == null
                                  ? null
                                  : () => _copyValue(
                                      context,
                                      rows[r][c].copyableValue!,
                                    ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    if (c < columns - 1) const SizedBox(width: 16),
                  ],
                ],
              ),
            ),
          if (r < rows.length - 1) const SizedBox(height: 16),
        ],
        const SizedBox(height: 44),
        Divider(color: palette.border, height: 1),
        const SizedBox(height: 22),
        Wrap(
          spacing: 16,
          runSpacing: 10,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${profile.name} (${profile.shortName}) · ${profile.location}',
              style: AppTypography.mono(
                context,
                fontSize: 12,
                color: palette.textMuted,
              ),
            ),
            Text(
              'Construído em Flutter Web',
              style: AppTypography.mono(
                context,
                fontSize: 12,
                color: palette.textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ContactCard extends StatefulWidget {
  const _ContactCard({required this.item, required this.onOpen, this.onCopy});

  final ContactItem item;
  final VoidCallback onOpen;
  final VoidCallback? onCopy;

  @override
  State<_ContactCard> createState() => _ContactCardState();
}

class _ContactCardState extends State<_ContactCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Material(
      color: palette.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: _hovered ? palette.accent : palette.border),
      ),
      child: InkWell(
        key: Key('contact-${widget.item.label}'),
        onTap: widget.onOpen,
        onHover: (value) => setState(() => _hovered = value),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                children: [
                  SkillIcon(widget.item.label, size: 27),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      widget.item.label,
                      style: AppTypography.mono(
                        context,
                        fontSize: 12,
                        color: palette.accent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                widget.item.value,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              if (widget.onCopy != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: widget.onCopy,
                    tooltip: widget.item.label == 'Currículo Lattes'
                        ? 'Copiar número CNPq'
                        : 'Copiar ${widget.item.label}',
                    icon: const Icon(Icons.copy_rounded, size: 17),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
