import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_jc/app.dart';
import 'package:portfolio_jc/city/city_map.dart';
import 'package:portfolio_jc/data/portfolio_data.dart';
import 'package:portfolio_jc/models/portfolio_models.dart';
import 'package:portfolio_jc/sections/projects_section.dart';
import 'package:portfolio_jc/theme/app_theme.dart';
import 'package:portfolio_jc/widgets/city_view.dart';
import 'package:portfolio_jc/widgets/project_gallery.dart';

void screen(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Abre o site com movimento reduzido: o personagem salta até o destino.
Future<void> load(WidgetTester tester, double width) async {
  screen(tester, width);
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

ProjectItem shown(WidgetTester tester) =>
    tester.widget<ProjectDetails>(find.byType(ProjectDetails)).project;

CityViewState city(WidgetTester tester) =>
    tester.state<CityViewState>(find.byType(CityView));

Finder details(String text) =>
    find.descendant(of: find.byType(ProjectDetails), matching: find.text(text));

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

  testWidgets('Toque num prédio faz o personagem andar e mostra o projeto', (
    tester,
  ) async {
    screen(tester, 1280);
    await tester.pumpWidget(const PortfolioApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.ensureVisible(find.byType(CityView));
    await tester.pump(const Duration(milliseconds: 100));
    expect(shown(tester).id, 'cinetela');
    final view = city(tester);
    Offset at(String id) {
      final p = places[id]!;
      return tester.getTopLeft(find.byKey(const Key('map-canvas'))) +
          view.screenOf(Offset(p.c * tileSize + 32, p.l * tileSize + 32));
    }

    // Campus fica na tela ao lado do CineTela.
    await tester.tapAt(at('ensalamento'));
    await tester.pump(const Duration(milliseconds: 20));
    expect(view.walking, isTrue);
    for (var i = 0; i < 200 && view.walking; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(milliseconds: 500));
    expect(view.walking, isFalse);
    expect(view.place, 'ensalamento');
    expect(view.walker.position, footOf(places['ensalamento']!.stop));
    expect(shown(tester).id, 'ensalamento');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Setas e WASD andam bloco a bloco pelas ruas', (tester) async {
    await load(tester, 1280);
    await tester.ensureVisible(find.byType(CityView));
    await tester.pumpAndSettle();
    final view = city(tester);
    final start = view.walker.tile;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(view.walker.tile, (c: start.c - 1, l: start.l));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(view.place, 'cinetela');
    // Para cima na porta entra no prédio, sem sair da rua.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(view.walker.tile, start);
    expect(view.place, 'cinetela');
    // Com o foco no mapa, WASD também anda.
    await tester.tapAt(
      tester.getTopLeft(find.byKey(const Key('map-canvas'))) +
          view.screenOf(footOf(start) - const Offset(0, 10)),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pumpAndSettle();
    expect(view.walker.tile, (c: start.c - 1, l: start.l));
  });

  testWidgets('Direcional no celular e cidade inteira', (tester) async {
    await load(tester, 390);
    await tester.ensureVisible(find.byType(CityView));
    await tester.pumpAndSettle();
    final view = city(tester);
    final start = view.walker.tile;
    await tap(tester, find.byKey(const Key('pad-Andar para a direita')));
    expect(view.walker.tile, (c: start.c + 1, l: start.l));
    expect(find.byKey(const Key('mini-map')), findsOneWidget);
    await tap(tester, find.byKey(const Key('whole-city')));
    expect(find.byKey(const Key('mini-map')), findsNothing);
    await tap(tester, find.text('Voltar para perto do personagem'));
    expect(find.byKey(const Key('mini-map')), findsOneWidget);
    await tap(tester, find.byKey(const Key('mini-map')));
    expect(view.place, isNotNull);
  });

  for (final width in [1280.0, 390.0]) {
    testWidgets('Os 17 lugares a $width px, com descrição e botões', (
      tester,
    ) async {
      await load(tester, width);
      expect(find.text('Lugares visitados: 0 de 17'), findsOneWidget);
      await tap(tester, find.byKey(const Key('project-index')));
      for (final project in PortfolioData.projects) {
        await tap(tester, find.byKey(Key('project-${project.id}')));
        expect(tester.takeException(), isNull, reason: project.id);
        expect(shown(tester).id, project.id);
        expect(city(tester).place, project.id);
        // A legenda da foto pode repetir o título.
        expect(details(project.title), findsWidgets);
        expect(details(project.impact), findsOneWidget);
        for (final point in project.points) {
          expect(details(point), findsOneWidget, reason: project.id);
        }
        expect(details('Na demo: ${project.demoNote}'), findsOneWidget);
        final demo = project.liveUrl == null ? findsNothing : findsOneWidget;
        expect(details('Abrir demo'), demo);
        expect(details('Testar aqui'), demo);
        expect(details(project.repoLabel), findsOneWidget);
        expect(details('Copiar link'), findsOneWidget);
      }
      expect(find.text('Lugares visitados: 17 de 17'), findsOneWidget);
    });
  }

  testWidgets('A descrição cabe junto do mapa em 1280x900', (tester) async {
    await load(tester, 1280);
    await tap(tester, find.byKey(const Key('project-index')));
    final over = <String, double>{};
    for (final project in PortfolioData.projects) {
      await tap(tester, find.byKey(Key('project-${project.id}')));
      // Da borda de cima do mapa até o fim dos botões e das fotos.
      final height =
          tester.getRect(find.byType(ProjectDetails)).bottom -
          tester.getRect(find.byKey(const Key('city-map'))).top;
      if (height > 892) over[project.id] = height;
    }
    expect(over, isEmpty);
  });

  testWidgets('Anterior e próximo percorrem a cidade', (tester) async {
    await load(tester, 1280);
    await tap(tester, find.byKey(const Key('next-project')));
    expect(shown(tester).id, 'pizzaria');
    await tap(tester, find.byKey(const Key('previous-project')));
    await tap(tester, find.byKey(const Key('previous-project')));
    expect(shown(tester).id, 'cubix');
  });

  testWidgets('Começa no projeto do endereço', (tester) async {
    screen(tester, 1280);
    await tester.pumpWidget(
      MaterialApp(
        theme: gameTheme(Brightness.dark),
        home: const Scaffold(
          body: SingleChildScrollView(child: ProjectsSection(initial: 'cubix')),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(shown(tester).id, 'cubix');
    expect(city(tester).place, 'cubix');
    expect(find.text('Lugares visitados: 1 de 17'), findsOneWidget);
    expect(projectLink('cubix'), endsWith('/portfolio-dev/?projeto=cubix'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Pesquisa com /, filtros e limpeza', (tester) async {
    await load(tester, 1280);
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await tester.pumpAndSettle();
    final search = find.byType(TextField);
    expect(tester.widget<TextField>(search).focusNode!.hasFocus, isTrue);
    expect(search.hitTestable(), findsOneWidget);
    int listed() => PortfolioData.projects
        .where((p) => find.byKey(Key('project-${p.id}')).evaluate().isNotEmpty)
        .length;
    expect(listed(), 17);
    await tester.enterText(search, '  PARIDADE orientacao ');
    await tester.pumpAndSettle();
    expect(listed(), 1);
    await tester.enterText(search, 'opencv');
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('tool-React')));
    expect(find.text('Nenhum projeto encontrado.'), findsOneWidget);
    await tap(tester, find.text('Limpar filtros'));
    expect(listed(), 17);
    await tap(tester, find.byKey(const Key('category-mobile')));
    expect(
      listed(),
      PortfolioData.projects
          .where((p) => p.category == ProjectCategory.mobile)
          .length,
    );
  });

  testWidgets('Textos que dependem de autoria', (tester) async {
    final byId = {for (final p in PortfolioData.projects) p.id: p};
    expect(
      byId['medieval-fighters']!.impact,
      'Luta 2D para dois no mesmo teclado, feita com pygame.',
    );
    expect(
      byId['alpr']!.impact,
      'Detecção clássica de placas e leitura com Tesseract',
    );
    expect(byId['mobicode']!.points, contains(contains('Pró-Ensino')));
    expect(byId['omarchy']!.extraRepo!.url, endsWith('/JCsvg/omagents'));
    expect(byId['sistema-solar']!.techStack, isNot(contains('NumPy')));
    for (final p in PortfolioData.projects) {
      final text = [p.title, p.impact, ...p.points, p.demoNote].join(' ');
      expect(text, isNot(contains('\u2014')), reason: p.id);
      expect(text.toLowerCase(), isNot(contains('tutorial')), reason: p.id);
      for (final photo in p.gallery) {
        await rootBundle.load(photo.asset);
      }
    }
    for (final highlight in PortfolioData.highlights) {
      expect(byId[highlight.id]!.liveUrl, isNotNull);
      await rootBundle.load(highlight.image);
    }
  });

  testWidgets('Diário com o texto de sempre, fechado até escolher', (
    tester,
  ) async {
    await load(tester, 1280);
    expect(find.text('Estágio no Dep de CC - UEL'), findsOneWidget);
    expect(find.textContaining('SMR'), findsNothing);
    await tap(tester, find.text('Estágio na Eldorado'));
    for (final point in PortfolioData.experiences[1].bullets) {
      expect(find.text(point), findsOneWidget);
    }
    expect(find.text('Concluída'), findsNWidgets(4));
    expect(find.text('Em andamento'), findsNWidgets(2));
    await tap(tester, find.text('Estágio na Eldorado'));
    expect(find.textContaining('SMR'), findsNothing);
  });

  testWidgets('Ficha e disponibilidade', (tester) async {
    await load(tester, 1280);
    for (final category in PortfolioData.skillCategories) {
      expect(find.text(category.title), findsOneWidget);
    }
    expect(find.textContaining('MySQL (Udemy)'), findsOneWidget);
    expect(find.text(PortfolioData.profile.availabilityLabel), findsOneWidget);
  });

  testWidgets('Abre no modo escuro e troca para o claro', (tester) async {
    await load(tester, 1280);
    expect(find.text('Modo dia'), findsOneWidget);
    await tap(tester, find.byKey(const Key('theme-toggle-button')));
    expect(find.text('Modo noite'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Os cinco contatos copiam o valor certo', (tester) async {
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
      expect(find.byKey(Key('open-$key')), findsOneWidget);
      await tap(tester, find.byKey(Key('copy-$key')));
      expect(copied, value);
      expect(find.text('Copiado!'), findsOneWidget);
    }
    // O download continua no PDF do próprio site, não na pasta do Drive.
    expect(PortfolioData.contacts[3].url, PortfolioData.resumeFile);
  });

  for (final width in [320, 360, 390, 760, 859, 860, 1024, 1440]) {
    testWidgets('Sem estouro a $width px', (tester) async {
      await load(tester, width.toDouble());
      expect(tester.takeException(), isNull);
      await tap(tester, find.byKey(const Key('project-index')));
      await tap(tester, find.byKey(const Key('project-mao-amiga')));
      await tap(tester, find.byKey(const Key('project-omarchy')));
      expect(tester.takeException(), isNull);
      if (width >= 860) return;
      await tap(tester, find.byKey(const Key('mobile-menu-button')));
      await tester.tap(find.text('Ficha').last);
      await tester.pumpAndSettle();
      expect(find.text('Ficha do personagem').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('Galeria avança, pausa no hover e amplia a foto', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              child: ProjectGallery(
                photos: [
                  (
                    asset: 'assets/projects/cinetela-demo-inicio.webp',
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
    await tester.tap(find.byTooltip('Imagem 1 de 2'));
    await tester.pumpAndSettle();
    expect(find.text('Cartaz'), findsOneWidget);
    await mouse.removePointer();
    await tester.pumpWidget(const SizedBox());
  });
}
