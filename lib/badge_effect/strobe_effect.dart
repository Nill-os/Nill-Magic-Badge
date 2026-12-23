import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class StrobeEffect extends BadgeEffect {
  @override
  int get hashCode => 'StrobeEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is StrobeEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final on = animationIndex % 4 == 0;
    if (!on) {
      for (int i = 0; i < badgeHeight; i++) {
        for (int j = 0; j < badgeWidth; j++) {
          canvas[i][j] = false;
        }
      }
    }
  }
}
