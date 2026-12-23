import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class HeartbeatEffect extends BadgeEffect {
  @override
  int get hashCode => 'HeartbeatEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is HeartbeatEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final phase = animationIndex % 20;
    // heartbeat rhythm: beat-beat-pause (on 0-2, off 3-5, on 6-8, off 9-19)
    final visible = phase <= 2 || (phase >= 6 && phase <= 8);
    if (!visible) {
      for (int r = 0; r < badgeHeight; r++) {
        for (int c = 0; c < badgeWidth; c++) {
          canvas[r][c] = false;
        }
      }
    }
  }
}
