import 'dart:math' as math;
import 'dart:ui';

/// Mapa do Brasil em uma grade de 136x82 células de meio grau. Cada projeto é
/// uma cidade e o personagem anda só pelas células de estrada.
const gridWidth = 136, gridHeight = 82;
const _west = -88.0, _north = 6.0, _degrees = .5;

typedef Cell = ({int x, int y});

/// Posição na grade, sem arredondar, de uma longitude e latitude.
Offset project(double lon, double lat) =>
    Offset((lon - _west) / _degrees, (_north - lat) / _degrees);

Cell _cell(double lon, double lat) {
  final p = project(lon, lat);
  return (x: p.dx.round(), y: p.dy.round());
}

/// Desenho do ponto no mapa.
enum CityArt { tree, towers, house, beach, square, arcade, works }

class Place {
  const Place(this.city, this.name, this.lon, this.lat, this.art);
  final String city, name;
  final double lon, lat;
  final CityArt art;
  Cell get cell => _cell(lon, lat);
}

const places = {
  'cinetela': Place('Rio de Janeiro', 'CineTela', -42.8, -22.4, CityArt.house),
  'pizzaria': Place('São Paulo', 'Pizzaria', -46.4, -23.6, CityArt.towers),
  'ensalamento': Place('Porto Alegre', 'Campus', -51.4, -30, CityArt.house),
  'gerenciador-de-tarefas': Place('Salvador', 'Ritmo', -39, -13, CityArt.beach),
  'mobicode': Place('Londrina', 'MOBIcode', -52.6, -22.6, CityArt.towers),
  'mao-amiga': Place(
    'Belo Horizonte',
    'Mão Amiga',
    -43.6,
    -18.4,
    CityArt.works,
  ),
  'sdwb': Place('Belém', 'Quadro Branco SDWB', -48.6, -1.8, CityArt.house),
  'surveys-so': Place('Cuiabá', 'Surveys', -56.2, -14.8, CityArt.towers),
  'spark-clima': Place('Manaus', 'Clima e carbono', -60, -3, CityArt.house),
  'controle-estoque': Place('Recife', 'Avesso', -35.6, -8.6, CityArt.beach),
  'catalogo-neo4j': Place(
    'Fernando de Noronha',
    'Nexo de filmes',
    -32.6,
    -3.8,
    CityArt.arcade,
  ),
  'alpr': Place('Goiânia', 'Placas', -50.4, -18.4, CityArt.works),
  'cubix': Place('Brasília', 'Cubix', -47.6, -14.6, CityArt.square),
  'sistema-solar': Place(
    'Palmas',
    'Sistema solar',
    -48.4,
    -9.6,
    CityArt.arcade,
  ),
  'chat-online-tcp-udp': Place(
    'Porto Velho',
    'Chat TCP/UDP',
    -63.6,
    -9,
    CityArt.towers,
  ),
  'medieval-fighters': Place(
    'Campo Grande',
    'Medieval Fighters',
    -55,
    -21,
    CityArt.beach,
  ),
};

/// Curvas de estrada que não são parada: Curitiba e Fortaleza.
final _bends = {'cwb': _cell(-49.3, -26), 'for': _cell(-39, -4.4)};

const _links =
    'chat-online-tcp-udp:spark-clima spark-clima:sdwb sdwb:for '
    'for:catalogo-neo4j for:controle-estoque '
    'controle-estoque:gerenciador-de-tarefas gerenciador-de-tarefas:mao-amiga '
    'mao-amiga:cinetela cinetela:pizzaria pizzaria:cwb cwb:ensalamento '
    'pizzaria:mobicode mobicode:cwb mobicode:medieval-fighters '
    'medieval-fighters:surveys-so surveys-so:chat-online-tcp-udp '
    'surveys-so:alpr alpr:cubix cubix:sistema-solar sistema-solar:sdwb '
    'cubix:mao-amiga cubix:gerenciador-de-tarefas alpr:mobicode';

final List<(String, String)> _edges = [
  for (final link in _links.split(' '))
    (link.split(':').first, link.split(':').last),
];

Cell _node(String id) => places[id]?.cell ?? _bends[id]!;

/// Células de cada trecho, sempre andando em cruz (sem diagonal).
final Set<Cell> roads = () {
  final cells = <Cell>{};
  for (final (from, to) in _edges) {
    var (:x, :y) = _node(from);
    final end = _node(to);
    final dx = (end.x - x).abs(), dy = (end.y - y).abs();
    final sx = (end.x - x).sign, sy = (end.y - y).sign;
    var ix = 0, iy = 0;
    cells.add((x: x, y: y));
    while (ix < dx || iy < dy) {
      if ((.5 + ix) / math.max(dx, 1e-9) < (.5 + iy) / math.max(dy, 1e-9)) {
        x += sx;
        ix++;
      } else {
        y += sy;
        iy++;
      }
      cells.add((x: x, y: y));
    }
  }
  return cells;
}();

/// Cidades ligadas a [id] por estrada, atravessando as curvas.
Set<String> neighbors(String id) {
  final found = <String>{}, seen = {id}, pending = [id];
  while (pending.isNotEmpty) {
    final here = pending.removeLast();
    for (final (a, b) in _edges) {
      final next = a == here
          ? b
          : b == here
          ? a
          : null;
      if (next == null || !seen.add(next)) continue;
      if (places.containsKey(next)) {
        found.add(next);
      } else {
        pending.add(next);
      }
    }
  }
  return found;
}

/// Cidade para onde a seta leva a partir de [from]. Sem filtro segue a estrada,
/// com filtro escolhe entre os projetos que sobraram. `null` sem saída.
String? cityToward(String from, int dx, int dy, Set<String> matches) {
  final origin = places[from]!.cell;
  final filtered = matches.length < places.length;
  String? best;
  var score = .0;
  for (final id in filtered ? matches : neighbors(from)) {
    if (id == from) continue;
    final cell = places[id]!.cell;
    final vx = cell.x - origin.x, vy = cell.y - origin.y;
    final distance = math.sqrt(vx * vx + vy * vy);
    final cosine = (vx * dx + vy * dy) / distance;
    if (cosine <= .3) continue;
    final value = filtered ? cosine * cosine / distance : cosine;
    if (value > score) {
      score = value;
      best = id;
    }
  }
  return best;
}

/// Caminho mais curto pelas estradas, incluindo a origem e o destino.
List<Cell> pathBetween(Cell from, Cell to) {
  final previous = <Cell, Cell?>{from: null};
  final queue = [from];
  for (var i = 0; i < queue.length; i++) {
    final here = queue[i];
    if (here == to) break;
    for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
      final next = (x: here.x + dx, y: here.y + dy);
      if (roads.contains(next) && !previous.containsKey(next)) {
        previous[next] = here;
        queue.add(next);
      }
    }
  }
  if (!previous.containsKey(to)) {
    throw StateError('Destino fora da estrada: $to');
  }
  final path = <Cell>[];
  for (Cell? cell = to; cell != null; cell = previous[cell]) {
    path.add(cell);
  }
  return path.reversed.toList();
}

const _brazil = <double>[
  -51.6, 4.4, -50.7, 2.1, -49.9, 1.2, -50.4, .2, -48.5, -.2, -48.4, -1.2, //
  -46.6, -1, -44.7, -1.7, -44.4, -2.6, -43.4, -2.4, -41.8, -2.8, -40, -2.8,
  -38.5, -3.7, -37.2, -4.8, -35.3, -5.2, -34.8, -7.1, -34.9, -8.1, -35.7, -9.7,
  -37.1, -11, -38.5, -13, -39, -14.8, -38.9, -16.5, -39.3, -17.9, -39.7, -19.3,
  -40.3, -20.3, -41, -22, -42, -23, -43.2, -23, -44.7, -23.1, -46.3, -24, -48,
  -25.2, -48.6, -26.3, -48.5, -27.8, -49.7, -29.3, -51.2, -31, -52.1, -32.2,
  -53.4, -33.7, -53.5, -32.6, -54.9, -31.5, -56, -30.8, -57.6, -30.2, -56,
  -28.5, -54.6, -27.5, -53.7, -27.1, -53.7, -26.3, -54.6, -25.6, -54.3, -24.1,
  -55.4, -24, -55.7, -22.4, -57.9, -22.1, -57.9, -20, -58.2, -19.8, -57.5,
  -18.2, -58.4, -17.2, -58.4, -16.3, -60.2, -16.3, -60.5, -13.8, -62.1, -13.2,
  -63.9, -12.5, -65, -11.7, -65.3, -9.7, -66.6, -9.9, -68.7, -11.1, -69.6,
  -10.9, -70.6, -11, -70.6, -9.5, -72.2, -10, -72.4, -9.5, -73.2, -9.4, -73,
  -8.9, -74, -7.5, -73.1, -6.5, -72.9, -5.2, -70.2, -4.3, -69.9, -4.2, -69.4,
  -1.1, -69.8, -.5, -70, .6, -69.1, .6, -69.8, 1.1, -69.8, 1.7, -67.9, 1.7,
  -67.1, 1.2, -66.3, .7, -65.5, .9, -64.1, 1.6, -63.4, 2.2, -64.2, 4.1, -62.8,
  4, -60.7, 5.2, -60, 5, -59.6, 4, -59.9, 2.4, -59, 1.3, -56.5, 1.9, -55.9,
  2.5, -54.6, 2.3, -52.9, 2.2,
];

const _southAmerica = <double>[
  -81, -4, -79, 1, -77, 8, -72, 12, -62, 10.5, -59, 8, -52, 4.6, -50, 0, -35, //
  -6, -39, -14, -48, -26, -53, -34, -57, -35, -57, -38, -62, -39, -65, -45, -68,
  -52, -74, -52, -74, -40, -71, -30, -70, -18, -76, -14,
];

bool _inside(double lon, double lat, List<double> polygon) {
  var inside = false;
  for (var i = 0, j = polygon.length - 2; i < polygon.length; j = i, i += 2) {
    final a = polygon[i], b = polygon[i + 1];
    final x = polygon[j], y = polygon[j + 1];
    if ((b > lat) != (y > lat) && lon < (x - a) * (lat - b) / (y - b) + a) {
      inside = !inside;
    }
  }
  return inside;
}

enum Terrain { sea, neighbor, brazil }

/// `terrain[y][x]`. A ilha de Noronha é ampliada para caber um ponto.
final List<List<Terrain>> terrain = () {
  final rows = [
    for (var y = 0; y < gridHeight; y++)
      [
        for (var x = 0; x < gridWidth; x++)
          () {
            final lon = _west + x * _degrees, lat = _north - y * _degrees;
            if (_inside(lon, lat, _brazil)) return Terrain.brazil;
            return _inside(lon, lat, _southAmerica)
                ? Terrain.neighbor
                : Terrain.sea;
          }(),
      ],
  ];
  final island = places['catalogo-neo4j']!.cell;
  for (final (dx, dy) in const [(0, 0), (1, 0), (0, 1), (1, 1)]) {
    rows[island.y + dy][island.x + dx] = Terrain.brazil;
  }
  return rows;
}();

/// Longitude e latitude do canto de uma célula.
(double, double) cellDegrees(int x, int y) =>
    (_west + x * _degrees, _north - y * _degrees);
