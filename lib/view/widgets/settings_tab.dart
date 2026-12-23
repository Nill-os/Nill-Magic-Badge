import 'package:badgemagic/constants.dart';
import 'package:badgemagic/providers/animation_badge_provider.dart';
import 'package:badgemagic/providers/badge_settings_provider.dart';
import 'package:badgemagic/providers/speed_dial_provider.dart';
import 'package:badgemagic/providers/text_size_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class SettingsTab extends StatelessWidget {
  final VoidCallback onTextSizeChanged;

  const SettingsTab({super.key, required this.onTextSizeChanged});

  static final _sliderTheme = SliderThemeData(
    activeTrackColor: colorPrimary,
    inactiveTrackColor: colorBorder,
    thumbColor: colorPrimary,
    overlayColor: colorPrimary.withAlpha(40),
    trackHeight: 3,
    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
  );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 2.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Selector<SpeedDialProvider, int>(
              selector: (_, p) => p.getOuterValue(),
              builder: (context, speed, _) => _CompactSlider(
                label: 'SPD',
                value: speed,
                min: 1,
                max: 8,
                divisions: 7,
                onChanged: (v) => context.read<SpeedDialProvider>().setDialValue(v),
              ),
            ),
            Selector<AnimationBadgeProvider, int>(
              selector: (_, p) => p.effectSpeed,
              builder: (context, effectSpeed, _) => _CompactSlider(
                label: 'FX',
                value: effectSpeed,
                min: 1,
                max: 8,
                divisions: 7,
                onChanged: (v) => context.read<AnimationBadgeProvider>().setEffectSpeed(v),
              ),
            ),
            Selector<BadgeSettingsProvider, int>(
              selector: (_, p) => p.holdFrames,
              builder: (context, hold, _) => _CompactSlider(
                label: 'HLD',
                value: hold,
                min: 0,
                max: 8,
                divisions: 8,
                onChanged: (v) => context.read<BadgeSettingsProvider>().setHoldFrames(v),
              ),
            ),
            ListenableBuilder(
              listenable: context.read<TextSizeProvider>(),
              builder: (context, _) {
                final tp = context.read<TextSizeProvider>();
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _CompactSlider(
                      label: 'W',
                      value: tp.widthScale,
                      min: 1,
                      max: 10,
                      divisions: 9,
                      onChanged: (v) {
                        tp.setWidthScale(v);
                        onTextSizeChanged();
                      },
                    ),
                    _CompactSlider(
                      label: 'H',
                      value: tp.heightScale,
                      min: 1,
                      max: 10,
                      divisions: 9,
                      onChanged: (v) {
                        tp.setHeightScale(v);
                        onTextSizeChanged();
                      },
                    ),
                    _CompactSlider(
                      label: 'E',
                      value: tp.emojiScale,
                      min: 1,
                      max: 10,
                      divisions: 9,
                      onChanged: (v) {
                        tp.setEmojiScale(v);
                        onTextSizeChanged();
                      },
                    ),
                  ],
                );
              },
            ),
            Divider(height: 1, color: colorBorder),
            SizedBox(height: 4.h),
            Consumer<BadgeSettingsProvider>(
              builder: (context, settings, _) => Wrap(
                spacing: 8.w,
                runSpacing: 2.h,
                children: [
                  _ToggleChip(
                    label: 'Center H',
                    icon: Icons.align_horizontal_center,
                    active: settings.centerHorizontal,
                    onTap: () => settings.setCenterHorizontal(!settings.centerHorizontal),
                  ),
                  _ToggleChip(
                    label: 'Center V',
                    icon: Icons.align_vertical_center,
                    active: settings.centerVertical,
                    onTap: () => settings.setCenterVertical(!settings.centerVertical),
                  ),
                  _ToggleChip(
                    label: 'Mirror',
                    icon: Icons.flip,
                    active: settings.mirrorHorizontal,
                    onTap: () => settings.setMirrorHorizontal(!settings.mirrorHorizontal),
                  ),
                  _ToggleChip(
                    label: 'Bold',
                    icon: Icons.format_bold,
                    active: settings.bold,
                    onTap: () => settings.setBold(!settings.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactSlider extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final int divisions;
  final ValueChanged<int> onChanged;

  const _CompactSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32.h,
      child: Row(
        children: [
          SizedBox(
            width: 28.w,
            child: Text(label,
                style: TextStyle(color: colorTextMuted, fontSize: 11.sp)),
          ),
          SizedBox(
            width: 20.w,
            child: Text('$value',
                style: TextStyle(
                    color: colorPrimary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: SliderTheme(
              data: SettingsTab._sliderTheme,
              child: Slider(
                min: min.toDouble(),
                max: max.toDouble(),
                divisions: divisions,
                value: value.toDouble(),
                onChanged: (v) => onChanged(v.round()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: active ? colorPrimary.withAlpha(25) : colorGlass,
          border: Border.all(
            color: active ? colorPrimary : colorGlassBorder,
            width: active ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: active ? colorPrimary : colorTextMuted),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                color: active ? colorPrimary : colorTextMuted,
                fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
