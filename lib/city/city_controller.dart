/// Estado do mapa: onde o personagem está, o projeto aberto e o painel.
library;

import 'package:flutter/widgets.dart';

import '../platform/storage.dart';
import 'city_map.dart';

const _hintKey = 'porto-ipe-dica';

enum PanelTab { place, list }

class CityController extends ChangeNotifier {
  CityController({String? initial}) {
    if (places.containsKey(initial)) {
      current = place = initial;
      visited.add(initial!);
      tab = PanelTab.place;
    }
    walker = _rest();
    showHint = readStored(_hintKey) == null;
  }

  CityPlan plan = widePlan;
  late Walker walker;

  /// Projeto aberto no painel, para onde ele anda, porta em que parou e prédio
  /// sob o ponteiro.
  String? current, destination, place, hover;
  final visited = <String>{};

  /// Relógio da cidade, em segundos, e o momento da última chegada.
  double now = 0, arrivedAt = 0;
  bool reduceMotion = false;

  PanelTab tab = PanelTab.list;

  /// Gaveta do celular.
  bool drawerOpen = false;

  /// Instrução da primeira visita.
  late bool showHint;

  /// Muda a cada quadro, para repintar só o mapa e a barra do caminho.
  final frame = ValueNotifier<int>(0);

  bool get walking => walker.walking;

  Walker _rest() {
    final here = current;
    final w = Walker(here == null ? plan.start : plan.spots[here]!.door);
    if (here != null) w.facing = Facing.back;
    return w;
  }

  /// Troca a planta. Quem estava andando aparece já na porta.
  void usePlan(CityPlan next) {
    if (identical(next, plan)) return;
    plan = next;
    destination = null;
    place = current;
    walker = _rest();
  }

  void dismissHint() {
    if (!showHint) return;
    showHint = false;
    writeStored(_hintKey, '1');
    notifyListeners();
  }

  /// Escolhe um projeto: o painel abre e o personagem vai até a porta. Se já
  /// está lá, repete a ação.
  void go(String id) {
    dismissHint();
    tab = PanelTab.place;
    if (!walker.walking && place == id) {
      arrivedAt = now;
      _changed();
      return;
    }
    current = destination = id;
    _start(plan.route(walker.position, plan.spots[id]!.door));
  }

  /// Anda até um ponto da rua, sem trocar o projeto aberto.
  void walkTo(Offset point) {
    dismissHint();
    destination = hover = null;
    _start(plan.route(walker.position, point));
  }

  /// Vai ao prédio mais próximo naquela direção. Devolve o escolhido.
  String? goTowards(int dx, int dy, {String? from}) {
    final next = plan.neighbor(from ?? current, walker.position, dx, dy);
    if (next != null) go(next);
    return next;
  }

  void _start(List<Offset> route) {
    place = null;
    if (reduceMotion) {
      walker.jump(route.last);
      _arrive();
    } else if (!walker.follow(route)) {
      _arrive();
    } else {
      _changed();
    }
  }

  void _arrive() {
    final id = destination;
    if (id == null) {
      walker.facing = Facing.front;
    } else {
      place = id;
      destination = null;
      visited.add(id);
      arrivedAt = now;
      walker.facing = Facing.back;
    }
    _changed();
  }

  void tick(double seconds) {
    now += seconds;
    if (walker.advance(seconds)) _arrive();
    frame.value++;
  }

  void setHover(String? id) {
    if (hover == id) return;
    hover = id;
    _changed();
  }

  void showTab(PanelTab next) {
    tab = next;
    notifyListeners();
  }

  void openDrawer(bool open) {
    if (drawerOpen == open) return;
    drawerOpen = open;
    notifyListeners();
  }

  void _changed() {
    frame.value++;
    notifyListeners();
  }

  @override
  void dispose() {
    frame.dispose();
    super.dispose();
  }
}
