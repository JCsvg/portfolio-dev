import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';

/// Card estilo janela de editor exibindo o resumo do perfil em código Dart.
class DevCodeCard extends StatefulWidget {
  const DevCodeCard({
    super.key,
    required this.lines,
    required this.email,
  });

  final List<CodeLineData> lines;
  final String email;

  @override
  State<DevCodeCard> createState() => _DevCodeCardState();
}

class _DevCodeCardState extends State<DevCodeCard> {
  bool _copied = false;

  Future<void> _copyEmail() async {
    await Clipboard.setData(ClipboardData(text: widget.email));
    if (!mounted) return;
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('E-mail copiado: ${widget.email}'),
        duration: const Duration(seconds: 2),
      ),
    );
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _copied = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final codeBg = palette.codeBg;

    return Container(
      decoration: BoxDecoration(
        color: codeBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF161B22),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(17),
              ),
              border: Border(
                bottom: BorderSide(
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            child: Row(
              children: [
                const _WindowDot(color: Color(0xFFFF5F56)),
                const SizedBox(width: 7),
                const _WindowDot(color: Color(0xFFFFBD2E)),
                const SizedBox(width: 7),
                const _WindowDot(color: Color(0xFF27C93F)),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'profile.dart',
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.mono(
                      context,
                      fontSize: 12,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _copyEmail,
                  style: TextButton.styleFrom(
                    foregroundColor: _copied
                        ? const Color(0xFF34D399)
                        : const Color(0xFFCBD5E1),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                  icon: Icon(
                    _copied ? Icons.check_rounded : Icons.copy_rounded,
                    size: 14,
                  ),
                  label: Text(
                    _copied ? 'Copiado' : 'Copiar e-mail',
                    style: AppTypography.mono(
                      context,
                      fontSize: 11,
                      color: _copied
                          ? const Color(0xFF34D399)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < widget.lines.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 24,
                          child: Text(
                            '${i + 1}',
                            style: AppTypography.mono(
                              context,
                              fontSize: 12.5,
                              color: const Color(0xFF475569),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _HighlightedLine(
                            line: widget.lines[i],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WindowDot extends StatelessWidget {
  const _WindowDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _HighlightedLine extends StatelessWidget {
  const _HighlightedLine({required this.line});

  final CodeLineData line;

  @override
  Widget build(BuildContext context) {
    final text = line.text;
    final key = line.highlightKey;
    final baseStyle = AppTypography.mono(
      context,
      fontSize: 13,
      height: 1.45,
      color: const Color(0xFFE2E8F0),
    );

    if (key == null) {
      final keywordEnd = text.startsWith('final ') ? 5 : 0;
      if (keywordEnd > 0) {
        return RichText(
          text: TextSpan(
            style: baseStyle,
            children: [
              TextSpan(
                text: 'final',
                style: baseStyle.copyWith(color: const Color(0xFF38BDF8)),
              ),
              TextSpan(text: text.substring(keywordEnd)),
            ],
          ),
        );
      }
      return Text(text, style: baseStyle);
    }

    final colonIdx = text.indexOf(':');
    if (colonIdx == -1) {
      return Text(text, style: baseStyle);
    }

    final keyPart = text.substring(0, colonIdx + 1);
    final valuePart = text.substring(colonIdx + 1);

    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: [
          TextSpan(
            text: keyPart,
            style: baseStyle.copyWith(color: const Color(0xFF38BDF8)),
          ),
          TextSpan(
            text: valuePart,
            style: baseStyle.copyWith(color: const Color(0xFF34D399)),
          ),
        ],
      ),
    );
  }
}
