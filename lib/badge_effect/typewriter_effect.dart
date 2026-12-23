import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class TypewriterEffect extends BadgeEffect {
  @override
  int get hashCode => 'TypewriterEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is TypewriterEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final revealCol = animationIndex % (badgeWidth + 8);
    for (int r = 0; r < badgeHeight; r++) {
      for (int c = 0; c < badgeWidth; c++) {
        if (c > revealCol) canvas[r][c] = false;
      }
    }
    if (revealCol < badgeWidth) {
      final cursorCol = revealCol;
      for (int r = 0; r < badgeHeight; r++) {
        canvas[r][cursorCol] = animationIndex % 4 < 2;
      }
    }
  }
}
