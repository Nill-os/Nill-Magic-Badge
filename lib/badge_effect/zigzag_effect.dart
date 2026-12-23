import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class ZigzagEffect extends BadgeEffect {
  @override
  int get hashCode => 'ZigzagEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is ZigzagEffect;

  static const _amplitude = 3;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final cycle = _amplitude * 2;
    final t = animationIndex % cycle;
    final wave = t < _amplitude ? t : cycle - t;
    for (int r = 0; r < badgeHeight; r++) {
      final shift = r.isEven ? wave : -wave;
      if (shift == 0) continue;
      final row = List<bool>.from(canvas[r]);
      for (int c = 0; c < badgeWidth; c++) {
        final src = c - shift;
        canvas[r][c] = (src >= 0 && src < badgeWidth) ? row[src] : false;
      }
    }
  }
}
