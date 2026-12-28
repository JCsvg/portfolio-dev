import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../city/brush.dart';
import '../city/vignettes.dart';
import '../data/portfolio_data.dart';
import '../models/portfolio_models.dart';
import '../platform/contact_action.dart';
import '../theme/app_theme.dart';
import '../widgets/game_ui.dart';

const _icons = {
  'E-mail': [
    '................',
    'kkkkkkkkkkkkkkkk',
    'kwkwwwwwwwwwwkwk',
    'kwwkwwwwwwwwkwwk',
    'kwwwkwwwwwwkwwwk',
    'kwwwwkwwwwkwwwwk',
    'kwwwmwkkkkwmwwwk',
    'kwwmwwwrrwwwmwwk',
    'kwmwwwwrrwwwwmwk',
    'kmwwwwwwwwwwwwmk',
    'kkkkkkkkkkkkkkkk',
    '................',
  ],
  'GitHub': [
    'kkkkkkkkkkkkkkkk',
    'kmmmmmmmmmmmmmmk',
    'kkkkkkkkkkkkkkkk',
    'kaaaaaaaaaaaaaak',
    'kaagaaaaaaaaaaak',
    'kaaagaaaaaaaaaak',
    'kaaaagaaaaaaaaak',
    'kaaagaaaaaaaaaak',
    'kaagaaaawwwwaaak',
    'kaaaaaaaaaaaaaak',
    'kkkkkkkkkkkkkkkk',
    '................',
  ],
  'LinkedIn': [
    '................',
    '..kkkk....kkkk..',
    '.koooyk..kccccbk',
    '.koooyk..kccccbk',
    '..kkkk....kkkk..',
    '.kbbbbk..kggggk.',
    'kbbbbbbkkggggggk',
    'kbbbbbbwwggggggk',
    'kbbbbbbkkggggggk',
    'kbbbbbbk.kggggkk',
    'kkkkkkkk..kkkkk.',
    '................',
  ],
  'Currículo': [
    '...kkkkkkkk.....',
    '...kwwwwwwkk....',
    '...kwwwwwwkwk...',
    '...kwrrrrwkkkk..',
    '...kwwwwwwwwwk..',
    '...kwmmmmmmmwk..',
    '...kwwwwwwwwwk..',
    '...kwmmmmmmmwk..',
    '...kwwwwwwwwwk..',
    '...kwmmmmmwwwk..',
    '...kwwwwwwwwwk..',
    '...kkkkkkkkkkk..',
  ],
  'Currículo Lattes': [
    '................',
    '.......kk.......',
    '....kkkppkkk....',
    '.kkkppppppppkkk.',
    'kppppppppppppppk',
    '.kkkppppppppkkyk',
    '...kkkkppkkkk.yk',
    '...kppppppppk.yk',
    '...kppppppppk.yk',
    '...kkppppppkkyyy',
    '.....kkkkkk..yyy',
    '................',
  ],
};

class ContactSection extends StatefulWidget {
  const ContactSection({super.key});
  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  /// Muda quando um contato é copiado, para o cristal brilhar.
  final _copied = ValueNotifier<int>(0);

  @override
  void dispose() {
    _copied.dispose();
    super.dispose();
  }

  Future<void> _copy(ContactItem item) async {
    var message = 'Copiado!';
    try {
      await Clipboard.setData(ClipboardData(text: item.copyableValue));
      _copied.value++;
    } on PlatformException {
      message = 'Não foi possível copiar.';
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, textAlign: TextAlign.center),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          width: 280,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final wide = screen.width > 1180;
    const title = TitleBlock(
      'Ponto de salvamento',
      'Quer salvar meu contato antes de sair?',
    );
    final columns = wide
        ? 5
        : screen.width > 700
        ? 3
        : 1;
    const contacts = PortfolioData.contacts;
    final cards = Column(
      spacing: 10,
      children: [
        for (var i = 0; i < contacts.length; i += columns)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                for (var j = i; j < i + columns; j++)
                  Expanded(
                    child: j < contacts.length
                        ? _card(contacts[j])
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
    final scene = _PlazaView(_copied);
    if (wide) {
      return SizedBox(
        height: (screen.height - 52).clamp(692.0, 860.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            title,
            Expanded(child: scene),
            const SizedBox(height: 10),
            cards,
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title,
        SizedBox(height: screen.width > 700 ? 260 : 200, child: scene),
        const SizedBox(height: 10),
        cards,
      ],
    );
  }

  Widget _card(ContactItem item) {
    final p = AppPalette.of(context);
    return PixelFrame(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 2),
      child: Column(
        spacing: 4,
        children: [
          SizedBox(
            height: 48,
            child: Center(child: PixelIcon(_icons[item.label]!, size: 3)),
          ),
          Text(item.label, textAlign: TextAlign.center, style: pixel(17)),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Center(
              child: Text(
                item.value,
                textAlign: TextAlign.center,
                style: body(12.5, p.textSecondary).copyWith(height: 1.4),
              ),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: GameButton(
              item.actionLabel,
              () => openContact(item),
              key: Key('open-${item.label}'),
              small: true,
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
            onTap: () => _copy(item),
            child: InkWell(
              key: Key('copy-${item.label}'),
              onTap: () => _copy(item),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Text('Copiar', style: pixel(14, p.textSecondary)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A praça do cristal, com o personagem descansando ao lado.
class _PlazaView extends StatefulWidget {
  const _PlazaView(this.copied);
  final ValueNotifier<int> copied;

  @override
  State<_PlazaView> createState() => _PlazaViewState();
}

class _PlazaViewState extends State<_PlazaView> {
  final _time = ValueNotifier<double>(0);
  Timer? _timer;
  double _flashUntil = -1;

  @override
  void initState() {
    super.initState();
    widget.copied.addListener(_flash);
  }

  void _flash() {
    _flashUntil = _time.value + .9;
    _time.value += .001;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(const Duration(milliseconds: 60), (_) {
        final box = context.findRenderObject() as RenderBox?;
        if (box == null || !box.attached || !box.hasSize) return;
        final top = box.localToGlobal(Offset.zero).dy;
        if (top < MediaQuery.sizeOf(context).height &&
            top + box.size.height > 0) {
          _time.value += .06;
        }
      });
    }
  }

  @override
  void dispose() {
    widget.copied.removeListener(_flash);
    _timer?.cancel();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xff0b0c1c), width: 2),
      ),
      padding: const EdgeInsets.all(2),
      child: ClipRect(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _PlazaPainter(this, night(context)),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
}

class _PlazaPainter extends CustomPainter {
  _PlazaPainter(this.view, this.dark) : super(repaint: view._time);
  final _PlazaViewState view;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    // O céu cobre o alto quando o cenário é mais alto que o desenho.
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Color(dark ? 0xff1b2150 : 0xff8fcdf2),
    );
    double quarter(double v) => (v * 4).ceil() / 4;
    var k = size.width < 700
        ? (size.height / plazaHeight).ceilToDouble()
        // Sem passar de 350 pontos de largura visível, para a lua não sair.
        : quarter(
            math.max(
              size.width / plazaWidth,
              math.min(size.height / plazaHeight, size.width / 350),
            ),
          );
    k = math.max(2, k);
    canvas.translate(
      ((size.width - plazaWidth * k) / 2).roundToDouble(),
      size.height - plazaHeight * k,
    );
    canvas.scale(k);
    final brush = Brush(canvas, night: dark);
    paintPlaza(brush);
    final t = view._time.value;
    paintCrystal(brush, t, flash: t < view._flashUntil);
  }

  @override
  bool shouldRepaint(_PlazaPainter old) => old.dark != dark;
}
