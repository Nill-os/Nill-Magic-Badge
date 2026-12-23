import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class FadeInEffect extends BadgeEffect {
  @override
  int get hashCode => 'FadeInEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is FadeInEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final phase = animationIndex % 20;
    final revealCol = (phase * badgeWidth / 20).round();
    for (int j = revealCol; j < badgeWidth; j++) {
      for (int i = 0; i < badgeHeight; i++) {
        canvas[i][j] = false;
      }
    }
  }
}
