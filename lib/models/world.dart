import 'dart:ui';

import 'portfolio_models.dart';

const regions = {
  ProjectCategory.fullStack: 'Vila Web',
  ProjectCategory.mobile: 'Porto Mobile',
  ProjectCategory.dataSql: 'Minas de Dados',
  ProjectCategory.systems: 'Torre dos Sistemas',
};

class Place {
  const Place(this.name, this.stop, {this.right = false});
  final String name;
  final Offset stop;
  final bool right;
  Offset get building => stop + Offset(right ? 56 : -56, -28);
}

const towerDoor = Offset(1080, 556);
const towerRoof = Offset(1080, 392);

bool insideTower(Offset point) =>
    point.dx == towerDoor.dx &&
    point.dy < towerDoor.dy &&
    point.dy > towerRoof.dy;

double towerProgress(Offset point) =>
    (towerDoor.dy - point.dy) / (towerDoor.dy - towerRoof.dy);

// A entrada e a saída ocupam as extremidades do percurso.
int towerFloor(Offset point) {
  final progress = towerProgress(point);
  if (progress < .16 || progress >= .84) return -1;
  return ((progress - .16) / .17).floor().clamp(0, 3);
}

/// Estado de uma porta da torre para o ponto em que o personagem está.
/// `open` é quanto as folhas estão recolhidas e `inside` é quanto ele já passou
/// do batente (0 na frente da porta, 1 escondido lá dentro), de 0 a 1.
({double open, double inside}) towerPassage(Offset door, Offset point) {
  if (!insideTower(point)) {
    // A porta de baixo abre enquanto ele chega e fecha quando se afasta.
    final near = door == towerDoor && point.dy == door.dy
        ? (1 - (point.dx - door.dx).abs() / 56).clamp(0.0, 1.0)
        : 0.0;
    return (open: near, inside: 0);
  }
  final progress = towerProgress(point);
  // 0 no batente, 1 no fim do trecho da porta.
  final depth = (door == towerDoor ? progress : 1 - progress) / .16;
  if (depth >= 1) return (open: 0, inside: 1);
  final closing = 1 - ((depth - .6) / .4).clamp(0.0, 1.0);
  if (door == towerDoor) {
    return (open: closing, inside: (depth / .6).clamp(0.0, 1.0));
  }
  // No telhado ele começa de porta fechada: ela abre antes de ele entrar.
  return (
    open: depth < .15 ? depth / .15 : closing,
    inside: ((depth - .15) / .45).clamp(0.0, 1.0),
  );
}

const places = {
  'cinetela': Place('CineTela', Offset(180, 196)),
  'pizzaria': Place("Papa’s Pizza", Offset(392, 104)),
  'ensalamento': Place('Campus', Offset(252, 312)),
  'gerenciador-de-tarefas': Place('Ritmo', Offset(448, 224)),
  'rpgpedia': Place('RPGPedia', Offset(232, 104)),
  'mobicode': Place('MOBIcode', Offset(796, 132), right: true),
  'mao-amiga': Place('Mão Amiga', Offset(944, 244), right: true),
  'surveys-so': Place('Surveys', Offset(288, 496)),
  'spark-clima': Place('Spark', Offset(484, 496)),
  'controle-estoque': Place('Estoque', Offset(336, 636)),
  'catalogo-neo4j': Place('Neo4j', Offset(520, 636)),
  'tormenta20': Place('Tormenta20', Offset(168, 636)),
  'alpr': Place('Placas', Offset(720, 496), right: true),
  'cubix': Place('Cubix', Offset(884, 496), right: true),
  'sistema-solar': Place('Sistema Solar', towerRoof, right: true),
  'sdwb': Place('Quadro branco', Offset(676, 636), right: true),
  'chat-online-tcp-udp': Place('Chat TCP/UDP', Offset(864, 636), right: true),
  'medieval-fighters': Place(
    'Medieval Fighters',
    Offset(1052, 636),
    right: true,
  ),
};

// Cada trecho liga duas esquinas. O desenho e a caminhada usam a mesma rede.
const roads = [
  [
    Offset(232, 104),
    Offset(392, 104),
    Offset(512, 104),
    Offset(512, 224),
    Offset(512, 312),
    Offset(512, 360),
    Offset(608, 360),
  ],
  [
    Offset(180, 196),
    Offset(280, 196),
    Offset(280, 224),
    Offset(448, 224),
    Offset(512, 224),
  ],
  [Offset(252, 312), Offset(512, 312)],
  [
    Offset(608, 360),
    Offset(720, 360),
    Offset(720, 244),
    Offset(720, 132),
    Offset(796, 132),
  ],
  [Offset(720, 244), Offset(944, 244)],
  [Offset(608, 360), Offset(608, 496), Offset(608, 636)],
  [
    Offset(288, 496),
    Offset(484, 496),
    Offset(608, 496),
    Offset(720, 496),
    Offset(884, 496),
    Offset(948, 496),
    Offset(948, 556),
    towerDoor,
    towerRoof,
  ],
  [
    Offset(168, 636),
    Offset(336, 636),
    Offset(520, 636),
    Offset(608, 636),
    Offset(676, 636),
    Offset(864, 636),
    Offset(1052, 636),
  ],
];

bool onSegment(Offset p, Offset a, Offset b) =>
    ((p - a).distance + (b - p).distance - (b - a).distance).abs() < 0.001;

class Walk {
  Walk(this.points);
  final List<Offset> points;
  // A travessia interna dura sete vezes mais para mostrar portas e andares.
  double _durationUnits(Offset a, Offset b) =>
      (a - b).distance * (insideTower((a + b) / 2) ? 7 : 1);

  late final double length = [
    for (int i = 1; i < points.length; i++)
      _durationUnits(points[i - 1], points[i]),
  ].fold(0.0, (a, b) => a + b);

  ({Offset position, Offset heading}) at(double fraction) {
    var remaining = length * fraction;
    for (var i = 1; i < points.length; i++) {
      final vector = points[i] - points[i - 1];
      final units = _durationUnits(points[i - 1], points[i]);
      if (remaining < units) {
        return (
          position: points[i - 1] + vector * (remaining / units),
          heading: vector,
        );
      }
      remaining -= units;
    }
    return (position: points.last, heading: Offset.zero);
  }

  // Uma troca de destino entre esquinas abre duas saídas a partir dos pés do personagem.
  factory Walk.between(Offset start, Offset goal) {
    final graph = <Offset, Set<Offset>>{};
    void link(Offset a, Offset b) {
      (graph[a] ??= {}).add(b);
      (graph[b] ??= {}).add(a);
    }

    for (final road in roads) {
      for (var i = 1; i < road.length; i++) {
        final a = road[i - 1], b = road[i];
        link(a, b);
        if (start != a && start != b && onSegment(start, a, b)) {
          link(start, a);
          link(start, b);
        }
      }
    }
    final costs = {start: 0.0};
    final previous = <Offset, Offset>{};
    final pending = {start};
    while (pending.isNotEmpty) {
      final here = pending.reduce((a, b) => costs[a]! < costs[b]! ? a : b);
      if (here == goal) {
        final result = [goal];
        while (result.last != start) {
          result.add(previous[result.last]!);
        }
        return Walk(result.reversed.toList());
      }
      pending.remove(here);
      for (final next in graph[here]!) {
        final cost = costs[here]! + (next - here).distance;
        if (cost < (costs[next] ?? double.infinity)) {
          costs[next] = cost;
          previous[next] = here;
          pending.add(next);
        }
      }
    }
    throw StateError('Destino fora da trilha: $goal');
  }
}
