import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class ScannerEffect extends BadgeEffect {
  @override
  int get hashCode => 'ScannerEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is ScannerEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final pos = animationIndex % (badgeWidth * 2);
    final scanCol = pos < badgeWidth ? pos : badgeWidth * 2 - pos - 1;
    final width = 3;
    for (int j = 0; j < badgeWidth; j++) {
      final dist = (j - scanCol).abs();
      if (dist > width) {
        for (int i = 0; i < badgeHeight; i++) {
          canvas[i][j] = false;
        }
      }
    }
  }
}
