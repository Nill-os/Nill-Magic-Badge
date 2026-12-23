import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class ZigzagEffect extends BadgeEffect {
  @override
  int get hashCode => 'ZigzagEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is ZigzagEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final offset = animationIndex % (badgeWidth * 2);
    for (int r = 0; r < badgeHeight; r++) {
      final shift = (r.isEven ? offset : badgeWidth - offset) % badgeWidth;
      final row = List<bool>.from(canvas[r]);
      for (int c = 0; c < badgeWidth; c++) {
        canvas[r][c] = row[(c + shift) % badgeWidth];
      }
    }
  }
}
