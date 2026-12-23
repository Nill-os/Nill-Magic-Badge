import 'package:badgemagic/others/converters.dart';
import 'package:badgemagic/others/data_to_bytearray_converter.dart';
import 'package:badgemagic/providers/custom_font_provider.dart';
import 'package:badgemagic/providers/service_locator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    setupLocator();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await getIt<CustomFontProvider>().selectFont('Classic');
  });

  int byte(List<String> rows, int r) => int.parse(rows[r], radix: 16);

  test('classic returns the existing glyph as 11 rows', () {
    final rows = getIt<CustomFontProvider>().getCharHex('A');
    expect(rows.length, 11);
    expect(rows.join(), DataToByteArrayConverter().charCodes['A']);
    expect(getIt<CustomFontProvider>().getCharHex('\u2603'), isEmpty);
  });

  test('bold ORs each row with itself shifted right', () async {
    final provider = getIt<CustomFontProvider>();
    final classic = provider.getCharHex('A');
    await provider.selectFont('Bold');
    final bold = provider.getCharHex('A');
    for (var r = 0; r < 11; r++) {
      expect(byte(bold, r), byte(classic, r) | (byte(classic, r) >> 1));
    }
    expect(bold, isNot(classic));
  });

  test('thin keeps only pixels with both neighbours set', () async {
    final provider = getIt<CustomFontProvider>();
    await provider.selectFont('Thin');
    final thin = provider.getCharHex('-');
    expect(byte(thin, 5), 0x7C);
    expect(byte(provider.getCharHex('A'), 3), 0x00);
  });

  test('selection persists and unknown names are ignored', () async {
    await getIt<CustomFontProvider>().selectFont('Bold');
    await getIt<CustomFontProvider>().selectFont('Comic');
    final restored = CustomFontProvider();
    await restored.loaded;
    expect(restored.selectedFont, 'Bold');
  });

  test('Converters renders text with the selected style', () async {
    final converters = Converters();
    final classic = await converters.messageTohex('HI', false);
    await getIt<CustomFontProvider>().selectFont('Bold');
    final bold = await converters.messageTohex('HI', false);
    expect(bold, isNot(classic));
  });
}
