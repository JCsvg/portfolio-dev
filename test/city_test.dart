import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_jc/city/actions.dart';
import 'package:portfolio_jc/city/brush.dart';
import 'package:portfolio_jc/city/buildings.dart';
import 'package:portfolio_jc/city/city_map.dart';
import 'package:portfolio_jc/city/hero.dart';
import 'package:portfolio_jc/city/scenery.dart';
import 'package:portfolio_jc/city/vignettes.dart';
import 'package:portfolio_jc/data/portfolio_data.dart';

final plans = [widePlan, narrowPlan];

/// Percorre a rota de 2 em 2 pontos e confere que os pés estão numa rua ou numa
/// via e que não pisam em prédio.
int checkRoute(CityPlan plan, List<Offset> route, String reason) {
  var samples = 0;
  for (var i = 1; i < route.length; i++) {
    final a = route[i - 1], b = route[i];
    expect(a.dx == b.dx || a.dy == b.dy, isTrue, reason: '$reason: diagonal');
    final length = (b - a).distance;
    for (var d = 0.0; d <= length; d += 2) {
      final at = length == 0 ? a : Offset.lerp(a, b, d / length)!;
      final street = plan.streets.any((s) => at.dy >= s && at.dy <= s + 32);
      final lane = plan.lanes.any((x) => (x - at.dx).abs() < .01);
      expect(street || lane, isTrue, reason: '$reason: $at');
      // A via em pé vai só da primeira à última rua.
      expect(
        at.dy,
        inInclusiveRange(plan.streets.first, plan.streets.last + 32),
        reason: '$reason: $at',
      );
      final feet = Rect.fromCenter(center: at, width: 14, height: 4);
      for (final spot in plan.spots.values) {
        expect(feet.overlaps(spot.building), isFalse, reason: '$reason: $at');
      }
      samples++;
    }
  }
  return samples;
}

void main() {
  test('17 projetos, cada um com prédio próprio e porta na rua', () {
    expect(places, hasLength(17));
    expect(
      places.keys.toSet(),
      PortfolioData.projects.map((p) => p.id).toSet(),
    );
    expect(buildingArt.keys.toSet(), places.keys.toSet());
    expect(arrivalActions.keys.toSet(), places.keys.toSet());
    for (final plan in plans) {
      expect(plan.spots.keys.toSet(), places.keys.toSet());
      expect(plan.blocks.map((b) => b.district).toSet(), District.values.toSet());
      for (final block in plan.blocks) {
        for (final (_, ids) in block.rows) {
          for (final id in ids) {
            expect(places[id]!.district, block.district, reason: id);
          }
        }
      }
      final all = plan.spots.entries.toList();
      for (var i = 0; i < all.length; i++) {
        final spot = all[i].value;
        expect(plan.streets, contains(spot.door.dy - 24), reason: all[i].key);
        expect(spot.building.left, greaterThanOrEqualTo(0));
        expect(spot.building.right, lessThanOrEqualTo(plan.width));
        for (var j = i + 1; j < all.length; j++) {
          expect(
            spot.building.overlaps(all[j].value.building),
            isFalse,
            reason: '${all[i].key} em ${all[j].key}',
          );
        }
        for (final s in plan.streets) {
          final street = Rect.fromLTWH(0, s + 0.0, plan.width + 0.0, 32);
          expect(spot.building.overlaps(street), isFalse, reason: all[i].key);
        }
      }
    }
    expect((widePlan.width, widePlan.height), (960, 648));
    expect(narrowPlan.width, 376);
  });

  test('Nenhum caminho do personagem passa por cima de prédio', () {
    var samples = 0;
    for (final plan in plans) {
      final starts = [plan.start, for (final s in plan.spots.values) s.door];
      for (final from in starts) {
        for (final MapEntry(:key, :value) in plan.spots.entries) {
          final route = plan.route(from, value.door);
          expect(route.last, value.door);
          samples += checkRoute(plan, [from, ...route], '$from > $key');
        }
      }
    }
    expect(samples, greaterThan(20000));
  });

  test('Trocar de destino no meio do caminho também não corta quadra', () {
    final random = math.Random(7);
    final ids = places.keys.toList();
    for (final plan in plans) {
      final walker = Walker(plan.start);
      for (var i = 0; i < 600; i++) {
        final target = plan.spots[ids[random.nextInt(ids.length)]]!.door;
        if (!walker.follow(plan.route(walker.position, target))) continue;
        checkRoute(plan, walker.remaining, 'desvio $i');
        walker.advance(random.nextDouble() * 1.5);
      }
    }
  });

  test('A caminhada termina na porta em até 2,2 segundos', () {
    for (final plan in plans) {
      for (final from in plan.spots.values) {
        for (final to in plan.spots.values) {
          final walker = Walker(from.door);
          if (!walker.follow(plan.route(from.door, to.door))) continue;
          var time = 0.0;
          while (!walker.advance(.05)) {
            time += .05;
            expect(time, lessThan(2.3));
          }
          expect(walker.position, to.door);
          expect(walker.walking, isFalse);
          expect(walker.progress, closeTo(1, .001));
        }
      }
    }
  });

  test('As setas alcançam todos os prédios', () {
    for (final plan in plans) {
      final reached = {'cinetela'};
      final queue = ['cinetela'];
      for (var i = 0; i < queue.length; i++) {
        for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
          final next = plan.neighbor(queue[i], plan.start, dx, dy);
          if (next != null && reached.add(next)) queue.add(next);
        }
      }
      expect(reached, places.keys.toSet(), reason: '${plan.width}');
    }
  });

  test('Clicar na rua leva para a rua; fora dela, nada', () {
    void click(CityPlan plan, double x, double y, Offset? feet) =>
        expect(plan.streetAt(Offset(x, y)), feet, reason: '($x, $y)');
    // Meio de quarteirão e pontas da rua.
    click(widePlan, 500, 150, const Offset(500, 160));
    click(widePlan, 137, 280, const Offset(137, 294));
    click(widePlan, 2, 290, const Offset(14, 294));
    click(widePlan, 959, 580, const Offset(946, 596));
    // Cruzamento: vale a rua deitada.
    click(widePlan, 280, 150, const Offset(280, 160));
    // Via em pé, no meio e nas duas pontas.
    click(widePlan, 270, 220, const Offset(288, 220));
    click(widePlan, 690, 381, const Offset(672, 381));
    click(widePlan, 288, 170, const Offset(288, 170));
    click(widePlan, 288, 130, const Offset(288, 160));
    click(widePlan, 672, 615, const Offset(672, 596));
    // Calçada colada na rua e na via.
    click(widePlan, 500, 124, const Offset(500, 160));
    click(widePlan, 320, 220, const Offset(288, 220));
    click(widePlan, 640, 381, const Offset(672, 381));
    // Longe de rua e via.
    click(widePlan, 500, 100, null);
    click(widePlan, 480, 220, null);
    click(widePlan, 288, 60, null);
    click(widePlan, 150, 220, null);
    // Celular.
    final top = narrowPlan.streets.first;
    click(narrowPlan, 200, top + 10, Offset(200, top + 24));
    click(narrowPlan, 10, top + 60, Offset(19, top + 60));
    click(narrowPlan, 45, top + 60, Offset(19, top + 60));
    click(narrowPlan, 120, top + 60, null);
    click(narrowPlan, 19, 40, null);
  });

  test('De qualquer rua para qualquer rua, sem cortar quadra', () {
    for (final plan in plans) {
      final clicks = <Offset>{};
      for (var y = 0; y < plan.height; y += 23) {
        for (var x = 0; x < plan.width; x += 37) {
          final feet = plan.streetAt(Offset(x + 0.0, y + 0.0));
          if (feet != null) clicks.add(feet);
        }
        for (final x in plan.lanes) {
          final feet = plan.streetAt(Offset(x + 0.0, y + 0.0));
          if (feet != null) clicks.add(feet);
        }
      }
      final points = clicks.toList()..shuffle(math.Random(3));
      expect(points.length, greaterThan(60));
      for (final from in points.take(25)) {
        for (final to in points.take(80)) {
          final route = plan.route(from, to);
          expect(route.last, to);
          checkRoute(plan, [from, ...route], '$from > $to');
        }
      }
      // Clique novo no meio da caminhada, até parar no ponto.
      final random = math.Random(11);
      final walker = Walker(plan.start);
      for (var i = 0; i < 600; i++) {
        final to = points[random.nextInt(points.length)];
        if (!walker.follow(plan.route(walker.position, to))) continue;
        checkRoute(plan, walker.remaining, 'clique $i');
        walker.advance(random.nextDouble() * 1.5);
        if (!walker.walking) expect(walker.position, to);
      }
    }
  });

  test('Personagem de tranças em 64 x 64, inteiro em todas as poses', () {
    for (final facing in Facing.values) {
      for (var step = 0; step < 3; step++) {
        final pixels = heroPixels(facing, step);
        expect(pixels, hasLength(64 * 64));
        final colors = pixels.toSet();
        // Castanho das tranças e dourado das contas; nada do rosa antigo.
        expect(colors, containsAll([0xff5a3220, 0xffffcf4a]));
        expect(colors, isNot(contains(0xffff55a3)));
        // Só o contorno encosta na borda do quadro, ou nem ele.
        for (var i = 0; i < 64; i++) {
          for (final p in [i, 63 * 64 + i, i * 64, i * 64 + 63]) {
            expect(pixels[p], anyOf(0, 0xff1f142e), reason: '$facing $step');
          }
        }
        // Os pés terminam na linha 61, um de cada lado do meio.
        final feet = [
          for (var y = 59; y < 62; y++)
            for (var x = 0; x < 64; x++)
              if (pixels[y * 64 + x] != 0) x,
        ];
        expect(pixels.sublist(61 * 64, 62 * 64).any((c) => c != 0), isTrue);
        expect(feet.any((x) => x < 32), isTrue);
        expect(feet.any((x) => x > 31), isTrue);
        expect(pixels.sublist(62 * 64).every((c) => c == 0), isTrue);
      }
    }
  });

  test('Cidade, prédios, ações e cenas desenham de dia e de noite', () {
    for (final night in [false, true]) {
      final recorder = PictureRecorder();
      final brush = Brush(Canvas(recorder), night: night);
      for (final plan in plans) {
        paintScene(brush, plan);
        for (var t = 0.0; t < 8; t += .1) {
          paintAlive(brush, plan, t);
        }
      }
      for (var t = 0.0; t < 8; t += .1) {
        for (final action in arrivalActions.values) {
          action(brush, t, 100, 100);
        }
        paintCrystal(brush, t, flash: t > 4);
      }
      paintPlaza(brush);
      for (final id in buildingArt.keys) {
        paintQuestPlace(brush, id);
      }
      recorder.endRecording().dispose();
    }
  });
}
