import 'package:badgemagic/constants.dart';
import 'package:badgemagic/providers/text_size_provider.dart';
import 'package:material_ui/material_ui.dart';

class TextSizeSelector extends StatelessWidget {
  final TextSizeProvider provider;
  final VoidCallback onChanged;

  const TextSizeSelector({
    super.key,
    required this.provider,
    required this.onChanged,
  });

  Widget _buildSlider(String label, int value, ValueChanged<int> onSet) {
    return Row(
      children: [
        SizedBox(
          width: 18,
          child: Text(label,
              style: const TextStyle(color: colorTextMuted, fontSize: 11)),
        ),
        const SizedBox(width: 2),
        Text('$value',
            style: const TextStyle(
                color: colorPrimary,
                fontSize: 13,
                fontWeight: FontWeight.bold)),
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
              max: 10,
              divisions: 9,
              value: value.toDouble(),
              onChanged: (v) {
                onSet(v.round());
                onChanged();
              },
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSlider('W', provider.widthScale, provider.setWidthScale),
            _buildSlider('H', provider.heightScale, provider.setHeightScale),
            _buildSlider('E', provider.emojiScale, provider.setEmojiScale),
          ],
        ),
      ),
    );
  }
}
