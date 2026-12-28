import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_jc/city/actions.dart';
import 'package:portfolio_jc/city/brush.dart';
import 'package:portfolio_jc/city/buildings.dart';
import 'package:portfolio_jc/city/city_map.dart';
import 'package:portfolio_jc/city/scenery.dart';
import 'package:portfolio_jc/data/portfolio_data.dart';

/// Retângulos de todos os blocos com prédio.
final blocks = [
  for (final t in buildings.keys)
    Rect.fromLTWH(
      t.c * tileSize + 0.0,
      t.l * tileSize + 0.0,
      tileSize + 0.0,
      tileSize + 0.0,
    ),
];

/// Percorre a rota do personagem de 2 em 2 pontos e confere que ele está na
/// rua e que o desenho dele não encosta em bloco de prédio.
int checkRoute(Walker walker, String reason) {
  var samples = 0;
  final route = walker.remaining;
  for (var i = 1; i < route.length; i++) {
    final a = route[i - 1], b = route[i];
    expect(a.dx == b.dx || a.dy == b.dy, isTrue, reason: '$reason: diagonal');
    final length = (b - a).distance;
    for (var d = 0.0; d <= length; d += 2) {
      final at = length == 0 ? a : Offset.lerp(a, b, d / length)!;
      final tile = tileOf(at);
      expect(isStreet(tile.c, tile.l), isTrue, reason: '$reason: $at');
      final hero = heroBox(at);
      for (final block in blocks) {
        expect(hero.overlaps(block), isFalse, reason: '$reason: $at em $block');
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
    expect(buildings, hasLength(17));
    expect(stops, hasLength(17));
    expect(buildingArt.keys.toSet(), places.keys.toSet());
    expect(arrivalActions.keys.toSet(), places.keys.toSet());
    expect(cityGrid, hasLength(rows));
    for (final row in cityGrid) {
      expect(row, hasLength(columns));
    }
    for (final place in places.values) {
      expect(isStreet(place.c, place.l), isFalse, reason: place.name);
      expect(isStreet(place.stop.c, place.stop.l), isTrue, reason: place.name);
    }
  });

  test('Nenhum caminho do personagem passa por cima de prédio', () {
    var samples = 0;
    for (final from in places.entries) {
      for (final to in places.entries) {
        if (from.key == to.key) continue;
        final path = pathBetween(from.value.stop, to.value.stop)!;
        expect(path.first, from.value.stop);
        expect(path.last, to.value.stop);
        final walker = Walker(from.value.stop);
        expect(walker.follow(path), isTrue);
        samples += checkRoute(walker, '${from.key} > ${to.key}');
      }
    }
    expect(samples, greaterThan(20000));
  });

  test('Trocar de destino no meio do caminho também não corta quadra', () {
    final random = math.Random(7);
    final ids = places.keys.toList();
    final walker = Walker(places[ids.first]!.stop);
    for (var i = 0; i < 600; i++) {
      final target = places[ids[random.nextInt(ids.length)]]!.stop;
      final path = pathBetween(walker.tile, target)!;
      if (!walker.follow(path)) continue;
      checkRoute(walker, 'desvio $i');
      walker.advance(random.nextDouble() * 1.5);
    }
  });

  test('A caminhada termina na porta em até 2,6 segundos', () {
    for (final from in places.values) {
      for (final to in places.values) {
        final walker = Walker(from.stop);
        if (!walker.follow(pathBetween(from.stop, to.stop)!)) continue;
        var time = 0.0;
        while (!walker.advance(.05)) {
          time += .05;
          expect(time, lessThan(2.7));
        }
        expect(walker.position, footOf(to.stop));
        expect(walker.walking, isFalse);
      }
    }
  });

  test('Cenário, prédios e ações desenham de dia e de noite', () {
    for (final night in [false, true]) {
      final recorder = PictureRecorder();
      final brush = Brush(Canvas(recorder), night: night);
      paintScene(brush);
      for (var t = 0.0; t < 8; t += .1) {
        paintAlive(brush, t);
        for (final action in arrivalActions.values) {
          action(brush, t, 100, 100);
        }
      }
      recorder.endRecording().dispose();
    }
  });
}
