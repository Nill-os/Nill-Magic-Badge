import 'dart:typed_data';

import 'package:badgemagic/models/data.dart';
import 'package:badgemagic/others/byte_array_utils.dart';
import 'package:badgemagic/others/converters.dart';
import 'package:badgemagic/providers/animation_badge_provider.dart';
import 'package:badgemagic/providers/image_converter_provider.dart';
import 'package:badgemagic/providers/service_locator.dart';
import 'package:badgemagic/view/image_badge_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

Uint8List png(int r, int g, int b, int a) {
  final image = img.Image(width: 44, height: 11, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(r, g, b, a));
  return img.encodePng(image);
}

int lit(List<List<bool>>? grid) =>
    grid!.expand((row) => row).where((v) => v).length;

List<List<bool>> corner() => List.generate(11,
    (r) => List.generate(44, (c) => r == 0 && c == 0 || r == 10 && c == 43));

void main() {
  setUpAll(setupLocator);

  test('threshold decides which pixels light up', () {
    final grey = png(100, 100, 100, 255);
    expect(
        lit(ImageToBadgeConverter.convertBytesToGrid(grey, threshold: 50)), 0);
    expect(lit(ImageToBadgeConverter.convertBytesToGrid(grey, threshold: 150)),
        484);
  });

  test('transparent pixels stay dark', () {
    expect(lit(ImageToBadgeConverter.convertBytesToGrid(png(0, 0, 0, 0))), 0);
  });

  test('a badge grid becomes 6 hex segments with the picture centred', () {
    final hex = imageGridToHex(corner());
    expect(hex.length, 6);
    final back = hexStringToBool(hex.join());
    expect(lit(back), 2);
    expect(back[0][2], isTrue);
    expect(back[10][45], isTrue);
  });

  test('an applied image survives empty text and yields to typed text',
      () async {
    final provider = AnimationBadgeProvider();
    final converters = Converters();
    final hex = imageGridToHex(corner());

    provider.setImage(hex);
    provider.badgeAnimation('', converters, false);
    await Future<void>.delayed(Duration.zero);
    expect(provider.imageHex, hex);
    expect(provider.getNewGrid(), hexStringToBool(hex.join()));

    provider.badgeAnimation('A', converters, false);
    await Future<void>.delayed(Duration.zero);
    expect(provider.imageHex, isNull);
    provider.stopAllAnimations();
  });

  test('an applied image is what gets transferred, inverted on request',
      () async {
    final provider = AnimationBadgeProvider();
    final hex = imageGridToHex(corner());
    provider.setImage(hex);
    final plain = provider.imageData(
        flash: true, marquee: false, invert: false, speed: 1);
    expect(plain!.messages.single.text, hex);
    expect(plain.messages.single.flash, isTrue);
    final inverted = provider.imageData(
        flash: false, marquee: false, invert: true, speed: 1);
    expect(inverted!.messages.single.text, isNot(hex));
    expect(Data.fromJson(plain.toJson()).messages.single.text, hex);
    provider.playGif([corner()]);
    expect(provider.imageHex, isNull);
    provider.stopAllAnimations();
  });

  testWidgets('the image screen previews, adjusts and returns the hex',
      (tester) async {
    List<String>? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            result = await Navigator.push<List<String>>(
              context,
              MaterialPageRoute(
                builder: (_) => ImageBadgeScreen(
                    pickImage: () async => png(100, 100, 100, 255)),
              ),
            );
          },
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pick image'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsOneWidget);
    await tester.tap(find.text('Apply to badge'));
    await tester.pumpAndSettle();
    expect(result, isNotNull);
    expect(lit(hexStringToBool(result!.join())), 484);
  });
}
