import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_jc/app.dart';
import 'package:portfolio_jc/city/city_map.dart';
import 'package:portfolio_jc/data/portfolio_data.dart';
import 'package:portfolio_jc/pages/portfolio_page.dart';
import 'package:portfolio_jc/platform/storage_fallback.dart';
import 'package:portfolio_jc/sections/projects_section.dart';
import 'package:portfolio_jc/theme/app_theme.dart';
import 'package:portfolio_jc/widgets/city_view.dart';
import 'package:portfolio_jc/widgets/hero_sprite.dart';

void screen(WidgetTester tester, double width, [double height = 900]) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Abre o site com movimento reduzido: o personagem salta até o destino.
Future<void> load(
  WidgetTester tester,
  double width, [
  double height = 900,
]) async {
  screen(tester, width, height);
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

/// Sobe o mapa para o alto da tela, pelo menu.
Future<void> showMap(WidgetTester tester) async {
  if (find.byKey(const Key('mobile-menu-button')).evaluate().isEmpty) {
    await tap(tester, find.widgetWithText(TextButton, 'Mapa'));
    return;
  }
  await tap(tester, find.byKey(const Key('mobile-menu-button')));
  await tester.tap(find.text('Mapa').last);
  await tester.pumpAndSettle();
}

/// Abre a lista dos 17 e escolhe um nome (no celular, pela gaveta).
Future<void> pick(WidgetTester tester, String id) async {
  final drawer = find.byKey(const Key('drawer-toggle'));
  if (drawer.evaluate().isNotEmpty) {
    if (find.byKey(const Key('tab-list')).evaluate().isEmpty) {
      await tester.tap(drawer);
      await tester.pumpAndSettle();
    }
  }
  await tester.tap(find.byKey(const Key('tab-list')));
  await tester.pumpAndSettle();
  await tap(tester, find.byKey(Key('project-$id')));
}

CityBoardState board(WidgetTester tester) =>
    tester.state<CityBoardState>(find.byType(CityBoard));

CityBoard boardWidget(WidgetTester tester) =>
    tester.widget<CityBoard>(find.byType(CityBoard));

String? shown(WidgetTester tester) => boardWidget(tester).controller.current;

Finder panel(String text) =>
    find.descendant(of: find.byType(ProjectPanel), matching: find.text(text));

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
  setUp(memory.clear);

  testWidgets('Toque num prédio faz o personagem andar e abre o projeto', (
    tester,
  ) async {
    screen(tester, 1366, 744);
    await tester.pumpWidget(const PortfolioApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.ensureVisible(find.byType(CityBoard));
    await tester.pump(const Duration(milliseconds: 100));
    final city = boardWidget(tester).controller;
    expect(city.current, isNull);
    expect(panel('Onde você quer ir?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('building-medieval-fighters')));
    await tester.pump(const Duration(milliseconds: 20));
    expect(city.walking, isTrue);
    expect(panel('Andando até a porta'), findsOneWidget);
    expect(panel('Medieval Fighters'), findsOneWidget);
    for (var i = 0; i < 200 && city.walking; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(milliseconds: 500));
    expect(city.walking, isFalse);
    expect(city.place, 'medieval-fighters');
    expect(
      city.walker.position,
      widePlan.spots['medieval-fighters']!.door,
    );
    expect(panel('Andando até a porta'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Clicar na rua anda sem trocar o projeto aberto', (tester) async {
    await load(tester, 1366, 744);
    await showMap(tester);
    await tap(tester, find.byKey(const Key('building-cubix')));
    final city = boardWidget(tester).controller;
    final origin = tester.getTopLeft(find.byType(CityBoard));
    await tester.tapAt(origin + const Offset(150, 150));
    await tester.pumpAndSettle();
    expect(city.walker.position, const Offset(150, 160));
    expect(city.current, 'cubix');
    expect(city.place, isNull);
  });

  testWidgets('Clicar na via em pé anda até o ponto e não abre projeto', (
    tester,
  ) async {
    await load(tester, 1366, 744);
    await showMap(tester);
    final city = boardWidget(tester).controller;
    final origin = tester.getTopLeft(find.byType(CityBoard));
    for (final point in const [Offset(288, 220), Offset(672, 520)]) {
      await tester.tapAt(origin + point);
      await tester.pumpAndSettle();
      expect(city.walker.position, point);
      expect(city.walking, isFalse);
      expect(city.current, isNull);
      expect(city.place, isNull);
    }
  });

  testWidgets('No celular, tocar na rua e na via também anda', (tester) async {
    await load(tester, 390, 844);
    await showMap(tester);
    final city = boardWidget(tester).controller;
    final top = narrowPlan.streets.first;
    for (final point in [Offset(200, top + 24.0), Offset(19, top + 80.0)]) {
      // A página acompanha o personagem: o mapa muda de lugar a cada passeio.
      final board = tester.getRect(find.byType(CityBoard));
      await tester.tapAt(
        board.topLeft + point * (board.width / narrowPlan.width),
      );
      await tester.pumpAndSettle();
      expect((city.walker.position - point).distance, lessThan(2));
      expect(city.current, isNull);
      expect(city.place, isNull);
    }
  });

  testWidgets('Setas pulam de prédio em prédio', (tester) async {
    await load(tester, 1366, 744);
    await showMap(tester);
    await tap(tester, find.byKey(const Key('building-pizzaria')));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(shown(tester), 'ensalamento');
    expect(board(tester).focused, 'ensalamento');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(shown(tester), 'pizzaria');
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pumpAndSettle();
    expect(shown(tester), 'cinetela');
  });

  testWidgets('No 1366x744 a cidade inteira e o painel cabem na tela', (
    tester,
  ) async {
    await load(tester, 1366, 744);
    await showMap(tester);
    const window = Rect.fromLTWH(0, 0, 1366, 744);
    final city = tester.getRect(find.byType(CityBoard));
    expect(city.size, const Size(960, 648));
    final side = tester.getRect(find.byKey(const Key('panel-side')));
    expect(side.width, 374);
    for (final rect in [city, side]) {
      expect(window.contains(rect.topLeft), isTrue);
      expect(rect.right, lessThanOrEqualTo(1366));
      expect(rect.bottom, lessThanOrEqualTo(744));
    }
    final labels = {
      for (final id in places.keys)
        id: tester.getRect(find.byKey(Key('label-$id'))),
    };
    final signs = {
      for (final d in District.values)
        d: tester.getRect(find.byKey(Key('sign-${d.name}'))),
    };
    for (final MapEntry(:key, :value) in labels.entries) {
      expect(city.contains(value.topLeft), isTrue, reason: key);
      expect(city.contains(value.bottomRight), isTrue, reason: key);
      for (final other in labels.entries) {
        if (other.key != key) {
          expect(value.overlaps(other.value), isFalse, reason: key);
        }
      }
      for (final sign in signs.entries) {
        expect(value.overlaps(sign.value), isFalse, reason: '$key ${sign.key}');
      }
    }
    for (final MapEntry(:key, :value) in places.entries) {
      expect(find.text(value.name), findsWidgets, reason: key);
      expect(find.text(value.what), findsWidgets, reason: key);
    }
    for (final d in District.values) {
      expect(find.text(d.theme), findsWidgets);
    }
  });

  for (final (width, height) in const [
    (1101.0, 700.0),
    (1150.0, 700.0),
    (1280.0, 720.0),
    (1366.0, 634.0),
  ]) {
    testWidgets('A $width px placas e nomes não cobrem a rua', (tester) async {
      await load(tester, width, height);
      await showMap(tester);
      final city = tester.getRect(find.byType(CityBoard));
      final s = city.width / widePlan.width;
      Rect of(String key) => tester.getRect(find.byKey(Key(key)));
      final signs = {
        for (final d in District.values) d: of('sign-${d.name}'),
      };
      for (final block in widePlan.blocks) {
        final sign = signs[block.district]!;
        final area = block.area;
        expect(sign.left, greaterThanOrEqualTo(city.left + area.left * s));
        expect(sign.right, lessThanOrEqualTo(city.left + area.right * s));
      }
      final labels = [for (final id in places.keys) of('label-$id')];
      for (final (i, label) in labels.indexed) {
        for (final other in [...labels.skip(i + 1), ...signs.values]) {
          expect(label.overlaps(other), isFalse, reason: '$i');
        }
      }
      for (final y in widePlan.streets) {
        final street = Rect.fromLTRB(
          city.left,
          city.top + y * s,
          city.right,
          city.top + (y + 32) * s,
        );
        final covers = [
          for (final id in places.keys) ...[of('building-$id'), of('label-$id')],
          ...signs.values,
        ];
        for (final rect in covers) {
          expect(rect.overlaps(street), isFalse, reason: '$y $rect');
        }
      }
    });
  }

  for (final width in [1366.0, 390.0]) {
    testWidgets('Os 17 lugares a $width px, com descrição e botões', (
      tester,
    ) async {
      await load(tester, width, width > 800 ? 744 : 844);
      await showMap(tester);
      for (final project in PortfolioData.projects) {
        await pick(tester, project.id);
        expect(tester.takeException(), isNull, reason: project.id);
        expect(shown(tester), project.id);
        expect(boardWidget(tester).controller.place, project.id);
        if (width < 800) {
          // A gaveta fica resumida até abrir.
          expect(panel(project.impact), findsNothing);
          await tap(tester, find.byKey(const Key('drawer-toggle')));
        }
        // A legenda da foto pode repetir o título.
        expect(panel(project.title), findsWidgets, reason: project.id);
        expect(panel(project.impact), findsOneWidget);
        for (final point in project.points) {
          expect(panel(point), findsOneWidget, reason: project.id);
        }
        expect(panel('Na demo: ${project.demoNote}'), findsOneWidget);
        final demo = project.liveUrl == null ? findsNothing : findsOneWidget;
        expect(panel('Abrir demo'), demo);
        expect(panel('Testar aqui'), demo);
        expect(panel(project.repoLabel), findsOneWidget);
        expect(panel('1 de ${project.gallery.length}'), findsOneWidget);
        if (width < 800) {
          await tap(tester, find.byKey(const Key('drawer-toggle')));
        }
      }
    });
  }

  for (final (width, height) in const [
    (390.0, 844.0),
    (1000.0, 700.0),
    (1150.0, 700.0),
    (1366.0, 560.0),
    (1518.0, 704.0), // 1366x634 com o navegador em 90%
    (1920.0, 1080.0),
  ]) {
    testWidgets('A ${width}x$height o título fica no meio do bloco', (
      tester,
    ) async {
      await load(tester, width, height);
      await showMap(tester);
      var title = tester.getRect(find.text('Porto Ipê'));
      final phrase = find.textContaining('Cada prédio é um projeto. Clique');
      if (phrase.evaluate().isNotEmpty) {
        title = title.expandToInclude(tester.getRect(phrase));
      }
      var block = tester.getRect(find.byType(CityBoard));
      final side = find.byKey(const Key('panel-side'));
      if (side.evaluate().isNotEmpty) {
        block = block.expandToInclude(tester.getRect(side));
      }
      expect(title.center.dx, moreOrLessEquals(block.center.dx, epsilon: 1));
    });
  }

  testWidgets('Saíram pesquisa, filtros, copiar link e o contador', (
    tester,
  ) async {
    await load(tester, 1366, 744);
    await showMap(tester);
    await pick(tester, 'cinetela');
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Copiar link'), findsNothing);
    expect(find.textContaining('Lugares visitados'), findsNothing);
    expect(find.text('Limpar filtros'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('Anterior e próximo percorrem a cidade', (tester) async {
    await load(tester, 1366, 744);
    await showMap(tester);
    await pick(tester, 'cinetela');
    await tap(tester, find.byKey(const Key('next-project')));
    expect(shown(tester), 'pizzaria');
    await pick(tester, 'sistema-solar');
    await tap(tester, find.byKey(const Key('previous-project')));
    expect(shown(tester), 'medieval-fighters');
  });

  testWidgets('Começa no projeto do endereço', (tester) async {
    screen(tester, 1366, 744);
    await tester.pumpWidget(
      MaterialApp(
        theme: gameTheme(Brightness.dark),
        home: PortfolioPage(onToggleTheme: () {}, initial: 'cubix'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    expect(shown(tester), 'cubix');
    expect(boardWidget(tester).controller.place, 'cubix');
    expect(panel('Cubix'), findsWidgets);
    expect(tester.getRect(find.byType(CityBoard)).bottom, lessThan(745));
    expect(find.byKey(const Key('hint')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('No celular o endereço já mostra o prédio e a gaveta', (
    tester,
  ) async {
    screen(tester, 390, 844);
    await tester.pumpWidget(
      MaterialApp(
        theme: gameTheme(Brightness.dark),
        home: PortfolioPage(onToggleTheme: () {}, initial: 'cubix'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    final city = tester.getRect(find.byType(CityBoard));
    final feet =
        city.top +
        narrowPlan.spots['cubix']!.door.dy * city.width / narrowPlan.width;
    expect(feet, inInclusiveRange(200, 600));
    expect(find.byKey(const Key('drawer-toggle')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('A instrução aparece só na primeira visita', (tester) async {
    await load(tester, 1366, 744);
    await showMap(tester);
    expect(
      find.textContaining('a descrição abre ao lado.'),
      findsOneWidget,
    );
    await tap(tester, find.byKey(const Key('hint-ok')));
    expect(find.byKey(const Key('hint')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const PortfolioApp());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hint')), findsNothing);
  });

  testWidgets('Celular: gaveta só com o mapa na tela, e botões dos bairros', (
    tester,
  ) async {
    await load(tester, 390, 844);
    expect(find.byKey(const Key('drawer-toggle')), findsNothing);
    await showMap(tester);
    expect(find.text('Ver os 17 projetos ▲'), findsOneWidget);
    expect(
      find.textContaining('a descrição abre aqui embaixo'),
      findsOneWidget,
    );
    await tap(tester, find.byKey(const Key('chip-games')));
    expect(
      tester.getRect(find.byKey(const Key('sign-games'))).top,
      inInclusiveRange(0, 160),
    );
    // Com os botões de cima fora da tela, a cópia fica presa no alto.
    await tap(tester, find.byKey(const Key('pinned-center')));
    expect(
      tester.getRect(find.byKey(const Key('sign-center'))).top,
      inInclusiveRange(0, 160),
    );
    await tester.tap(find.byKey(const Key('building-gerenciador-de-tarefas')));
    await tester.pumpAndSettle();
    expect(find.text('Ver mais ▲'), findsOneWidget);
    expect(panel('Abrir demo'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('drawer-toggle')));
    expect(find.text('Fechar ▼'), findsOneWidget);
    expect(find.byKey(const Key('tab-list')), findsOneWidget);
  });

  testWidgets('Capturas trocam pelas setas e ampliam', (tester) async {
    await load(tester, 1366, 744);
    await showMap(tester);
    await pick(tester, 'cinetela');
    expect(panel('Filmes em cartaz'), findsOneWidget);
    await tap(tester, find.byKey(const Key('next-photo')));
    expect(panel('2 de 4'), findsOneWidget);
    await tap(tester, find.byKey(const Key('previous-photo')));
    await tap(tester, find.byKey(const Key('previous-photo')));
    expect(panel('4 de 4'), findsOneWidget);
    await tap(tester, find.byKey(const Key('project-photo')));
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.byTooltip('Fechar imagem'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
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
    expect(
      [for (final p in places.values) p.what],
      [
        'Órbitas em 3D',
        'Leitor de placas',
        'Ingressos',
        'Pizzaria',
        'Ensalamento',
        'Tarefas',
        'Estoque',
        'Ônibus',
        'Voluntariado',
        'Pesquisa de devs',
        'Dados do clima',
        'Jogo de filmes',
        'Quadro branco',
        'Apps de Linux',
        'Chat em rede',
        'Cubo mágico',
        'Luta 2D',
      ],
    );
    expect(
      [for (final d in District.values) d.theme],
      [
        'Sistemas web',
        'Imagem e 3D',
        'Apps de celular',
        'Banco de dados',
        'Redes e sistemas',
        'Jogos',
      ],
    );
  });

  testWidgets('Diário: em andamento, concluídas e o registro escolhido', (
    tester,
  ) async {
    await load(tester, 1366, 744);
    expect(find.text('Em andamento'), findsNWidgets(2));
    expect(find.text('Concluídas'), findsOneWidget);
    expect(find.text('Estágio no Dep de CC - UEL'), findsOneWidget);
    // A missão atual já vem aberta.
    for (final point in PortfolioData.educationItems[0].highlights) {
      expect(find.text(point), findsOneWidget);
    }
    expect(find.textContaining('SMR'), findsNothing);
    await tap(tester, find.byKey(const Key('mission-2')));
    for (final point in PortfolioData.experiences[4].bullets) {
      expect(find.text(point), findsOneWidget);
    }
    await tap(tester, find.byKey(const Key('mission-6')));
    for (final point in PortfolioData.experiences[1].bullets) {
      expect(find.text(point), findsOneWidget);
    }
    expect(find.text('Concluída'), findsOneWidget);
  });

  testWidgets('Diário no celular abre o registro embaixo da missão', (
    tester,
  ) async {
    await load(tester, 390, 844);
    await tap(tester, find.byKey(const Key('mission-2')));
    final entry = tester.getRect(find.byKey(const Key('quest-entry')));
    expect(
      entry.top,
      greaterThan(tester.getRect(find.byKey(const Key('mission-2'))).bottom),
    );
    expect(
      entry.bottom,
      lessThan(tester.getRect(find.byKey(const Key('mission-3'))).top),
    );
  });

  testWidgets('Ficha, personagem que vira e disponibilidade', (tester) async {
    await load(tester, 1366, 744);
    for (final category in PortfolioData.skillCategories) {
      expect(find.text(category.title), findsOneWidget);
      for (final skill in category.skills) {
        expect(find.text(skill), findsWidgets);
      }
    }
    for (final name in ['Flutter', 'Docker', 'MySQL']) {
      expect(find.text('$name (Udemy)'), findsOneWidget);
    }
    expect(find.text(PortfolioData.profile.availabilityLabel), findsOneWidget);
    HeroSprite hero() =>
        tester.widget<HeroSprite>(find.byKey(const Key('card-hero')));
    await tap(tester, find.byKey(const Key('view-back')));
    expect(hero().facing, Facing.back);
    await tap(tester, find.byKey(const Key('view-side')));
    expect(hero().facing, Facing.side);
  });

  testWidgets('Abre no modo escuro e troca para o claro', (tester) async {
    await load(tester, 1366, 744);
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

  for (final width in [320, 360, 390, 700, 859, 860, 1024, 1180, 1280, 1920]) {
    testWidgets('Sem estouro a $width px', (tester) async {
      await load(tester, width.toDouble(), width > 1500 ? 1080 : 800);
      expect(tester.takeException(), isNull);
      await showMap(tester);
      await pick(tester, 'mao-amiga');
      await pick(tester, 'omarchy');
      expect(tester.takeException(), isNull);
      await tap(tester, find.byKey(const Key('copy-LinkedIn')));
      expect(tester.takeException(), isNull);
      if (width >= 860) return;
      await tap(tester, find.byKey(const Key('mobile-menu-button')));
      await tester.tap(find.text('Ficha').last);
      await tester.pumpAndSettle();
      expect(find.text('Ficha do personagem').hitTestable(), findsOneWidget);
    });
  }
}
