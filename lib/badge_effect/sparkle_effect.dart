import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class SparkleEffect extends BadgeEffect {
  @override
  int get hashCode => 'SparkleEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is SparkleEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    for (int i = 0; i < badgeHeight; i++) {
      for (int j = 0; j < badgeWidth; j++) {
        if (!canvas[i][j]) {
          final hash = ((i * 31 + j * 17 + animationIndex * 7) * 2654435761);
          if (hash % 40 == 0) canvas[i][j] = true;
        }
      }
    }
  }
}
