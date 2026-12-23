import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class MatrixEffect extends BadgeEffect {
  @override
  int get hashCode => 'MatrixEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is MatrixEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    for (int c = 0; c < badgeWidth; c++) {
      final seed = (c * 7 + 13) & 0xFF;
      final dropRow = (animationIndex + seed) % (badgeHeight + 6);
      for (int r = 0; r < badgeHeight; r++) {
        if (!canvas[r][c]) {
          final dist = dropRow - r;
          if (dist >= 0 && dist < 4) canvas[r][c] = true;
        }
      }
    }
  }
}
