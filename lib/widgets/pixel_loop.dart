import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Atualiza apenas a camada animada, no intervalo escolhido.
class PixelLoop extends StatefulWidget {
  const PixelLoop({super.key, required this.builder, this.stepMs = 100});
  final int stepMs;
  final Widget Function(int tick) builder;
  @override
  State<PixelLoop> createState() => _PixelLoopState();
}

class _PixelLoopState extends State<PixelLoop>
    with SingleTickerProviderStateMixin {
  int frame = 0;
  late final Ticker _ticker = createTicker((elapsed) {
    final next = elapsed.inMilliseconds ~/ widget.stepMs;
    if (next != frame) setState(() => frame = next);
  });
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ticker.stop();
      frame = 0;
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(child: widget.builder(frame));
}
