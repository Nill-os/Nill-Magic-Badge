import 'dart:math';

import 'package:badgemagic/constants.dart';
import 'package:badgemagic/others/localization_service.dart';
import 'package:badgemagic/providers/animation_badge_provider.dart';
import 'package:badgemagic/view/widgets/gifview.dart';
import 'package:get_it/get_it.dart';
import 'package:badgemagic/view/widgets/animation_container.dart';
import 'package:badgemagic/view/widgets/effects_container.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class EffectTab extends StatelessWidget {
  const EffectTab({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = effectMap.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return SingleChildScrollView(
      child: Column(
        children: [
          Consumer<AnimationBadgeProvider>(
            builder: (context, provider, _) => Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              child: Row(
                children: [
                  Text('Speed', style: TextStyle(color: colorTextMuted, fontSize: 11.sp)),
                  SizedBox(width: 4.w),
                  Text('${provider.effectSpeed}',
                      style: TextStyle(color: colorPrimary, fontSize: 13.sp, fontWeight: FontWeight.bold)),
                  Expanded(
                    child: SliderTheme(
                      data: SliderThemeData(
                        activeTrackColor: colorPrimary,
                        inactiveTrackColor: colorBorder,
                        thumbColor: colorPrimary,
                        overlayColor: colorPrimary.withAlpha(40),
                        trackHeight: 3,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      ),
                      child: Slider(
                        min: 1,
                        max: 8,
                        divisions: 7,
                        value: provider.effectSpeed.toDouble(),
                        onChanged: (v) => provider.setEffectSpeed(v.round()),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (int r = 0; r < entries.length; r += 3)
            Row(
              children: [
                for (int c = r; c < min(r + 3, entries.length); c++)
                  Expanded(
                    child: EffectContainer(
                      effect: '',
                      effectName: effectNames[entries[c].key] ?? 'Effect',
                      index: entries[c].key,
                      icon: effectIcons[entries[c].key],
                    ),
                  ),
                for (int pad = 0; pad < r + 3 - min(r + 3, entries.length); pad++)
                  const Expanded(child: SizedBox()),
              ],
            ),
        ],
      ),
    );
  }
}

class GifAniContainer extends StatelessWidget {
  final String assetPath;
  final String label;
  final String? selectedGifPath;
  final VoidCallback onTap;

  const GifAniContainer({
    super.key,
    required this.assetPath,
    required this.label,
    required this.onTap,
    this.selectedGifPath,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AnimationBadgeProvider>(
      builder: (context, animProv, _) {
        final isSelected = animProv.isGifActive && selectedGifPath == assetPath;
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 4.h),
          height: 65.h,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: isSelected ? colorPrimary.withAlpha(25) : colorGlass,
                border: Border.all(
                  color: isSelected ? colorPrimary : colorGlassBorder,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Icon(
                      gifPreviewIcons[assetPath] ?? Icons.gif,
                      size: 36,
                      color: isSelected ? colorPrimary : colorTextMuted,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: 6.h),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 9.sp,
                        color: isSelected ? colorPrimary : colorTextMuted,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class AnimationGridContent extends StatelessWidget {
  final String? selectedGifPath;
  final ValueChanged<String>? onGifSelected;

  const AnimationGridContent({
    super.key,
    this.selectedGifPath,
    this.onGifSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = GetIt.instance.get<LocalizationService>().l10n;

    final items = <(String, Widget)>[
      for (final gif in presetGifs)
        (
          localizedGifLabel(l10n, gif['path']!),
          GifAniContainer(
            key: ValueKey('gif_${gif['path']}'),
            assetPath: gif['path']!,
            label: localizedGifLabel(l10n, gif['path']!),
            selectedGifPath: selectedGifPath,
            onTap: () => onGifSelected?.call(gif['path']!),
          ),
        ),
      (
        l10n.beatingHearts,
        AniContainer(
            key: const ValueKey('ani_18'),
            animation: null,
            icon: Icons.favorite,
            animationName: l10n.beatingHearts,
            index: 18)
      ),
      (
        l10n.brokenHearts,
        AniContainer(
            key: const ValueKey('ani_12'),
            animation: null,
            icon: Icons.heart_broken,
            animationName: l10n.brokenHearts,
            index: 12)
      ),
      (
        l10n.chevron,
        AniContainer(
            key: const ValueKey('ani_10'),
            animation: null,
            icon: Icons.chevron_left,
            animationName: l10n.chevron,
            index: 10)
      ),
      (
        l10n.cupid,
        AniContainer(
            key: const ValueKey('ani_13'),
            animation: null,
            icon: Icons.favorite_border,
            animationName: l10n.cupid,
            index: 13)
      ),
      (
        l10n.diagonal,
        AniContainer(
            key: const ValueKey('ani_16'),
            animation: null,
            icon: Icons.change_history,
            animationName: l10n.diagonal,
            index: 16)
      ),
      (
        l10n.diamond,
        AniContainer(
            key: const ValueKey('ani_11'),
            animation: null,
            icon: Icons.diamond,
            animationName: l10n.diamond,
            index: 11)
      ),
      (
        l10n.emergency,
        AniContainer(
            key: const ValueKey('ani_17'),
            animation: null,
            icon: Icons.warning,
            animationName: l10n.emergency,
            index: 17)
      ),
      (
        l10n.equalizer,
        AniContainer(
            key: const ValueKey('ani_20'),
            animation: null,
            icon: Icons.equalizer,
            animationName: l10n.equalizer,
            index: 20)
      ),
      (
        l10n.feet,
        AniContainer(
            key: const ValueKey('ani_14'),
            animation: null,
            icon: Icons.directions_walk,
            animationName: l10n.feet,
            index: 14)
      ),
      (
        l10n.fireworks,
        AniContainer(
            key: const ValueKey('ani_19'),
            animation: null,
            icon: Icons.celebration,
            animationName: l10n.fireworks,
            index: 19)
      ),
      (
        l10n.fishKiss,
        AniContainer(
            key: const ValueKey('ani_15'),
            animation: null,
            icon: Icons.set_meal,
            animationName: l10n.fishKiss,
            index: 15)
      ),
      (
        l10n.pacman,
        AniContainer(
            key: const ValueKey('ani_9'),
            animation: null,
            icon: Icons.sports_esports,
            animationName: l10n.pacman,
            index: 9)
      ),
    ]..sort((a, b) => a.$1.toLowerCase().compareTo(b.$1.toLowerCase()));

    return Column(
      children: [
        for (int r = 0; r < items.length; r += 3)
          Row(
            children: [
              for (int c = r; c < min(r + 3, items.length); c++)
                Expanded(child: items[c].$2),
            ],
          ),
      ],
    );
  }
}

class AnimationTab extends StatelessWidget {
  final String? selectedGifPath;
  final ValueChanged<String>? onGifSelected;

  const AnimationTab({super.key, this.selectedGifPath, this.onGifSelected});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: AnimationGridContent(
        selectedGifPath: selectedGifPath,
        onGifSelected: onGifSelected,
      ),
    );
  }
}
