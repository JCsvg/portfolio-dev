import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_jc/app.dart';
import 'package:portfolio_jc/data/portfolio_data.dart';
import 'package:portfolio_jc/models/world.dart';
import 'package:portfolio_jc/widgets/project_card.dart';
import 'package:portfolio_jc/widgets/map_scene.dart';
import 'package:portfolio_jc/widgets/game_ui.dart';
import 'package:portfolio_jc/widgets/project_gallery.dart';
import 'package:portfolio_jc/widgets/world_map.dart';
import 'package:portfolio_jc/widgets/console_portrait.dart';
import 'package:portfolio_jc/widgets/pixel_loop.dart';
import 'package:portfolio_jc/widgets/skill_icon.dart';
import 'package:portfolio_jc/widgets/hero_act.dart';
import 'package:portfolio_jc/widgets/orrery.dart';
import 'package:portfolio_jc/widgets/recruiter.dart';

Future<void> load(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(const PortfolioApp());
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    for (final (family, file) in [
      ('Pixelify', 'PixelifySans'),
      ('VT323', 'VT323'),
    ]) {
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
    }
  });

  test(
    'Cada projeto tem uma parada. Todas as rotas ficam sobre as estradas',
    () {
      expect(
        places.keys.toSet(),
        PortfolioData.projects.map((p) => p.id).toSet(),
      );
      for (final a in places.values) {
        for (final b in places.values) {
          final route = Walk.between(a.stop, b.stop);
          expect(route.at(0).position, a.stop);
          expect(route.at(1).position, b.stop);
          for (int i = 1; i < route.points.length; i++) {
            expect(
              roads.any((road) {
                for (int j = 1; j < road.length; j++) {
                  if (onSegment(route.points[i - 1], road[j - 1], road[j]) &&
                      onSegment(route.points[i], road[j - 1], road[j])) {
                    return true;
                  }
                }
                return false;
              }),
              isTrue,
            );
          }
        }
      }
    },
  );
  test('Mudar o destino na ponte mantém os pés na trilha', () {
    final path = Walk.between(places['mobicode']!.stop, places['sdwb']!.stop);
    const bridge = Offset(720, 295);
    expect(
      path.points,
      containsAllInOrder([const Offset(720, 244), const Offset(720, 360)]),
    );
    final next = Walk.between(bridge, places['cinetela']!.stop);
    expect(next.at(0).position, bridge);
    expect(next.points[1], const Offset(720, 360));
    expect(next.at(.01).position.dx, 720);
  });
  test('A torre tem uma entrada e quatro andares, inclusive na volta', () {
    final up = Walk.between(towerDoor, towerRoof);
    final down = Walk.between(towerRoof, towerDoor);
    List<int> sequence(Walk w) {
      final floors = <int>[];
      for (int i = 0; i <= 100; i++) {
        final floor = towerFloor(w.at(i / 100).position);
        if (floors.isEmpty || floors.last != floor) floors.add(floor);
      }
      return floors;
    }

    expect(sequence(up), [-1, 0, 1, 2, 3, -1]);
    expect(sequence(down), [-1, 3, 2, 1, 0, -1]);
    for (final place in places.values.where((p) => p.stop != towerRoof)) {
      expect(
        Walk.between(place.stop, towerRoof).points,
        containsAllInOrder([towerDoor, towerRoof]),
      );
      final halfway = up.at(.5).position;
      final back = Walk.between(halfway, place.stop);
      expect(back.points.first, halfway);
      expect(back.points[1], towerDoor);
    }
  });
  testWidgets(
    'Personagem entra na torre, acende cada andar e chega ao planeta',
    (tester) async {
      Future<void> show(String id) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorldMap(
              selected: id,
              matches: places.keys.toSet(),
              onSelect: (_) {},
            ),
          ),
        ),
      );
      await show('alpr');
      await show('sistema-solar');
      final hero = find.byKey(const Key('map-hero'));
      expect(hero, findsOneWidget);
      final lit = <int>{};
      var doorOpened = false, wentIn = false;
      final heroImage = find.descendant(of: hero, matching: find.byType(Image));
      final state = tester.state(heroImage);
      for (int i = 0; i < 80; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        final position = tester
            .widget<Observatory>(find.byType(Observatory))
            .position;
        final ground = towerPassage(towerDoor, position);
        doorOpened |= ground.open == 1;
        // O mesmo elemento do começo ao fim da porta, sem piscar.
        if (towerFloor(position) < 0 && hero.evaluate().isNotEmpty) {
          if (!insideTower(position) || towerProgress(position) < .16) {
            expect(tester.state(heroImage), same(state));
          }
        }
        // Entrando: ele sobe o degrau para dentro, nunca afunda no chão.
        if (insideTower(position) && ground.inside > 0 && ground.inside < 1) {
          wentIn = true;
          final feet = tester.getRect(hero).bottom;
          final threshold = tester.getTopLeft(find.byType(WorldMap)).dy;
          final scale = tester.getSize(find.byType(WorldMap)).width / 1216;
          expect(feet, lessThanOrEqualTo(threshold + 560 * scale + 1));
        }
        if (insideTower(position) && towerFloor(position) >= 0) {
          lit.add(towerFloor(position));
          expect(hero, findsNothing);
        }
      }
      expect(doorOpened, isTrue);
      expect(wentIn, isTrue);
      expect(lit.toList(), [0, 1, 2, 3]);
      expect(hero, findsOneWidget);
      expect(
        tester.widget<Observatory>(find.byType(Observatory)).position,
        towerRoof,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('Diário, formação e categorias da ficha', (tester) async {
    await load(tester, 1280);
    expect(find.text('Estágio no Dep de CC - UEL'), findsOneWidget);
    await tap(tester, find.text('Estágio no Dep de CC - UEL'));
    expect(find.textContaining('desenvolvimento full stack'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('mission-4')),
        matching: find.text('Concluída'),
      ),
      findsOneWidget,
    );
    expect(find.text('Concluída'), findsNWidgets(4));
    expect(
      find.text('Ciência da Computação (UEL)\nMestrando em CC (UEL)'),
      findsOneWidget,
    );
    for (final category in PortfolioData.skillCategories) {
      expect(find.text(category.title), findsOneWidget);
    }
    expect(find.text('Práticas'), findsNothing);
    expect(find.text('Conquistas'), findsOneWidget);
  });
  testWidgets('Tema, ficha, mapa, miniaturas e missão da Eldorado', (
    tester,
  ) async {
    await load(tester, 1280);
    expect(find.text('Dev Full Stack Jr'), findsNWidgets(2));
    expect(find.text('Guilda'), findsOneWidget);
    await tap(tester, find.byKey(const Key('theme-toggle-button')));
    expect(find.text('Modo noite'), findsOneWidget);
    await tap(tester, find.text('Começar a explorar'));
    expect(find.byType(WorldMap), findsOneWidget);
    expect(find.text('Mapa do mundo').hitTestable(), findsOneWidget);
    for (final id in places.keys) {
      await tap(tester, find.byKey(Key('project-$id')));
      final preview = find.byType(ProjectPreview);
      final project = tester.widget<ProjectPreview>(preview).project;
      expect(project.id, id);
      final badge = find.descendant(
        of: preview,
        matching: find.byType(StatusBadge),
      );
      expect(tester.widget<StatusBadge>(badge).status, project.status);
      if (id == 'sdwb') {
        expect(
          find.descendant(
            of: preview,
            matching: find.text('Torre dos Sistemas'),
          ),
          findsOneWidget,
        );
        expect(places[id]!.stop.dy, greaterThan(360));
      }
    }
    await tap(tester, find.byKey(const Key('tower-entrance')));
    expect(
      tester.widget<WorldMap>(find.byType(WorldMap)).selected,
      'sistema-solar',
    );
    await tap(tester, find.byKey(const Key('project-cinetela')));
    await tap(tester, find.byTooltip('Imagem 3 de 4'));
    expect(find.text('Escolha de assentos'), findsOneWidget);
    await tap(tester, find.text('Estágio na Eldorado'));
    expect(find.textContaining('Otimização de Código'), findsOneWidget);
    expect(find.textContaining('SMR'), findsOneWidget);
    expect(find.textContaining('Pesquisa em otimização'), findsNothing);
  });
  testWidgets('Pesquisa com /, filtro de tecnologia e limpeza', (tester) async {
    await load(tester, 1280);
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await tester.pumpAndSettle();
    final search = find.byType(TextField);
    expect(tester.widget<TextField>(search).focusNode!.hasFocus, isTrue);
    expect(search.hitTestable(), findsOneWidget);
    await tester.enterText(search, '  POSTGRESQL ');
    await tester.pumpAndSettle();
    Set<String> matches() =>
        tester.widget<WorldMap>(find.byType(WorldMap)).matches;
    expect(matches(), hasLength(6));
    await tap(tester, find.byKey(const Key('tool-React')));
    expect(matches(), {'cinetela', 'ensalamento'});
    await tester.enterText(search, 'opencv');
    await tester.pumpAndSettle();
    expect(find.text('Nenhum projeto encontrado.'), findsOneWidget);
    await tap(tester, find.text('Limpar filtros'));
    expect(matches(), hasLength(PortfolioData.projects.length));
    await tester.enterText(search, 'cubo magico');
    await tester.pumpAndSettle();
    expect(matches(), {'cubix'});
    await tester.enterText(search, 'tracos participantes');
    await tester.pumpAndSettle();
    expect(matches(), {'sdwb'});
  });
  for (final width in [320, 360, 390, 760, 900, 960, 1024, 1440]) {
    testWidgets('Sem estouro a $width px', (tester) async {
      await load(tester, width.toDouble());
      expect(tester.takeException(), isNull);
      if (width >= 760) return;
      await tap(tester, find.byKey(const Key('mobile-menu-button')));
      await tester.tap(find.text('Mapa').last);
      await tester.pumpAndSettle();
      expect(find.text('Mapa do mundo').hitTestable(), findsOneWidget);
      await tap(tester, find.byKey(const Key('project-pizzaria')));
      await tap(tester, find.byTooltip('Imagem 3 de 3'));
      expect(find.text('Montagem no celular'), findsOneWidget);
      await tap(tester, find.byKey(const Key('project-ensalamento')));
      expect(find.text('Montagem no celular'), findsNothing);
      expect(find.text('Grade gerada'), findsOneWidget);
      await tap(tester, find.byKey(const Key('project-ensalamento')));
      expect(find.byType(ProjectPreview), findsNothing);
      await tap(tester, find.text('Estágio na Eldorado'));
      expect(find.textContaining('SMR'), findsOneWidget);
    });
  }
  testWidgets('SDWB fica em Sistemas com status ao lado da região no celular', (
    tester,
  ) async {
    await load(tester, 390);
    await tap(tester, find.byKey(const Key('project-sdwb')));
    final preview = find.byType(ProjectPreview);
    final region = find.descendant(
      of: preview,
      matching: find.text('Torre dos Sistemas'),
    );
    final badge = find.descendant(
      of: preview,
      matching: find.text('Concluído'),
    );
    expect(tester.getCenter(region).dy, closeTo(tester.getCenter(badge).dy, 1));
    expect(tester.getCenter(region).dx, lessThan(tester.getCenter(badge).dx));
  });
  testWidgets('Cubix na lista e no mapa, com demo, código e cubo na mão', (
    tester,
  ) async {
    await load(tester, 390);
    await tap(tester, find.byKey(const Key('project-cubix')));
    final card = tester.widget<ProjectPreview>(find.byType(ProjectPreview));
    expect(card.project.liveUrl, 'https://jcsvg.github.io/cubix/');
    expect(card.project.repoUrl, 'https://github.com/JCsvg/cubix');
    expect(find.text('Ver demo'), findsOneWidget);
    expect(find.text('Ver repositório'), findsOneWidget);
    await tap(tester, find.text('Explorar mapa'));
    expect(find.byKey(const Key('hero-cubix')), findsOneWidget);
    await tap(tester, find.byKey(const Key('project-alpr')));
    expect(find.byKey(const Key('hero-cubix')), findsNothing);
    await tap(tester, find.byKey(const Key('project-cubix')));
    expect(find.byKey(const Key('hero-cubix')), findsOneWidget);
  });
  testWidgets('Mapa opcional no celular e navegação entre paradas', (
    tester,
  ) async {
    await load(tester, 390);
    await tap(tester, find.text('Explorar mapa'));
    expect(find.byType(WorldMap), findsOneWidget);
    await tap(tester, find.byTooltip('Próximo projeto'));
    expect(tester.widget<WorldMap>(find.byType(WorldMap)).selected, 'pizzaria');
    await tap(tester, find.text('Ver lista'));
    expect(find.byType(WorldMap), findsNothing);
    expect(
      tester.widget<ProjectPreview>(find.byType(ProjectPreview)).project.id,
      'pizzaria',
    );
  });
  testWidgets('Os cinco contatos copiam o valor certo e têm ícone', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await load(tester, 390);
    const expected = {
      'E-mail': 'jota.santos.correia@gmail.com',
      'GitHub': 'https://github.com/JCsvg',
      'LinkedIn': 'https://www.linkedin.com/in/jcsvg/',
      'Currículo': 'https://drive.google.com/drive/folders/1dnWTi9xU_duKTdjhHuw6HDTk7UQTXH-P?usp=sharing',
      'Currículo Lattes': '8933955749860918',
    };
    expect(PortfolioData.contacts.map((c) => c.label), expected.keys);
    for (final MapEntry(:key, :value) in expected.entries) {
      expect(
        find.descendant(
          of: find.byKey(Key('open-$key')),
          matching: find.byType(SkillIcon),
        ),
        findsOneWidget,
      );
      await tap(tester, find.byKey(Key('copy-$key')));
      expect(copied, value);
      expect(find.text('Copiado!'), findsOneWidget);
    }
    // O download continua no PDF do próprio site, não na pasta do Drive.
    expect(PortfolioData.contacts[3].url, PortfolioData.resumeFile);
  });
  testWidgets('Diário abre em Ciência da Computação e o tema troca o ícone', (
    tester,
  ) async {
    await load(tester, 1280);
    expect(find.text('Ciência da Computação'), findsNWidgets(2));
    expect(find.textContaining('Otimização de Código'), findsNothing);
    expect(find.byIcon(Icons.wb_sunny_rounded), findsOneWidget);
    await tap(tester, find.byKey(const Key('theme-toggle-button')));
    expect(find.byIcon(Icons.nightlight_round), findsOneWidget);
    expect(find.byIcon(Icons.wb_sunny_rounded), findsNothing);
  });
  testWidgets('Disponibilidade, cursos na Udemy e ficha mais rápida', (
    tester,
  ) async {
    await load(tester, 1280);
    expect(
      find.text(
        'Estou procurando estágio ou vaga júnior com horário flexível em Londrina ou home office.',
      ),
      findsOneWidget,
    );
    for (final course in ['Flutter', 'Docker', 'MySQL']) {
      expect(find.text('$course (Udemy)'), findsOneWidget);
    }
    expect(find.textContaining('Alfahelix'), findsNothing);
    expect(
      tester
          .widget<PixelLoop>(
            find.descendant(
              of: find.byType(ConsolePortrait),
              matching: find.byType(PixelLoop),
            ),
          )
          .stepMs,
      80,
    );
  });
  test('As portas da torre abrem, recebem o personagem e fecham', () {
    Offset at(double progress) =>
        Offset(towerDoor.dx, towerDoor.dy - progress * 164);
    // Na calçada a porta de baixo abre conforme ele chega.
    expect(towerPassage(towerDoor, towerDoor - const Offset(60, 0)).open, 0);
    expect(towerPassage(towerDoor, towerDoor - const Offset(14, 0)).open, .75);
    expect(towerPassage(towerDoor, towerDoor), (open: 1.0, inside: 0.0));
    // Lá dentro da passagem ele some atrás das folhas, que terminam fechadas.
    expect(towerPassage(towerDoor, at(.048)).open, 1);
    expect(towerPassage(towerDoor, at(.048)).inside, closeTo(.5, .01));
    expect(towerPassage(towerDoor, at(.161)), (open: 0.0, inside: 1.0));
    // No telhado a porta começa fechada e só depois ele passa do batente.
    expect(towerPassage(towerRoof, towerRoof), (open: 0.0, inside: 0.0));
    expect(towerPassage(towerRoof, at(.985)).inside, 0);
    expect(towerPassage(towerRoof, at(.93)).open, 1);
    expect(towerPassage(towerRoof, at(.93)).inside, greaterThan(0));
    expect(towerPassage(towerRoof, at(.839)), (open: 0.0, inside: 1.0));
  });
  testWidgets('Ícones dos projetos trocam de quadro e têm os arquivos', (
    tester,
  ) async {
    for (final project in PortfolioData.projects) {
      for (final name in [
        project.id,
        for (final frame in [1, 2, 3]) '${project.id}-$frame',
      ]) {
        final data = await rootBundle.load('assets/rpg/$name.png');
        expect(data.lengthInBytes, greaterThan(0), reason: name);
      }
    }
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: ProjectIcon('sistema-solar', 64))),
    );
    String frame() =>
        (tester.widget<Image>(find.byType(Image)).image as AssetImage)
            .assetName;
    final seen = <String>{frame()};
    for (int i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 220));
      seen.add(frame());
    }
    expect(seen, hasLength(4));
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Personagem do topo se mexe e para com movimento reduzido', (
    tester,
  ) async {
    Set<String> frames = {};
    Future<void> watch() async {
      frames = {};
      for (int i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 160));
        final image = tester.widget<Image>(
          find.descendant(
            of: find.byKey(const Key('brand-hero')),
            matching: find.byType(Image),
          ),
        );
        frames.add((image.image as AssetImage).assetName);
      }
    }

    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PortfolioApp());
    await watch();
    expect(frames, hasLength(3));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();
    await watch();
    expect(frames, {'assets/rpg/jc-front0.png'});
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'Galeria avança, pausa no hover e amplia a foto em outra janela',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 400,
                child: ProjectGallery(
                  photos: [
                    (
                      asset: 'assets/projects/cinetela-home.webp',
                      caption: 'Cartaz',
                    ),
                    (
                      asset: 'assets/projects/cinetela-assentos.webp',
                      caption: 'Assentos',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Assentos'), findsOneWidget);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.byType(PageView)));
      await tester.pump();
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(find.text('Assentos'), findsOneWidget);
      await tester.tapAt(tester.getCenter(find.byType(PageView)));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Fechar imagem'), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await tester.tap(find.byTooltip('Fechar imagem'));
      await tester.pumpAndSettle();
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Cartaz'), findsOneWidget);
      await mouse.removePointer();
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('Modo recrutador lista projetos, demos e tecnologias', (
    tester,
  ) async {
    await load(tester, 360);
    await tap(tester, find.text('Modo recrutador'));
    expect(find.byType(RecruiterView), findsOneWidget);
    expect(find.text('Currículo (PDF)'), findsOneWidget);
    expect(find.text('Demo'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Personagem interage na parada e a visita conta os lugares', (
    tester,
  ) async {
    await load(tester, 1280);
    expect(find.byType(Orrery), findsOneWidget);
    expect(find.text('Lugares visitados: 0 de 18'), findsOneWidget);
    for (final id in ['rpgpedia', 'sistema-solar', 'alpr']) {
      await tap(tester, find.byKey(Key('project-$id')));
      expect(find.byKey(Key('act-$id')), findsOneWidget);
      expect(find.byType(HeroAct), findsOneWidget);
    }
    expect(find.text('Lugares visitados: 3 de 18'), findsOneWidget);
    expect(find.text('Conquista: topo da torre'), findsOneWidget);
    expect(find.text('Testar aqui'), findsOneWidget);
    expect(find.text('Copiar link'), findsOneWidget);
  });
  testWidgets('Abre de dia pela manhã e de noite à noite', (tester) async {
    for (final (hour, label) in [(10, 'Modo noite'), (21, 'Modo dia')]) {
      await tester.pumpWidget(PortfolioApp(key: ValueKey(hour), hour: hour));
      expect(find.text(label), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
