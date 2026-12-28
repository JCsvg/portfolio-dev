/// Porto Ipê: cidade fictícia de 17 x 10 blocos de 64 pontos. Cada projeto é
/// um prédio e o personagem anda só pelas ruas. Aqui não há desenho, só a
/// grade, os lugares e os caminhos.
library;

import 'dart:ui' show Offset, Rect;

const tileSize = 64;
const columns = 17, rows = 10;
const mapWidth = columns * tileSize, mapHeight = rows * tileSize;

/// # rua, = ponte, W rio e mar, D píer, b barco, f farol, H morro, I ipê,
/// T árvore, A araucária, L poste, K banco, F canteiro, P praça, o chafariz,
/// R pedra, n moinho, q quiosque, c coreto, h horta, e estátua, s balanço,
/// m amarelinha, j jardim, z bicicletas.
const cityGrid = [
  'HHHHH..I.nW..A.IT',
  'H.H.HL.I.qWA.L.cT',
  '##########=######',
  'A.PPP#.K.hWW.#.IA',
  'T.PoP#.e.LIW.#.sm',
  '###########=#####',
  '..T.j#L.AIWW.#.z.',
  'K.L.I#T.RAWL.#.F.',
  '##########=######',
  'WDDWbWDDDWWWDDbfW',
];

typedef Tile = ({int c, int l});

enum District {
  center('Centro'),
  hill('Morro da Luneta'),
  data('Bairro dos Dados'),
  village('Vila do Ponto'),
  docks('Cais'),
  games('Parque dos Jogos');

  const District(this.label);
  final String label;
}

class Place {
  const Place(this.name, this.c, this.l, this.district);

  /// Nome curto, usado no rótulo do mapa e nos botões.
  final String name;

  /// Bloco do prédio.
  final int c, l;
  final District district;
  Tile get building => (c: c, l: l);

  /// Bloco de rua em frente à porta.
  Tile get stop => (c: c, l: l + 1);
}

/// A ordem é a dos botões de anterior e próximo.
const places = <String, Place>{
  'cinetela': Place('CineTela', 8, 1, District.center),
  'pizzaria': Place("Papa's Pizza", 6, 4, District.center),
  'ensalamento': Place('Campus', 6, 1, District.center),
  'gerenciador-de-tarefas': Place('Ritmo', 8, 4, District.center),
  'controle-estoque': Place('Avesso', 7, 7, District.center),
  'sistema-solar': Place('Sistema Solar', 1, 1, District.hill),
  'alpr': Place('Placas', 3, 1, District.hill),
  'surveys-so': Place('Surveys', 1, 7, District.data),
  'spark-clima': Place('Spark', 3, 7, District.data),
  'catalogo-neo4j': Place('Cinedle', 1, 4, District.data),
  'mobicode': Place('MOBIcode', 12, 1, District.village),
  'mao-amiga': Place('Mão Amiga', 14, 1, District.village),
  'sdwb': Place('Quadro SDWB', 12, 7, District.docks),
  'omarchy': Place('Omarchy', 14, 7, District.docks),
  'chat-online-tcp-udp': Place('Chat TCP/UDP', 16, 7, District.docks),
  'medieval-fighters': Place('Medieval Fighters', 12, 4, District.games),
  'cubix': Place('Cubix', 14, 4, District.games),
};

/// Caractere do bloco. Fora da grade é grama.
String tileAt(int c, int l) =>
    (c < 0 || l < 0 || c >= columns || l >= rows) ? '.' : cityGrid[l][c];

bool isStreet(int c, int l) {
  if (c < 0 || l < 0 || c >= columns || l >= rows) return false;
  final k = cityGrid[l][c];
  return k == '#' || k == '=';
}

bool isWater(int c, int l) => 'Wbf'.contains(tileAt(c, l)) || l >= rows;

final Map<Tile, String> buildings = {
  for (final e in places.entries) e.value.building: e.key,
};

final Map<Tile, String> stops = {
  for (final e in places.entries) e.value.stop: e.key,
};

/// Onde ficam os pés do personagem dentro de um bloco.
Offset footOf(Tile t) => Offset(t.c * tileSize + 32.0, t.l * tileSize + 50.0);

Tile tileOf(Offset p) =>
    (c: (p.dx / tileSize).floor(), l: (p.dy / tileSize).floor());

/// Caixa do desenho do personagem com os pés em [foot].
Rect heroBox(Offset foot) => Rect.fromLTWH(foot.dx - 16, foot.dy - 43, 32, 44);

/// Projeto com a porta mais perto do bloco.
String nearestPlace(Tile t) {
  var best = places.keys.first, distance = 1 << 30;
  for (final e in places.entries) {
    final s = e.value.stop;
    final d = (s.c - t.c).abs() + (s.l - t.l).abs();
    if (d < distance) {
      distance = d;
      best = e.key;
    }
  }
  return best;
}

/// Caminho em largura que só passa por bloco de rua, com origem e destino.
List<Tile>? pathBetween(Tile from, Tile to) {
  final previous = <Tile, Tile?>{from: null};
  final queue = [from];
  for (var i = 0; i < queue.length; i++) {
    final here = queue[i];
    if (here == to) break;
    for (final (dc, dl) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
      final next = (c: here.c + dc, l: here.l + dl);
      if (isStreet(next.c, next.l) && !previous.containsKey(next)) {
        previous[next] = here;
        queue.add(next);
      }
    }
  }
  if (!previous.containsKey(to)) return null;
  final path = <Tile>[];
  for (Tile? t = to; t != null; t = previous[t]) {
    path.add(t);
  }
  return path.reversed.toList();
}

enum Facing { front, back, side }

/// Posição e caminhada do personagem.
class Walker {
  Walker(Tile start) : position = footOf(start);
  Offset position;
  Facing facing = Facing.back;

  /// 1 olha para a direita, -1 para a esquerda (só no perfil).
  int side = 1;
  List<Offset> _route = const [];
  int _next = 0;
  double _speed = 0;

  Tile get tile => tileOf(position);
  bool get walking => _route.isNotEmpty;

  /// Pontos que ainda faltam, contando a posição atual.
  List<Offset> get remaining => [position, ..._route.skip(_next)];

  void turn(int dc, int dl) {
    if (dc != 0) {
      facing = Facing.side;
      side = dc > 0 ? 1 : -1;
    } else {
      facing = dl < 0 ? Facing.back : Facing.front;
    }
  }

  /// Anda pelos blocos pedidos. Devolve `false` quando já está lá.
  bool follow(List<Tile> tiles) {
    final points = [position, ...tiles.map(footOf)];
    // No meio de um trecho, não volta ao centro do bloco antes de seguir.
    if (points.length > 2) {
      final a = points[0], b = points[1], c = points[2];
      if ((a.dx == b.dx && b.dx == c.dx) || (a.dy == b.dy && b.dy == c.dy)) {
        points.removeAt(1);
      }
    }
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      total +=
          (points[i].dx - points[i - 1].dx).abs() +
          (points[i].dy - points[i - 1].dy).abs();
    }
    if (total == 0) {
      _route = const [];
      return false;
    }
    _route = points;
    _next = 1;
    // Nenhuma viagem passa de 2,6 segundos.
    _speed = total / 2.6 > 230 ? total / 2.6 : 230;
    return true;
  }

  void jump(Tile t) {
    _route = const [];
    position = footOf(t);
  }

  /// Avança [seconds]. Devolve `true` no quadro em que chega.
  bool advance(double seconds) {
    if (!walking) return false;
    var left = _speed * seconds;
    while (left > 0) {
      final target = _route[_next];
      final dx = target.dx - position.dx, dy = target.dy - position.dy;
      final d = dx.abs() + dy.abs();
      if (d > 0) turn(dx.sign.toInt(), dy.sign.toInt());
      if (d <= left) {
        position = target;
        left -= d;
        if (++_next >= _route.length) {
          _route = const [];
          return true;
        }
      } else {
        position += Offset(dx.sign * left, dy.sign * left);
        left = 0;
      }
    }
    return false;
  }
}
