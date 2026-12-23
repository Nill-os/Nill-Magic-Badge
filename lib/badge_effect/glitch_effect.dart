import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';

class GlitchEffect extends BadgeEffect {
  @override
  int get hashCode => 'GlitchEffect'.hashCode;

  @override
  bool operator ==(Object other) => other is GlitchEffect;

  @override
  void processEffect(int animationIndex, List<List<bool>> canvas,
      int badgeHeight, int badgeWidth) {
    final phase = animationIndex % 16;
    if (phase >= 6) return;

    final glitchRow = ((animationIndex * 3 + 5) * 2654435761) % badgeHeight;
    final shift = (phase < 3) ? (phase + 1) : (6 - phase);
    final clampedShift = shift.clamp(-2, 2);
    final row = List<bool>.from(canvas[glitchRow]);
    for (int c = 0; c < badgeWidth; c++) {
      final src = c - clampedShift;
      canvas[glitchRow][c] =
          (src >= 0 && src < badgeWidth) ? row[src] : false;
    }

    final flipRow = ((animationIndex * 7 + 11) * 2654435761) % badgeHeight;
    if (flipRow != glitchRow) {
      for (int c = 0; c < badgeWidth; c++) {
        final hash = (c * 31 + animationIndex * 13) * 2654435761;
        if (hash % 16 == 0) canvas[flipRow][c] = !canvas[flipRow][c];
      }
    }
  }
}
