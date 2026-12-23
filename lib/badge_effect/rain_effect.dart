import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class RainEffect extends BadgeEffect {
  @override
  int get hashCode => 'RainEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is RainEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final phase = animationIndex % badgeHeight;
    for (int j = 0; j < badgeWidth; j++) {
      final dropRow = (phase + j * 3) % badgeHeight;
      canvas[dropRow][j] = true;
      if (dropRow + 1 < badgeHeight) canvas[dropRow + 1][j] = true;
    }
  }
}
