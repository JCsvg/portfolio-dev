import 'package:flutter/material.dart';

import 'game_ui.dart';
import 'pixel_loop.dart';

/// Moradores que vão e voltam pelas ruas, representando quem usa os sistemas.
class Villagers extends StatelessWidget {
  const Villagers({super.key});
  // Trecho de estrada (de, até), cor da roupa e atraso.
  static const _walks = [
    (Offset(252, 312), Offset(500, 312), Color(0xff2f9e62), 0),
    (Offset(744, 244), Offset(924, 244), Color(0xff8a4fd1), 37),
    (Offset(300, 636), Offset(600, 636), Color(0xffc4762a), 71),
  ];
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: PixelLoop(
      stepMs: 120,
      builder: (tick) => Stack(
        children: [
          for (final (i, (from, to, color, delay)) in _walks.indexed)
            () {
              final length = (to - from).distance.round();
              final step = (tick + delay) * 4 % (length * 2);
              final back = step > length;
              final at = Offset.lerp(
                from,
                to,
                (back ? length * 2 - step : step) / length,
              )!;
              return Positioned(
                key: Key('villager-$i'),
                left: at.dx - 16,
                top: at.dy - 36,
                child: Transform.flip(
                  flipX: back,
                  child: ColorFiltered(
                    colorFilter: ColorFilter.mode(color, BlendMode.modulate),
                    child: sprite(
                      'jc-side${const [0, 1, 0, 2][tick % 4]}',
                      32,
                      40,
                    ),
                  ),
                ),
              );
            }(),
        ],
      ),
    ),
  );
}
