import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_jc/app.dart';
import 'package:portfolio_jc/data/portfolio_data.dart';
import 'package:portfolio_jc/models/world.dart';
import 'package:portfolio_jc/widgets/project_card.dart';
import 'package:portfolio_jc/widgets/game_ui.dart';
import 'package:portfolio_jc/widgets/project_gallery.dart';
import 'package:portfolio_jc/widgets/world_map.dart';
import 'package:portfolio_jc/widgets/console_portrait.dart';
import 'package:portfolio_jc/widgets/pixel_loop.dart';
import 'package:portfolio_jc/widgets/skill_icon.dart';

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
      ('DMSans', 'DMSans'),
    ]) {
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
    }
  });

  test('Cada projeto tem uma cidade e todas se ligam por estrada', () {
    expect(places, hasLength(16));
    expect(
      places.keys.toSet(),
      PortfolioData.projects.map((p) => p.id).toSet(),
    );
    for (final a in places.values) {
      expect(terrain[a.cell.y][a.cell.x], Terrain.brazil, reason: a.city);
      for (final b in places.values) {
        final path = pathBetween(a.cell, b.cell);
        expect(path.first, a.cell);
        expect(path.last, b.cell);
        for (var i = 1; i < path.length; i++) {
          expect(roads, contains(path[i]));
          expect(
            (path[i].x - path[i - 1].x).abs() +
                (path[i].y - path[i - 1].y).abs(),
            1,
          );
        }
      }
    }
  });
  test('As setas levam à cidade vizinha na direção pedida', () {
    final all = places.keys.toSet();
    // Curitiba e Fortaleza são só curvas: a estrada passa direto.
    expect(neighbors('pizzaria'), {'cinetela', 'mobicode', 'ensalamento'});
    expect(cityToward('cinetela', -1, 0, all), 'pizzaria');
    expect(cityToward('spark-clima', 0, -1, all), isNull);
    for (final id in all) {
      final reached = {id}, pending = [id];
      while (pending.isNotEmpty) {
        final here = pending.removeLast();
        for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
          final next = cityToward(here, dx, dy, all);
          if (next != null && reached.add(next)) pending.add(next);
        }
      }
      expect(reached.length, greaterThan(1), reason: id);
    }
    // Com filtro, a seta escolhe só entre o que sobrou.
    expect(
      cityToward('cinetela', -1, 0, {'cinetela', 'ensalamento'}),
      'ensalamento',
    );
  });
  testWidgets('Personagem anda pela estrada, por toque e pelas setas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PortfolioApp());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.byType(WorldMap));
    await tester.pump();
    final map = tester.state<WorldMapState>(find.byType(WorldMap));
    String selected() =>
        tester.widget<WorldMap>(find.byType(WorldMap)).selected;
    final origin = tester.getTopLeft(find.byKey(const Key('map-canvas')));
    expect(map.position, places['cinetela']!.cell);
    await tester.tapAt(origin + map.labelOf('spark-clima').center);
    await tester.pump();
    expect(selected(), 'spark-clima');
    expect(map.walking, isTrue);
    expect(find.text('A caminho de Clima e carbono...'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    expect(roads, contains(map.position));
    expect(map.position, isNot(places['cinetela']!.cell));
    // Fim da rolagem até o mapa: durante ela a página ignora toques.
    await tester.pump(const Duration(milliseconds: 450));
    // Trocar o destino no meio do caminho segue de onde ele está.
    final halfway = map.position;
    // A página rola até o mapa depois da escolha.
    await tester.tapAt(
      tester.getTopLeft(find.byKey(const Key('map-canvas'))) +
          map.screenOf('cubix'),
    );
    await tester.pump();
    expect(map.position, halfway);
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(map.walking, isFalse);
    expect(map.position, places['cubix']!.cell);
    await tester.ensureVisible(find.byType(WorldMap));
    await tester.pump(const Duration(milliseconds: 500));
    final next = cityToward('cubix', 0, -1, places.keys.toSet())!;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(selected(), next);
    await tester.pumpWidget(const SizedBox());
  });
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
    expect(find.text('Mapa do Brasil').hitTestable(), findsOneWidget);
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
      expect(
        find.descendant(of: preview, matching: find.text(places[id]!.city)),
        findsOneWidget,
      );
    }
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
      expect(find.text('Mapa do Brasil').hitTestable(), findsOneWidget);
      await tap(tester, find.byKey(const Key('project-pizzaria')));
      await tap(tester, find.byTooltip('Imagem 3 de 3'));
      expect(find.text('Montagem no celular'), findsOneWidget);
      await tap(tester, find.byKey(const Key('project-ensalamento')));
      expect(find.text('Montagem no celular'), findsNothing);
      expect(find.text('Grade gerada'), findsOneWidget);
      await tap(tester, find.text('Estágio na Eldorado'));
      expect(find.textContaining('SMR'), findsOneWidget);
    });
  }
  testWidgets('Quadro Branco SDWB com cidade ao lado do status no celular', (
    tester,
  ) async {
    await load(tester, 390);
    await tap(tester, find.byKey(const Key('project-sdwb')));
    final preview = find.byType(ProjectPreview);
    expect(
      tester.widget<ProjectPreview>(preview).project.title,
      'Quadro Branco SDWB',
    );
    final city = find.descendant(of: preview, matching: find.text('Belém'));
    final badge = find.descendant(
      of: preview,
      matching: find.text('Concluído'),
    );
    expect(tester.getCenter(city).dy, closeTo(tester.getCenter(badge).dy, 1));
    expect(tester.getCenter(city).dx, lessThan(tester.getCenter(badge).dx));
  });
  testWidgets('Cubix com demo e código, e o direcional no celular', (
    tester,
  ) async {
    await load(tester, 390);
    await tap(tester, find.byKey(const Key('project-cubix')));
    final card = tester.widget<ProjectPreview>(find.byType(ProjectPreview));
    expect(card.project.liveUrl, 'https://jcsvg.github.io/cubix/');
    expect(card.project.repoUrl, 'https://github.com/JCsvg/cubix');
    expect(find.text('Ver demo'), findsOneWidget);
    expect(find.text('Ver repositório'), findsOneWidget);
    await tap(tester, find.byKey(const Key('pad-Norte')));
    expect(
      tester.widget<WorldMap>(find.byType(WorldMap)).selected,
      cityToward('cubix', 0, -1, places.keys.toSet()),
    );
    expect(find.text('Modo recrutador'), findsNothing);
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
  testWidgets('A visita conta os lugares e oferece demo e link', (
    tester,
  ) async {
    await load(tester, 1280);
    expect(find.text('Lugares visitados: 0 de 16'), findsOneWidget);
    for (final id in ['cubix', 'sistema-solar', 'alpr']) {
      await tap(tester, find.byKey(Key('project-$id')));
    }
    expect(find.text('Lugares visitados: 3 de 16'), findsOneWidget);
    expect(find.text('Testar aqui'), findsOneWidget);
    expect(find.text('Copiar link'), findsOneWidget);
  });
  testWidgets('Abre no modo escuro', (tester) async {
    await load(tester, 1280);
    expect(find.text('Modo dia'), findsOneWidget);
    expect(find.byIcon(Icons.wb_sunny_rounded), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
