import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class FadeOutEffect extends BadgeEffect {
  @override
  int get hashCode => 'FadeOutEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is FadeOutEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final phase = animationIndex % 20;
    final eraseCol = (phase * badgeWidth / 20).round();
    for (int j = 0; j < eraseCol; j++) {
      for (int i = 0; i < badgeHeight; i++) {
        canvas[i][j] = false;
      }
    }
  }
}
