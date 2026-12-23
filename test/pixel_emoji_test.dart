import 'package:badgemagic/providers/pixel_emoji_provider.dart';
import 'package:badgemagic/view/widgets/emoji_picker_grid.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  test('every emoji is 11 distinct rows of 11 bits', () {
    expect(PixelEmojiProvider.emojis.length, greaterThanOrEqualTo(30));
    expect(PixelEmojiProvider.emojis.containsKey('octopus'), isTrue);
    final seen = <String>{};
    for (final entry in PixelEmojiProvider.emojis.entries) {
      final rows = entry.value;
      expect(rows.length, 11, reason: '${entry.key} should have 11 rows');
      for (final row in rows) {
        expect(int.parse(row, radix: 16), lessThan(1 << 11),
            reason: '${entry.key} row $row exceeds 11 bits');
      }
      expect(rows.any((row) => int.parse(row, radix: 16) != 0), isTrue,
          reason: '${entry.key} is all blank');
      expect(seen.add(rows.join()), isTrue,
          reason: '${entry.key} duplicates another emoji');
    }
  });

  test('grid maps the high bit to the left column', () {
    final grid = PixelEmojiProvider.gridFor('heart');
    expect(grid.length, 11);
    expect(grid.every((row) => row.length == 11), isTrue);
    for (final row in grid) {
      expect(row, row.reversed.toList());
    }
    expect(PixelEmojiProvider.gridFor('nope'), isEmpty);
    final note = PixelEmojiProvider.gridFor('music');
    expect(note[0][10], isTrue);
    expect(note[0][0], isFalse);
  });

  testWidgets('tapping a preview selects and reports it', (tester) async {
    final provider = PixelEmojiProvider();
    String? inserted;
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: provider,
      child: MaterialApp(
        home: Scaffold(
          body: EmojiPickerGrid(onSelected: (name) => inserted = name),
        ),
      ),
    ));
    await tester.tap(find.byTooltip('star'));
    expect(provider.selectedEmoji, 'star');
    expect(inserted, 'star');
  });
}
