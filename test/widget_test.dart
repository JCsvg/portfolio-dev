import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:portfolio_jc/widgets/project_gallery.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_jc/app.dart';
import 'package:portfolio_jc/theme/app_theme.dart';
import 'package:portfolio_jc/widgets/project_card.dart';

void main() {
  testWidgets(
    'Renderiza seções, alterna tema, filtra projetos e abre a janela de detalhes',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(const PortfolioApp(useGoogleFonts: false));
      await tester.pump(const Duration(milliseconds: 200));

      final heroName = find.byKey(const Key('hero-name'));
      expect(heroName, findsOneWidget);
      expect(find.text('Stack técnica'), findsOneWidget);
      expect(find.text('Experiência e formação'), findsOneWidget);
      await tester.tap(find.text('Ver projetos'));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byKey(const Key('filter-all'))).dy,
        lessThan(180),
      );

      expect(find.byType(ProjectCard), findsNWidgets(16));
      final firstRow = find
          .byType(ProjectCard)
          .evaluate()
          .take(3)
          .map((e) => tester.getRect(find.byWidget(e.widget)))
          .toList();
      expect(firstRow.map((r) => r.top).toSet().length, 1);
      final viewport = find.byKey(const Key('projects-viewport'));
      final bounds = tester.getRect(viewport);
      final cards = find.byType(ProjectCard);
      expect(tester.getBottomLeft(cards.at(8)).dy, closeTo(bounds.bottom, .01));
      expect(tester.getTopLeft(cards.at(9)).dy, greaterThan(bounds.bottom));
      final scrollbar = tester.widget<Scrollbar>(find.descendant(
        of: viewport, matching: find.byType(Scrollbar),
      ));
      expect(scrollbar.thumbVisibility, isTrue);
      final controller = scrollbar.controller!;
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(cards.last).dy, closeTo(bounds.bottom, .01));
      expect(find.text('Testes e CI/CD'), findsOneWidget);
      expect(firstRow.first.width, closeTo(firstRow.first.height, .01));
      expect(find.text('Concluído'), findsNWidgets(14));
      expect(find.text('Em revisão'), findsOneWidget);
      expect(find.text('Em andamento'), findsOneWidget);
      expect(find.text('Catálogo de Filmes com Neo4j'), findsOneWidget);
      expect(find.text('Neo4j'), findsOneWidget);
      expect(find.text('MOBIcode'), findsOneWidget);
      expect(find.text('Medieval Fighters'), findsOneWidget);
      expect(find.text('Chat Online TCP/UDP'), findsOneWidget);
      for (final entry in {
        'alpr': 0xff87f5bd,
        'mao-amiga': 0xff87f5bd,
        'medieval-fighters': 0xffffde73,
        'tormenta20': 0xff9ed0ff,
      }.entries) {
        final label = find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is ProjectCard && w.project.id == entry.key,
          ),
          matching: find.textContaining(
            RegExp(r'^(Concluído|Em revisão|Em andamento)$'),
          ),
        );
        expect(tester.widget<Text>(label).style?.color, Color(entry.value));
      }
      expect(find.text('CineTela'), findsOneWidget);

      final initialThemeContext = tester.element(heroName);
      expect(Theme.of(initialThemeContext).brightness, Brightness.dark);
      expect(
        AppPalette.of(initialThemeContext).background,
        AppPalette.darkPalette.background,
      );

      await tester.tap(find.byKey(const Key('theme-toggle-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      final updatedThemeContext = tester.element(heroName);
      expect(Theme.of(updatedThemeContext).brightness, Brightness.light);
      expect(
        AppPalette.of(updatedThemeContext).background,
        AppPalette.lightPalette.background,
      );

      final mobileFilter = find.byKey(const Key('filter-mobile'));
      await tester.ensureVisible(mobileFilter);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(mobileFilter);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('MOBIcode'), findsOneWidget);
      expect(find.text('Medieval Fighters'), findsNothing);

      final detailsButton = find.byKey(const Key('project-mobicode'));
      await tester.ensureVisible(detailsButton);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(detailsButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Ferramentas usadas'), findsOneWidget);
      expect(find.text('Solução'), findsNothing);
      expect(find.text('Ver repositório'), findsOneWidget);
      expect(find.text('Ver demo'), findsNothing);
      // Sem galeria, a capa aparece inteira em 2:1.
      final cover = find.byKey(const Key('project-dialog-cover'));
      expect(cover, findsOneWidget);
      expect(tester.widget<Image>(cover).fit, BoxFit.contain);
      final coverSize = tester.getSize(cover);
      expect(coverSize.width / coverSize.height, closeTo(2, .01));
      expect(find.byTooltip('Próxima imagem'), findsNothing);
      expect(find.byType(Dialog), findsOneWidget);
      await tester.tap(find.byTooltip('Fechar projeto'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(find.text('Ferramentas usadas'), findsNothing);

      final allFilter = find.byKey(const Key('filter-all'));
      await tester.ensureVisible(allFilter);
      await tester.pumpAndSettle();
      await tester.tap(allFilter);
      await tester.pumpAndSettle();
      expect(find.byType(ProjectCard), findsNWidgets(16));
      final cinetela = find.byKey(const Key('project-cinetela'));
      await tester.ensureVisible(cinetela);
      await tester.pumpAndSettle();
      await tester.tap(cinetela);
      await tester.pumpAndSettle();
      expect(find.text('Ver repositório'), findsOneWidget);
      expect(find.text('Ver demo'), findsOneWidget);
      expect(find.byKey(const Key('project-dialog-cover')), findsNothing);
      final nextImage = find.byTooltip('Próxima imagem');
      await tester.ensureVisible(nextImage);
      await tester.tap(nextImage);
      await tester.pumpAndSettle();
      expect(find.text('Sessões do filme'), findsOneWidget);
      await tester.tap(find.byTooltip('Fechar projeto'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    },
  );

  testWidgets('Atalho / pesquisa com o filtro ativo e permite limpar', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const PortfolioApp(useGoogleFonts: false));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await tester.pumpAndSettle();
    final search = find.byType(TextField);
    expect(tester.widget<TextField>(search).focusNode!.hasFocus, isTrue);
    expect(search.hitTestable(), findsOneWidget);
    await tester.enterText(search, '  POSTGRESQL  ');
    await tester.pumpAndSettle();
    expect(find.text('CineTela'), findsOneWidget);
    expect(find.text('MOBIcode'), findsOneWidget);
    expect(find.text('Controle de Estoque'), findsNothing);
    expect(find.byType(ProjectCard), findsNWidgets(6));
    await tester.tap(find.byKey(const Key('filter-mobile')));
    await tester.pumpAndSettle();
    expect(find.text('MOBIcode'), findsOneWidget);
    expect(find.text('CineTela'), findsNothing);
    expect(find.byType(ProjectCard), findsOneWidget);
    await tester.enterText(search, 'opencv');
    await tester.pumpAndSettle();
    expect(find.text('Nenhum projeto encontrado.'), findsOneWidget);
    await tester.tap(find.byTooltip('Limpar pesquisa'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectCard), findsNWidgets(3));
    expect(find.text('Mão Amiga'), findsOneWidget);
    await tester.enterText(search, 'tracos participantes');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('project-sdwb')), findsOneWidget);
    expect(find.byType(ProjectCard), findsOneWidget);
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

  testWidgets('Renderiza viewport mobile 390x844 sem overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const PortfolioApp(useGoogleFonts: false));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const Key('mobile-menu-button')), findsOneWidget);
    expect(find.byKey(const Key('hero-name')), findsOneWidget);
    await tester.tap(find.byKey(const Key('mobile-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Projetos'));
    await tester.pumpAndSettle();
    final mobile = find.byKey(const Key('filter-mobile'));
    expect(mobile.hitTestable(), findsOneWidget);
    await tester.tap(mobile);
    await tester.pumpAndSettle();
    expect(find.text('CineTela'), findsNothing);
    await tester.tap(find.byKey(const Key('project-mobicode')));
    await tester.pumpAndSettle();
    expect(find.text('Ferramentas usadas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
