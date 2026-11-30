import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';

class ProfileTerminal extends StatefulWidget {
  const ProfileTerminal({super.key, required this.profile});
  final ProfileData profile;

  @override
  State<ProfileTerminal> createState() => _ProfileTerminalState();
}

class _ProfileTerminalState extends State<ProfileTerminal> {
  static const _promptBlue = Color(0xFF74B5FF);
  static const _textBlue = Color(0xFFB5DAFF);
  static const _paper = Color(0xFFF0EBFA);
  Timer? _timer;
  int _visible = 0;
  bool _erasing = false;

  List<(String, Color)> get _lines => [
    ('❯ ', _promptBlue),
    (widget.profile.heroSummary, _textBlue),
  ];

  int get _length => _lines.fold(0, (sum, part) => sum + part.$1.length);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      _visible = _length;
      _erasing = true;
    } else if (TickerMode.valuesOf(context).enabled) {
      _schedule();
    }
  }

  void _schedule() {
    final delay = _visible == _length ? 6000 : (_erasing ? 24 : 36);
    _timer = Timer(Duration(milliseconds: delay), () {
      setState(() {
        if (_visible == _length) _erasing = true;
        if (_visible == 0) _erasing = false;
        _visible = (_visible + (_erasing ? -2 : 1)).clamp(0, _length);
      });
      _schedule();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parts = _lines;
    final transcript = parts.map((part) => part.$1).join();
    var remaining = _visible;
    final spans = <InlineSpan>[];
    for (final (line, color) in parts) {
      if (remaining <= 0) break;
      final count = math.min(remaining, line.length);
      spans.add(
        TextSpan(
          text: line.substring(0, count),
          style: TextStyle(color: color),
        ),
      );
      remaining -= count;
    }
    spans.add(
      const TextSpan(
        text: '▍',
        style: TextStyle(color: _promptBlue),
      ),
    );
    final palette = AppPalette.of(context);
    return Semantics(
      label: 'Terminal. $transcript',
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 300),
          decoration: BoxDecoration(
            color: const Color(0xFF131B27),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xFF212D3E),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                ),
                child: Row(
                  children: [
                    for (final color in [
                      const Color(0xFFE1A4A2),
                      const Color(0xFFE0C698),
                      _promptBlue,
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 5),
                        child: Icon(Icons.circle, color: color, size: 8),
                      ),
                    const Spacer(),
                    Text(
                      'Terminal',
                      style: AppTypography.mono(
                        context,
                        fontSize: 12,
                        color: _paper,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.terminal, size: 16, color: _textBlue),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${widget.profile.terminalPrompt.split(':').first}   ~/portfólio",
                      style: AppTypography.mono(
                        context,
                        fontSize: 13,
                        color: _promptBlue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Stack(
                      children: [
                        Visibility(
                          visible: false,
                          maintainState: true,
                          maintainAnimation: true,
                          maintainSize: true,
                          child: Text(
                            '$transcript▍',
                            style: AppTypography.mono(
                              context,
                              fontSize: 15,
                              height: 1.72,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        Text.rich(
                          TextSpan(children: spans),
                          style: AppTypography.mono(
                            context,
                            fontSize: 15,
                            height: 1.72,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
