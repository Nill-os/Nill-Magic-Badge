import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class BreatheEffect extends BadgeEffect {
  @override
  int get hashCode => 'BreatheEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is BreatheEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final phase = animationIndex % 16;
    final intensity = phase < 8 ? phase : 16 - phase;
    final threshold = 8 - intensity;
    for (int i = 0; i < badgeHeight; i++) {
      for (int j = 0; j < badgeWidth; j++) {
        if (canvas[i][j] && ((i + j) % 8) < threshold) {
          canvas[i][j] = false;
        }
      }
    }
  }
}
