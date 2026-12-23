import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class CheckerboardEffect extends BadgeEffect {
  @override
  int get hashCode => 'CheckerboardEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is CheckerboardEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final phase = animationIndex % 6 < 3 ? 0 : 1;
    for (int r = 0; r < badgeHeight; r++) {
      for (int c = 0; c < badgeWidth; c++) {
        if (!canvas[r][c] && (r + c + phase) % 2 == 0) {
          canvas[r][c] = true;
        }
      }
    }
  }
}
