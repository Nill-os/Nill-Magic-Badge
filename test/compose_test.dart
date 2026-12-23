import 'dart:typed_data';

import 'package:badgemagic/providers/compose_provider.dart';
import 'package:badgemagic/providers/custom_font_provider.dart';
import 'package:badgemagic/providers/service_locator.dart';
import 'package:badgemagic/view/compose_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Uint8List blackPng(int width, int height) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(0, 0, 0));
  return Uint8List.fromList(img.encodePng(image));
}

List<String> lit(List<List<bool>> grid) => [
      for (var r = 0; r < grid.length; r++)
        for (var c = 0; c < grid[r].length; c++)
          if (grid[r][c]) '$r,$c'
    ];

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    setupLocator();
  });

  test('empty composition is a blank 11 by 44 grid', () {
    final grid = ComposeProvider().generateGrid();
    expect(grid.length, 11);
    expect(grid.every((row) => row.length == 44), isTrue);
    expect(lit(grid), isEmpty);
  });

  test('image layer lands at x,y and keeps its aspect ratio', () {
    final provider = ComposeProvider();
    expect(provider.addImage(blackPng(20, 10), name: 'box'), isTrue);
    final id = provider.layers.single.id;
    provider.updateLayer(id, x: 3, y: 2, width: 4);
    expect(lit(provider.generateGrid()),
        ['2,3', '2,4', '2,5', '2,6', '3,3', '3,4', '3,5', '3,6']);
    expect(
        provider.addImage(Uint8List.fromList([1, 2, 3]), name: 'bad'), isFalse);
    expect(provider.layers.length, 1);
  });

  test('layers are OR-ed and clipped at the edges', () {
    final provider = ComposeProvider()
      ..addImage(blackPng(10, 10), name: 'a')
      ..addImage(blackPng(10, 10), name: 'b');
    final ids = [for (final layer in provider.layers) layer.id];
    provider.updateLayer(ids[0], x: 0, y: 0, width: 2);
    provider.updateLayer(ids[1], x: 1, y: 0, width: 2);
    expect(lit(provider.generateGrid()),
        ['0,0', '0,1', '0,2', '1,0', '1,1', '1,2']);
    provider.removeLayer(ids[0]);
    provider.updateLayer(ids[1], x: 43, y: -1);
    expect(lit(provider.generateGrid()), ['0,43']);
  });

  test('text layer respects position, width and font style', () async {
    final provider = ComposeProvider()..addText('H');
    final id = provider.layers.single.id;
    final base = lit(provider.generateGrid());
    expect(base, isNotEmpty);
    provider.updateLayer(id, x: 10);
    expect(
        lit(provider.generateGrid()),
        base.map((p) {
          final parts = p.split(',').map(int.parse).toList();
          return '${parts[0]},${parts[1] + 10}';
        }).toList());
    provider.updateLayer(id, x: 0, width: 2);
    expect(
        lit(provider.generateGrid())
            .every((p) => int.parse(p.split(',')[1]) < 2),
        isTrue);
    provider.updateLayer(id, width: 44);
    await getIt<CustomFontProvider>().selectFont('Bold');
    expect(lit(provider.generateGrid()).length, greaterThan(base.length));
    await getIt<CustomFontProvider>().selectFont('Classic');
  });

  testWidgets('screen adds a text layer, edits it and removes it',
      (tester) async {
    final provider = ComposeProvider();
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: provider,
      child: const MaterialApp(home: ComposeScreen()),
    ));
    await tester.tap(find.text('Add text'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Yo');
    await tester.pump();
    expect(provider.layers.single.content, 'Yo');
    expect(lit(provider.generateGrid()), isNotEmpty);
    expect(find.byType(Slider), findsNWidgets(3));
    await tester.tap(find.byTooltip('Remove layer'));
    await tester.pump();
    expect(provider.layers, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
