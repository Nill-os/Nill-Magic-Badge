import 'package:badgemagic/constants.dart';
import 'package:badgemagic/providers/animation_badge_provider.dart';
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
    return Padding(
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
        ],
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
