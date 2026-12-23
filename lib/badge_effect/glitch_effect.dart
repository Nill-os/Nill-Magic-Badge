import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class GlitchEffect extends BadgeEffect {
  @override
  int get hashCode => 'GlitchEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is GlitchEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final phase = animationIndex % 12;
    if (phase >= 8) return;

    final glitchRow = ((animationIndex * 3 + 5) * 2654435761) % badgeHeight;
    final shift = (phase < 4) ? (phase + 1) : (8 - phase);
    for (int c = 0; c < badgeWidth; c++) {
      final src = (c + shift) % badgeWidth;
      canvas[glitchRow][c] = canvas[glitchRow][src];
    }

    final flipRow = ((animationIndex * 7 + 11) * 2654435761) % badgeHeight;
    for (int c = 0; c < badgeWidth; c++) {
      final hash = (c * 31 + animationIndex * 13) * 2654435761;
      if (hash % 8 == 0) canvas[flipRow][c] = !canvas[flipRow][c];
    }
  }
}
