import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class PulseEffect extends BadgeEffect {
  @override
  int get hashCode => 'PulseEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is PulseEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final phase = animationIndex % 10;
    final margin = phase < 5 ? phase : 10 - phase;
    for (int i = 0; i < badgeHeight; i++) {
      for (int j = 0; j < badgeWidth; j++) {
        if (i < margin || i >= badgeHeight - margin ||
            j < margin || j >= badgeWidth - margin) {
          canvas[i][j] = false;
        }
      }
    }
  }
}
