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
      if ((c * 7 + 3) % 4 != 0) continue;

      bool colHasContent = false;
      for (int r = 0; r < badgeHeight; r++) {
        if (canvas[r][c]) {
          colHasContent = true;
          break;
        }
      }
      if (colHasContent) continue;

      final seed = (c * 7 + 13) & 0xFF;
      final dropRow = (animationIndex + seed) % (badgeHeight + 8);
      for (int r = 0; r < badgeHeight; r++) {
        final dist = dropRow - r;
        if (dist >= 0 && dist < 2) canvas[r][c] = true;
      }
    }
  }
}
