import 'package:badgemagic/others/converters.dart';
import 'package:badgemagic/badge_effect/badge_effect_abstract.dart';
import 'package:badgemagic/badge_effect/invert_led_effect.dart';
import 'package:badgemagic/constants.dart';
import 'package:badgemagic/providers/animation_badge_provider.dart';
import 'package:badgemagic/providers/inline_image_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class EffectContainer extends StatelessWidget {
  final String effect;
  final String effectName;
  final int index;
  final IconData? icon;

  const EffectContainer({
    super.key,
    required this.effect,
    required this.effectName,
    required this.index,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final imageProvider =
        Provider.of<InlineImageProvider>(context, listen: false);
    final effectCardState =
        Provider.of<AnimationBadgeProvider>(context, listen: false);
    final badgeEffect = effectMap[index];

    return Selector<AnimationBadgeProvider, bool>(
      selector: (_, p) => p.isEffectActive(badgeEffect),
      builder: (context, isActive, _) => Container(
      margin: EdgeInsets.all(4.w),
      height: 75.h,
      child: GestureDetector(
        onTap: () {
          effectCardState.isEffectActive(badgeEffect)
              ? effectCardState.removeEffect(badgeEffect)
              : effectCardState.addEffect(badgeEffect);
          effectCardState.badgeAnimation(
            imageProvider.getController().text,
            Converters(),
            effectCardState.isEffectActive(InvertLEDEffect()),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: isActive ? colorPrimary.withAlpha(25) : colorGlass,
            border: Border.all(
              color: isActive ? colorPrimary : colorGlassBorder,
              width: isActive ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(child: _buildIcon(effectCardState, badgeEffect)),
              Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Text(
                  effectName,
                  style: TextStyle(
                    fontSize: 9.sp,
                    color: isActive ? colorPrimary : colorTextMuted,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildIcon(AnimationBadgeProvider state, BadgeEffect? badgeEffect) {
    final isActive = state.isEffectActive(badgeEffect);
    final color = isActive ? colorPrimary : colorTextMuted;
    if (icon != null) {
      return Icon(icon, size: 28, color: color);
    }
    if (effect.isNotEmpty) {
      return Image.asset(
        effect,
        fit: BoxFit.contain,
        color: color,
        colorBlendMode: BlendMode.srcIn,
      );
    }
    return Icon(Icons.auto_fix_high, size: 28, color: color);
  }
}
