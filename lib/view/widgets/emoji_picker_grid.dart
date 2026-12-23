import 'package:badgemagic/constants.dart';
import 'package:badgemagic/providers/pixel_emoji_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class EmojiPickerGrid extends StatelessWidget {
  final ValueChanged<String>? onSelected;

  const EmojiPickerGrid({super.key, this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Selector<PixelEmojiProvider, String?>(
      selector: (_, p) => p.selectedEmoji,
      builder: (context, selectedEmoji, _) {
        final provider = context.read<PixelEmojiProvider>();
        return GridView.extent(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          maxCrossAxisExtent: 52,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          padding: const EdgeInsets.all(6),
          children: [
            for (final name in PixelEmojiProvider.emojis.keys)
              _EmojiTile(
                key: ValueKey(name),
                name: name,
                isSelected: selectedEmoji == name,
                onTap: () {
                  provider.selectEmoji(name);
                  onSelected?.call(name);
                },
              ),
          ],
        );
      },
    );
  }
}

class _EmojiTile extends StatelessWidget {
  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  const _EmojiTile({
    super.key,
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: name,
      child: Material(
        color: isSelected ? colorPrimary.withAlpha(25) : colorGlass,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isSelected ? colorPrimary : colorGlassBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: AspectRatio(
              aspectRatio: 1,
              child: RepaintBoundary(
                child: CustomPaint(painter: _EmojiPainter(name)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmojiPainter extends CustomPainter {
  final String name;

  const _EmojiPainter(this.name);

  static final _paint = Paint()..color = colorPrimary;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.shortestSide / PixelEmojiProvider.size;
    final grid = PixelEmojiProvider.gridFor(name);
    for (var r = 0; r < grid.length; r++) {
      for (var c = 0; c < grid[r].length; c++) {
        if (!grid[r][c]) continue;
        canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell * 0.9, cell * 0.9), _paint);
      }
    }
  }

  @override
  bool shouldRepaint(_EmojiPainter oldDelegate) => oldDelegate.name != name;
}
