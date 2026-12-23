import 'package:badgemagic/others/byte_array_utils.dart';
import 'package:badgemagic/providers/multiline_text_provider.dart';
import 'package:badgemagic/providers/service_locator.dart';
import 'package:badgemagic/view/widgets/multiline_text_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

bool anyLit(List<List<bool>> grid, int from, int to) =>
    grid.sublist(from, to).any((row) => row.any((lit) => lit));

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupLocator();
  });

  test('downscaled glyphs have the requested height', () {
    for (final height in [3, 5]) {
      final glyph = MultilineTextProvider.scaleGlyph('A', height);
      expect(glyph.length, height);
      expect(anyLit(glyph, 0, height), isTrue);
    }
  });

  test('two lines occupy rows 0-4 and 6-10 with a blank row 5', () {
    final provider = MultilineTextProvider()
      ..setLineCount(2)
      ..setLine(0, 'HI')
      ..setLine(1, 'HI');
    final grid = provider.generateGrid();
    expect(grid.length, 11);
    expect(anyLit(grid, 0, 5), isTrue);
    expect(anyLit(grid, 5, 6), isFalse);
    expect(anyLit(grid, 6, 11), isTrue);
  });

  test('three lines leave rows 3 and 7 blank', () {
    final provider = MultilineTextProvider()
      ..setLineCount(3)
      ..setLine(0, 'A')
      ..setLine(1, 'B')
      ..setLine(2, 'C');
    final grid = provider.generateGrid();
    expect(anyLit(grid, 3, 4), isFalse);
    expect(anyLit(grid, 7, 8), isFalse);
    for (final start in [0, 4, 8]) {
      expect(anyLit(grid, start, start + 3), isTrue);
    }
  });

  test('line count is limited to 1 through 3 and keeps typed text', () {
    final provider = MultilineTextProvider()..setLineCount(9);
    expect(provider.lineCount, 3);
    provider.setLine(2, 'x');
    provider.setLineCount(0);
    expect(provider.lineCount, 1);
    expect(provider.lines.length, 1);
    provider.setLineCount(3);
    expect(provider.lines[2], 'x');
  });

  test('hex round-trips to an 11 row grid and empty text gives none', () async {
    final provider = MultilineTextProvider()..setLineCount(2);
    expect(await provider.generateHex(), isEmpty);
    provider.setLine(0, 'HELLO');
    final hex = await provider.generateHex();
    expect(hex, isNotEmpty);
    expect(hex.every((segment) => segment.length == 22), isTrue);
    final grid = hexStringToBool(hex.join());
    expect(anyLit(grid, 0, 5), isTrue);
    expect(anyLit(grid, 5, 11), isFalse);
  });

  testWidgets('editor shows one field per line', (tester) async {
    final provider = MultilineTextProvider();
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: provider,
      child: const MaterialApp(home: Scaffold(body: MultilineTextEditor())),
    ));
    expect(find.byType(TextField), findsOneWidget);
    await tester.tap(find.text('3'));
    await tester.pump();
    expect(find.byType(TextField), findsNWidgets(3));
    await tester.enterText(find.byType(TextField).last, 'z');
    expect(provider.lines[2], 'z');
  });
}
