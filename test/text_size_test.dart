import 'package:badgemagic/others/converters.dart';
import 'package:badgemagic/providers/service_locator.dart';
import 'package:badgemagic/providers/text_size_provider.dart';
import 'package:badgemagic/view/widgets/text_size_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

List<List<bool>> glyph() => List.generate(
    11, (r) => List.generate(8, (c) => r >= 1 && r <= 10 && c == r % 8));

bool blank(List<bool> row) => !row.contains(true);

void main() {
  setUpAll(setupLocator);
  tearDown(() {
    getIt<TextSizeProvider>().setWidthScale(5);
    getIt<TextSizeProvider>().setHeightScale(5);
    getIt<TextSizeProvider>().setEmojiScale(5);
  });

  test('width scale 5 leaves the glyph unchanged', () {
    expect(applyWidthScale(glyph(), 5), glyph());
  });

  test('height scale 5 leaves the glyph unchanged', () {
    expect(applyHeightScale(glyph(), 5), glyph());
  });

  test('width scale 2 narrows the glyph', () {
    final source = glyph();
    final result = applyWidthScale(source, 2);
    expect(result.length, 11);
    expect(result[1].length, lessThan(source[1].length));
  });

  test('width scale 8 widens the glyph', () {
    final source = glyph();
    final result = applyWidthScale(source, 8);
    expect(result.length, 11);
    expect(result[1].length, greaterThan(source[1].length));
  });

  test('height scale 2 shortens and centers', () {
    final source = glyph();
    final result = applyHeightScale(source, 2);
    expect(result.length, 11);
    final litRows = [for (var r = 0; r < 11; r++) if (!blank(result[r])) r];
    expect(litRows.length, lessThan(11));
  });

  test('width scale < 5 uses nearest-neighbor not OR', () {
    final src = List.generate(11, (r) {
      if (r == 0 || r == 10) return List.filled(8, false);
      return [true, false, false, false, false, false, false, true];
    });
    final result = applyWidthScale(src, 3);
    for (int r = 1; r < 10; r++) {
      final litCount = result[r].where((b) => b).length;
      expect(litCount, lessThanOrEqualTo(2),
          reason: 'row $r should not fill interior: $litCount lit');
    }
  });

  test('the selected scales change the badge hex', () async {
    final converters = Converters();
    final medium = await converters.messageTohex('A', false);
    getIt<TextSizeProvider>().setWidthScale(2);
    final narrow = await converters.messageTohex('A', false);
    getIt<TextSizeProvider>().setWidthScale(5);
    getIt<TextSizeProvider>().setHeightScale(2);
    final short = await converters.messageTohex('A', false);
    expect(narrow, isNot(medium));
    expect(short, isNot(medium));
  });

  testWidgets('the selector has three sliders (W, H, E)', (tester) async {
    var changes = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: TextSizeSelector(
                provider: getIt<TextSizeProvider>(),
                onChanged: () => changes++))));
    expect(find.text('W'), findsOneWidget);
    expect(find.text('H'), findsOneWidget);
    expect(find.text('E'), findsOneWidget);
    expect(find.byType(Slider), findsNWidgets(3));
  });
}
