/// Porto Ipê: seis bairros, um prédio por projeto, e ruas. Há duas plantas, a
/// de três colunas (computador) e a de uma (celular). Aqui não há desenho, só
/// lugares e caminhos.
library;

import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

enum District {
  center('Centro', 'Sistemas web', 0xffff8a4c),
  hill('Morro da Luneta', 'Imagem e 3D', 0xffb694ff),
  village('Vila do Ponto', 'Apps de celular', 0xff6fd08c),
  data('Bairro dos Dados', 'Banco de dados', 0xff4fd6e8),
  docks('Cais', 'Redes e sistemas', 0xff6aa6ff),
  games('Parque dos Jogos', 'Jogos', 0xffff6fae);

  const District(this.label, this.theme, this.color);
  final String label, theme;
  final int color;
}

class Place {
  const Place(this.name, this.what, this.district);

  /// Nome curto, usado no rótulo do mapa e nos botões.
  final String name;

  /// Linha sob o nome: o que é.
  final String what;
  final District district;
}

/// A ordem é a dos botões de anterior e próximo.
const places = <String, Place>{
  'sistema-solar': Place('Sistema Solar', 'Órbitas em 3D', District.hill),
  'alpr': Place('Placas', 'Leitor de placas', District.hill),
  'cinetela': Place('CineTela', 'Ingressos', District.center),
  'pizzaria': Place("Papa's Pizza", 'Pizzaria', District.center),
  'ensalamento': Place('Campus', 'Ensalamento', District.center),
  'gerenciador-de-tarefas': Place('Ritmo', 'Tarefas', District.center),
  'controle-estoque': Place('Avesso', 'Estoque', District.center),
  'mobicode': Place('MOBIcode', 'Ônibus', District.village),
  'mao-amiga': Place('Mão Amiga', 'Voluntariado', District.village),
  'surveys-so': Place('Surveys', 'Pesquisa de devs', District.data),
  'spark-clima': Place('Spark', 'Dados do clima', District.data),
  'catalogo-neo4j': Place('Cinedle', 'Jogo de filmes', District.data),
  'sdwb': Place('Quadro SDWB', 'Quadro branco', District.docks),
  'omarchy': Place('Omarchy', 'Apps de Linux', District.docks),
  'chat-online-tcp-udp': Place('Chat TCP/UDP', 'Chat em rede', District.docks),
  'cubix': Place('Cubix', 'Cubo mágico', District.games),
  'medieval-fighters': Place('Medieval Fighters', 'Luta 2D', District.games),
};

/// Uma fileira de prédios: a linha do alto e os projetos.
typedef BuildingRow = (int, List<String>);

class Block {
  const Block(this.district, this.area, this.sign, this.rows);
  final District district;
  final Rect area;

  /// Meio do alto da placa do bairro.
  final Offset sign;
  final List<BuildingRow> rows;
}

/// Lugar de um prédio na planta. O prédio ocupa 64 x 64.
class Spot {
  const Spot(this.center, this.top, this.slot, this.door);

  /// Meio e alto do prédio.
  final double center, top;

  /// Largura que sobra para o rótulo.
  final double slot;

  /// Onde o personagem para, na rua de baixo.
  final Offset door;

  Rect get building => Rect.fromLTWH(center - 32, top, 64, 64);
}

class CityPlan {
  CityPlan._(
    this.narrow,
    this.width,
    this.height,
    this.streets,
    this.lanes,
    this.water,
    this.blocks,
  ) {
    for (final block in blocks) {
      final area = block.area;
      for (final (top, ids) in block.rows) {
        final slot = area.width / ids.length;
        for (final (i, id) in ids.indexed) {
          final center = (area.left + slot * (i + .5) + .5).floorToDouble();
          final street = streets.firstWhere((s) => s >= top + 64);
          spots[id] = Spot(
            center,
            top + 0.0,
            slot,
            Offset(center, street + 24.0),
          );
        }
      }
    }
  }

  /// Uma coluna (celular) em vez de três.
  final bool narrow;
  final int width, height;

  /// Alto de cada rua deitada e meio de cada via em pé. As ruas têm 32.
  final List<int> streets, lanes;

  /// Onde começa a água.
  final int water;
  final List<Block> blocks;
  final spots = <String, Spot>{};

  Block blockOf(District d) => blocks.firstWhere((b) => b.district == d);

  /// Onde o personagem começa.
  Offset get start => Offset(narrow ? 118 : 392, streets.first + 24.0);

  /// Meia largura de uma via em pé.
  int get laneHalf => narrow ? 15 : 20;

  /// Ponto de rua ou via mais perto de [p], já no lugar dos pés. A calçada
  /// colada também vale; longe disso, nada.
  Offset? streetAt(Offset p) {
    const curb = 16.0;
    double outside(double v, num low, num high) =>
        math.max(0, math.max(low - v, v - high)).toDouble();
    Offset? best;
    var near = double.infinity;
    void offer(double away, Offset feet) {
      if (away > curb || away >= near) return;
      near = away;
      best = feet;
    }

    final x = p.dx.roundToDouble().clamp(14, width - 14).toDouble();
    for (final s in streets) {
      offer(outside(p.dy, s, s + 32), Offset(x, s + 24.0));
    }
    // As ruas entram antes: no empate do cruzamento, vale a rua deitada.
    final y = p.dy
        .roundToDouble()
        .clamp(streets.first + 24, streets.last + 24)
        .toDouble();
    for (final lane in lanes) {
      offer(
        math.max(
          outside(p.dx, lane - laneHalf, lane + laneHalf),
          outside(p.dy, streets.first, streets.last + 32),
        ),
        Offset(lane.toDouble(), y),
      );
    }
    return best;
  }

  /// Pontos de [from] até [to], só por rua e via, sem contar a partida. Os dois
  /// podem estar numa rua ou no meio de uma via.
  List<Offset> route(Offset from, Offset to) {
    double? feetOf(Offset p) {
      for (final s in streets) {
        if ((s + 24 - p.dy).abs() < 1) return s + 24.0;
      }
      return null;
    }

    double? laneOf(Offset p) {
      for (final x in lanes) {
        if ((x - p.dx).abs() < 1) return x.toDouble();
      }
      return null;
    }

    bool onStreet(Offset p) => feetOf(p) != null;

    // Clique no meio de um passo: acerta o ponto antes de virar.
    final start = Offset(laneOf(from) ?? from.dx, feetOf(from) ?? from.dy);
    if (start != from) return [start, ...route(start, to)];

    // Mesma rua, ou mesma via: vai reto.
    if (from.dy == to.dy && onStreet(from)) return [to];
    final lane = laneOf(from);
    if (lane != null && lane == laneOf(to)) return [to];
    // Quem está no meio de uma via entra e sai dela por uma das ruas.
    List<Offset> corners(Offset p) => onStreet(p)
        ? [p]
        : [for (final s in streets) Offset(laneOf(p)!, s + 24.0)];
    var best = <Offset>[];
    var score = double.infinity;
    for (final a in corners(from)) {
      for (final b in corners(to)) {
        for (final x in lanes) {
          final path = [
            if (a != from) a,
            if (a.dy != b.dy) ...[
              Offset(x.toDouble(), a.dy),
              Offset(x.toDouble(), b.dy),
            ],
            b,
            if (b != to) to,
          ];
          var length = 0.0;
          var last = from;
          for (final p in path) {
            length += (p.dx - last.dx).abs() + (p.dy - last.dy).abs();
            last = p;
          }
          if (length < score) {
            score = length;
            best = path;
          }
        }
      }
    }
    return best;
  }

  /// Prédio mais perto na direção pedida. Parte do prédio [base] ou, sem ele,
  /// da altura da cabeça do personagem em [feet].
  String? neighbor(String? base, Offset feet, int dx, int dy) {
    final spot = base == null ? null : spots[base]!;
    final from = spot == null
        ? feet - const Offset(0, 50)
        : Offset(spot.center, spot.top + 32);
    String? best;
    var score = double.infinity;
    for (final id in places.keys) {
      if (id == base) continue;
      final s = spots[id]!;
      final x = s.center - from.dx, y = s.top + 32 - from.dy;
      final ahead = x * dx + y * dy;
      final aside = (x * dy).abs() + (y * dx).abs();
      if (ahead < 20 || aside > ahead * 2.5) continue;
      if (ahead + aside * 2 < score) {
        score = ahead + aside * 2;
        best = id;
      }
    }
    return best;
  }
}

Block _block(
  District d,
  double x,
  double y,
  double w,
  double h,
  Offset sign,
  List<BuildingRow> rows,
) => Block(d, Rect.fromLTWH(x, y, w, h), sign, rows);

/// Três colunas em 960 x 648.
final CityPlan widePlan = CityPlan._(
  false,
  960,
  648,
  const [136, 270, 438, 572],
  const [288, 672],
  604,
  [
    _block(District.hill, 0, 0, 268, 320, const Offset(134, 3), const [
      (70, ['sistema-solar', 'alpr']),
    ]),
    _block(District.center, 308, 0, 344, 320, const Offset(480, 3), const [
      (70, ['cinetela', 'pizzaria', 'ensalamento']),
      (204, ['gerenciador-de-tarefas', 'controle-estoque']),
    ]),
    _block(District.village, 692, 0, 268, 320, const Offset(826, 3), const [
      (70, ['mobicode', 'mao-amiga']),
    ]),
    _block(District.data, 0, 320, 268, 284, const Offset(134, 307), const [
      (372, ['surveys-so', 'spark-clima']),
      (506, ['catalogo-neo4j']),
    ]),
    _block(District.docks, 308, 320, 344, 284, const Offset(480, 307), const [
      (506, ['sdwb', 'omarchy', 'chat-online-tcp-udp']),
    ]),
    _block(District.games, 692, 320, 268, 284, const Offset(826, 307), const [
      (372, ['cubix']),
      (506, ['medieval-fighters']),
    ]),
  ],
);

/// Uma coluna de 376 de largura, um bairro depois do outro.
final CityPlan narrowPlan = () {
  const order = <(District, List<List<String>>)>[
    (
      District.center,
      [
        ['cinetela', 'pizzaria', 'ensalamento'],
        ['gerenciador-de-tarefas', 'controle-estoque'],
      ],
    ),
    (
      District.hill,
      [
        ['sistema-solar', 'alpr'],
      ],
    ),
    (
      District.village,
      [
        ['mobicode', 'mao-amiga'],
      ],
    ),
    (
      District.data,
      [
        ['surveys-so', 'spark-clima', 'catalogo-neo4j'],
      ],
    ),
    (
      District.docks,
      [
        ['sdwb', 'omarchy', 'chat-online-tcp-udp'],
      ],
    ),
    (
      District.games,
      [
        ['medieval-fighters', 'cubix'],
      ],
    ),
  ];
  final blocks = <Block>[];
  final streets = <int>[];
  var y = 0;
  for (final (district, rows) in order) {
    final placed = <BuildingRow>[];
    var at = y + 34;
    for (final ids in rows) {
      placed.add((at + 34, ids));
      streets.add(at + 100);
      at += 132;
    }
    blocks.add(
      _block(
        district,
        38,
        y + 0.0,
        336,
        at - y + 0.0,
        Offset(206, y + 4.0),
        placed,
      ),
    );
    y = at;
  }
  return CityPlan._(true, 376, y + 44, streets, const [19], y, blocks);
}();

/// Aumento da planta que cabe em [width] x [height], em degraus que mantêm os
/// pontos inteiros.
double fitScale(CityPlan plan, double width, double height) {
  if (plan.narrow) {
    final s = width / plan.width;
    return s > 1.5 ? 1.5 : s;
  }
  final a = width / plan.width, b = height / plan.height;
  final s = a < b ? a : b;
  if (s >= 2) return 2;
  if (s >= 1.5) return 1.5;
  if (s >= .995) return 1;
  return s;
}

enum Facing { front, back, side }

/// Posição e caminhada do personagem.
class Walker {
  Walker(this.position);
  Offset position;
  Facing facing = Facing.front;

  /// 1 olha para a direita, -1 para a esquerda (só no perfil).
  int side = 1;
  List<Offset> _route = const [];
  int _next = 0;
  double _speed = 0, _total = 0, _done = 0;

  bool get walking => _route.isNotEmpty;

  /// Fração do caminho já andada.
  double get progress =>
      _total == 0 ? 1 : (_done / _total).clamp(0, 1).toDouble();

  /// Pontos que ainda faltam, contando a posição atual.
  List<Offset> get remaining => [position, ..._route.skip(_next)];

  /// Anda pelos pontos. Devolve `false` quando já está lá.
  bool follow(List<Offset> points) {
    var total = 0.0;
    var from = position;
    for (final p in points) {
      total += (p.dx - from.dx).abs() + (p.dy - from.dy).abs();
      from = p;
    }
    _done = 0;
    _total = total;
    if (total < 1) {
      _route = const [];
      return false;
    }
    _route = points;
    _next = 0;
    // Nenhuma viagem passa de 2,2 segundos.
    _speed = total / 2.2 > 260 ? total / 2.2 : 260;
    return true;
  }

  void jump(Offset p) {
    _route = const [];
    position = p;
  }

  /// Avança [seconds]. Devolve `true` no quadro em que chega.
  bool advance(double seconds) {
    if (!walking) return false;
    var left = _speed * seconds;
    while (left > 0) {
      final target = _route[_next];
      final dx = target.dx - position.dx, dy = target.dy - position.dy;
      final d = dx.abs() + dy.abs();
      if (d > 0) {
        if (dx.abs() > dy.abs()) {
          facing = Facing.side;
          side = dx > 0 ? 1 : -1;
        } else {
          facing = dy < 0 ? Facing.back : Facing.front;
        }
      }
      if (d <= left) {
        position = target;
        left -= d;
        _done += d;
        if (++_next >= _route.length) {
          _route = const [];
          return true;
        }
      } else {
        position += Offset(dx.sign * left, dy.sign * left);
        _done += left;
        left = 0;
      }
    }
    return false;
  }
}
