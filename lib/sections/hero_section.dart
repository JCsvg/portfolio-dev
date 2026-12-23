import 'package:flutter/material.dart';

import '../data/portfolio_data.dart';
import '../platform/download_resume.dart';
import '../theme/app_theme.dart';
import '../widgets/game_ui.dart';
import '../widgets/recruiter.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.explore});
  final VoidCallback explore;
  @override
  Widget build(BuildContext context) {
    const profile = PortfolioData.profile;
    final small = MediaQuery.sizeOf(context).width < 760;
    final actions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        GameButton('Começar a explorar', explore, primary: true),
        const GameButton('Baixar currículo', downloadResume),
        GameButton('Modo recrutador', () => openRecruiter(context)),
      ],
    );
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Text(
          'Olá! Sou mestrando em Ciência da Computação na UEL. Construo aplicações web e mobile, do banco de dados à tela que o usuário vê.',
          style: body(small ? 21 : 23),
        ),
        Text(profile.availabilityLabel, style: body(small ? 21 : 23)),
      ],
    );
    final title = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          child: Text(
            profile.name,
            key: const Key('hero-name'),
            style: pixel(small ? 46 : 104, Colors.white).copyWith(
              height: 1.05,
              shadows: small
                  ? null
                  : [
                      for (final offset in const [
                        Offset(-4, 0),
                        Offset(4, 0),
                        Offset(0, -4),
                        Offset(0, 4),
                        Offset(8, 8),
                      ])
                        Shadow(color: ink, offset: offset),
                    ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          color: ink,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(
            profile.roleHeadline,
            style: pixel(small ? 21 : 26, Colors.white, 400),
          ),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: ink,
            border: Border.all(color: AppPalette.of(context).border, width: 4),
          ),
          child: Column(
            children: [
              SizedBox(
                height: small ? 160 : null,
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: 1216,
                    height: 320,
                    child: Stack(
                      children: [
                        const _City(),
                        if (!small)
                          Positioned(top: 22, left: 0, right: 0, child: title),
                      ],
                    ),
                  ),
                ),
              ),
              if (small)
                Padding(padding: const EdgeInsets.all(12), child: title),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Panel(
          padding: EdgeInsets.symmetric(
            horizontal: small ? 16 : 28,
            vertical: 22,
          ),
          child: small
              ? Column(spacing: 20, children: [intro, actions])
              : Row(
                  spacing: 30,
                  children: [
                    Expanded(child: intro),
                    SizedBox(width: 250, child: actions),
                    const Icon(Icons.arrow_drop_down, size: 34),
                  ],
                ),
        ),
      ],
    );
  }
}

class _City extends StatefulWidget {
  const _City();
  @override
  State<_City> createState() => _CityState();
}

class _CityState extends State<_City> with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _clock,
      child: sprite(night(context) ? 'night' : 'day', 1216, 320),
      builder: (context, bg) {
        final t = (_clock.value * 600).floor() / 10;
        return Stack(
          children: [
            bg!,
            for (final (x, y) in [(48.0, 24.0), (920.0, 72.0), (320.0, 46.0)])
              Positioned(
                left: ((x + 160 - t * 24) % 1440).floorToDouble() - 160,
                top: y,
                child: sprite(
                  y == 24 ? 'cloud' : 'cloud2',
                  y == 24 ? 160 : 112,
                  y == 24 ? 32 : 24,
                ),
              ),
            for (final (x, y) in [
              (145.0, 94.0),
              (174.0, 110.0),
              (900.0, 100.0),
            ])
              Positioned(
                left: (x + t * 64) % 1280 - 32,
                top: y,
                child: sprite(
                  (t * 5).floor().isEven ? 'bird' : 'wings',
                  20,
                  12,
                ),
              ),
            Positioned(
              left: (414 + t * 44) % 1320 - 60,
              top: 200,
              child: sprite(
                'jc-side${[0, 1, 0, 2][(t * 8).floor() % 4]}',
                54,
                66,
              ),
            ),
            Positioned(
              left: 1260 - (440 + t * 144) % 1440,
              top: 250,
              child: sprite((t * 7).floor().isEven ? 'bus' : 'wheels', 136, 60),
            ),
          ],
        );
      },
    ),
  );
}
