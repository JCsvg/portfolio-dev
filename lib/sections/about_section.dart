import 'package:flutter/material.dart';

import '../city/city_map.dart';
import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../widgets/game_ui.dart';
import '../widgets/hero_sprite.dart';

const _medal = [
  '..bbb....bbb..',
  '..bbbb..bbbb..',
  '...bbbbbbbb...',
  '....bbaabb....',
  '....kkkkkk....',
  '..kkyyyyyykk..',
  '.kyywwyyyyyyk.',
  '.kywyyyooyyyk.',
  'kyyyyyoooyyyyk',
  'kyyyoooooooyyk',
  'kyyyyoooooyyyk',
  '.kyyyooyooyyk.',
  '.kyyyyyyyyyok.',
  '..kkyyyyookk..',
  '....kkkkkk....',
];

const _bagIcons = {
  'Linguagens': [
    '................',
    '................',
    '.....k....k.....',
    '....kck..kck....',
    '...kck...kk.....',
    '..kck...kck..k..',
    '.kck....kk..kck.',
    'kck....kck...kck',
    '.kck...kk...kck.',
    '..kck.kck..kck..',
    '...kck.k..kck...',
    '....kck..kck....',
    '.....k....k.....',
    '................',
  ],
  'Frameworks/Bibliotecas': [
    '................',
    '.....kkkkkk.....',
    '.....kppppk.....',
    '.....kppppk.....',
    '.....kppppk.....',
    '.....kkkkkk.....',
    '..kkkkkk.kkkkkk.',
    '..kyyyyk.kggggk.',
    '..kyyyyk.kggggk.',
    '..kyyyyk.kggggk.',
    '..kyyyyk.kggggk.',
    '..kkkkkk.kkkkkk.',
    '................',
  ],
  'Banco de Dados': [
    '....kkkkkkkk....',
    '..kkccccccccck..',
    '.kccccccccccccck',
    '.kbbccccccccbbk.',
    '.kbbbbbbbbbbbbk.',
    '.kkkbbbbbbbbkkk.',
    '.kccckkkkkkccck.',
    '.kbbbbbbbbbbbbk.',
    '.kkkbbbbbbbbkkk.',
    '.kccckkkkkkccck.',
    '.kbbbbbbbbbbbbk.',
    '..kkbbbbbbbbkk..',
    '....kkkkkkkk....',
  ],
  'Ferramentas': [
    '.........kkkk...',
    '........kmwwk...',
    '.......kmwk..k..',
    '.......kmwk.kmk.',
    '.......kmwwkmwk.',
    '......kmwwwwwk..',
    '.....kmwwwkkk...',
    '....kmwwk.......',
    '...kmwwk........',
    '..kooook........',
    '.koooyk.........',
    '.kooyk..........',
    '..kkk...........',
  ],
  'Testes e CI/CD': [
    '.....kkkkkk.....',
    '......kwwk......',
    '......kwwk......',
    '......kwwk......',
    '.....kwwwwk.....',
    '....kwwwwwwk....',
    '....kggggggk....',
    '...kgggwggggk...',
    '...kggwgggggk...',
    '..kggggggggwgk..',
    '..kgggggggggggk.',
    '..kkkkkkkkkkkkk.',
    '................',
  ],
  'Conceitos': [
    '.....kkkkkk.....',
    '...kkyyyyyykk...',
    '..kyywwyyyyyyk..',
    '..kywyyyyyyyyk..',
    '.kyywyyyyyyyyyk.',
    '.kyyyyyyyyyyyyk.',
    '..kyyyoyyoyyyk..',
    '..kyyyyooyyyyk..',
    '...kyyyooyyyk...',
    '....kyyooyyk....',
    '.....kkkkkk.....',
    '.....kmmmmk.....',
    '.....kkkkkk.....',
    '......kkkk......',
  ],
};

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final screen = MediaQuery.sizeOf(context).height;
    final card = PixelFrame(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: const _Card(),
    );
    const about = PixelFrame(
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: _About(),
    );
    final skills = PixelFrame(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: _Skills(columns: width <= 700 ? 1 : 2, grow: width > 1180),
    );
    const title = TitleBlock('Ficha do personagem', 'Quem está jogando.');
    if (width > 1180) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (screen - 52).clamp(692.0, 860.0) - 76,
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  SizedBox(width: 300, child: card),
                  const Expanded(flex: 82, child: about),
                  Expanded(flex: 130, child: skills),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        title,
        if (width > 700)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              SizedBox(width: 300, child: card),
              const Expanded(child: about),
            ],
          )
        else ...[
          card,
          about,
        ],
        skills,
      ],
    );
  }
}

/// O personagem que vira e os dados dele.
class _Card extends StatefulWidget {
  const _Card();
  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> {
  Facing _facing = Facing.front;

  @override
  Widget build(BuildContext context) {
    const profile = PortfolioData.profile;
    final p = AppPalette.of(context);
    final data = [
      ('Nome', '${profile.name} (${profile.shortName})'),
      ('Classe', profile.roleHeadline),
      ('Formação', 'Ciência da Computação (UEL)\nMestrando em CC (UEL)'),
      ('Cidade', profile.location),
      ('Guilda', PortfolioData.experiences[2].role),
    ];
    Widget view(Facing facing, String label) => Semantics(
      button: true,
      selected: _facing == facing,
      child: Material(
        color: _facing == facing ? selectedGold : const Color(0xbf0c0e22),
        child: InkWell(
          key: Key('view-${facing.name}'),
          onTap: () => setState(() => _facing = facing),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(
              label,
              style: pixel(13, _facing == facing ? ink : Colors.white),
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.only(top: 2, bottom: 6),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xff0b0c1c), width: 2),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xff2c356e),
                Color(0xff2c356e),
                Color(0xff1a2148),
                Color(0xff1a2148),
              ],
              stops: [0, .78, .78, 1],
            ),
          ),
          child: Column(
            children: [
              Semantics(
                image: true,
                label: 'Personagem em pixel art',
                child: CustomPaint(
                  painter: const _ShadowPainter(),
                  child: HeroSprite(
                    key: const Key('card-hero'),
                    width: 256,
                    facing: _facing,
                  ),
                ),
              ),
              Semantics(
                label: 'Virar o personagem',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 4,
                  children: [
                    view(Facing.front, 'Frente'),
                    view(Facing.side, 'Lado'),
                    view(Facing.back, 'Costas'),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final (label, value) in data)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 7),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: p.border, width: 2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                SizedBox(
                  width: 82,
                  child: Text(label, style: pixel(13, p.textSecondary)),
                ),
                Expanded(
                  child: Text(value, style: body(14).copyWith(height: 1.4)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ShadowPainter extends CustomPainter {
  const _ShadowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    final paint = Paint()
      ..color = const Color(0x73080818)
      ..isAntiAlias = false;
    canvas.drawRect(const Rect.fromLTWH(19, 59, 26, 4), paint);
    canvas.drawRect(const Rect.fromLTWH(22, 58, 20, 6), paint);
  }

  @override
  bool shouldRepaint(_ShadowPainter old) => false;
}

/// Quem ele é e as conquistas.
class _About extends StatelessWidget {
  const _About();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final courses = PortfolioData.educationItems[2].highlights;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final text in const [
          'Concluí Ciência da Computação na UEL em dezembro de 2026, com um TCC de diretrizes de IHC para jogos de RPG. No mestrado, continuo essa pesquisa.',
          'Nas horas livres, procuro criar e estudar alguns jogos e estudar game design.',
        ])
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Text(text, style: body(16.5).copyWith(height: 1.6)),
          ),
        const SizedBox(height: 6),
        Text('Conquistas', style: pixel(18)),
        const SizedBox(height: 8),
        for (final (i, name) in const [
          'Flutter (Udemy)',
          'Docker (Udemy)',
          'MySQL (Udemy)',
        ].indexed)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            constraints: const BoxConstraints(minHeight: 96),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: p.surfaceAlt,
              border: const Border(
                left: BorderSide(color: selectedGold, width: 4),
              ),
            ),
            child: Row(
              spacing: 10,
              children: [
                const SizedBox(
                  width: 44,
                  child: Center(child: PixelIcon(_medal, size: 40 / 14)),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: pixel(15)),
                      Text(
                        courses[i],
                        style: body(
                          13,
                          p.textSecondary,
                        ).copyWith(height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Habilidades em seis blocos, como um inventário.
class _Skills extends StatelessWidget {
  const _Skills({required this.columns, required this.grow});
  final int columns;

  /// Ocupa a altura da ficha (tela larga).
  final bool grow;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final light = !night(context);
    const groups = PortfolioData.skillCategories;
    Widget item(String text) => Container(
      padding: const EdgeInsets.all(1),
      color: light ? const Color(0xffe3eef8) : p.border,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        decoration: BoxDecoration(
          color: p.background,
          border: Border.all(
            color: light ? const Color(0xff9dbbd8) : const Color(0xff090b1a),
          ),
        ),
        child: Text(text, style: body(14.5).copyWith(height: 1.2)),
      ),
    );
    Widget bag(int i) {
      final group = groups[i];
      return Container(
        key: Key('bag-$i'),
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 7),
        decoration: BoxDecoration(
          border: Border.all(color: p.border, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Row(
              spacing: 8,
              children: [
                SizedBox(
                  width: 32,
                  height: 32,
                  child: Center(child: PixelIcon(_bagIcons[group.title]!)),
                ),
                Expanded(child: Text(group.title, style: pixel(14))),
              ],
            ),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [for (final skill in group.skills) item(skill)],
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text('Habilidades', style: pixel(18)),
        // Cada fileira cresce na proporção do que guarda.
        for (var i = 0; i < groups.length; i += columns)
          _fill(
            const [150, 100, 115][i ~/ 2 % 3],
            Row(
              crossAxisAlignment: grow
                  ? CrossAxisAlignment.stretch
                  : CrossAxisAlignment.start,
              spacing: 8,
              children: [
                for (var j = i; j < i + columns; j++) Expanded(child: bag(j)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _fill(int flex, Widget row) {
    if (!grow) return row;
    return Flexible(flex: flex, fit: FlexFit.tight, child: row);
  }
}
