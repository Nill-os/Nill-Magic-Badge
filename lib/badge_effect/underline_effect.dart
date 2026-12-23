import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class UnderlineEffect extends BadgeEffect {
  @override
  int get hashCode => 'UnderlineEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is UnderlineEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final row = badgeHeight - 1;
    for (int j = 0; j < badgeWidth; j++) {
      canvas[row][j] = true;
    }
  }
}
