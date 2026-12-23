import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class BorderEffect extends BadgeEffect {
  @override
  int get hashCode => 'BorderEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is BorderEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    for (int i = 0; i < badgeHeight; i++) {
      canvas[i][0] = true;
      if (badgeWidth > 1) canvas[i][badgeWidth - 1] = true;
    }
    for (int j = 0; j < badgeWidth; j++) {
      canvas[0][j] = true;
      canvas[badgeHeight - 1][j] = true;
    }
  }
}
