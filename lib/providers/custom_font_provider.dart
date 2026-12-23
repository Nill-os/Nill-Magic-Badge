import 'package:badgemagic/others/app_logger.dart';
import 'package:badgemagic/others/data_to_bytearray_converter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomFontProvider extends ChangeNotifier {
  static const String classic = 'Classic';
  static const String bold = 'Bold';
  static const String thin = 'Thin';
  static const List<String> availableFonts = [classic, bold, thin];
  static const String _preferenceKey = 'custom_font_style';

  final Map<String, String> _charCodes = DataToByteArrayConverter().charCodes;
  String _selectedFont = classic;
  bool _chosen = false;
  late final Future<void> loaded = _load();

  CustomFontProvider() {
    loaded;
  }

  String get selectedFont => _selectedFont;

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_preferenceKey);
      if (!_chosen && saved != null && availableFonts.contains(saved)) {
        _selectedFont = saved;
        notifyListeners();
      }
    } catch (error) {
      logger.w('Could not load the font style: $error');
    }
  }

  Future<void> selectFont(String name) async {
    if (!availableFonts.contains(name)) return;
    _chosen = true;
    _selectedFont = name;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_preferenceKey, name);
    } catch (error) {
      logger.w('Could not save the font style: $error');
    }
  }

  List<int> _rows(String char) {
    final hex = _charCodes[char];
    if (hex == null) return const [];
    return List.generate(
        11, (r) => int.parse(hex.substring(r * 2, r * 2 + 2), radix: 16));
  }

  int _styled(int row) {
    switch (_selectedFont) {
      case bold:
        return row | (row >> 1);
      case thin:
        return row & (row << 1) & (row >> 1) & 0xFF;
      default:
        return row;
    }
  }

  List<String> getCharHex(String char) => [
        for (final row in _rows(char))
          _styled(row).toRadixString(16).padLeft(2, '0').toUpperCase(),
      ];

  List<List<bool>> getCharMatrix(String char) {
    final styled = [for (final row in _rows(char)) _styled(row)];
    if (styled.isEmpty) return const [];
    var inked = 0;
    for (final row in styled) {
      inked |= row;
    }
    if (inked == 0) return List.generate(11, (_) => [false, false, false]);
    final left = 8 - inked.bitLength;
    final right = 7 - ((inked & -inked).bitLength - 1);
    return [
      for (final row in styled)
        [for (var c = left; c <= right; c++) (row >> (7 - c)) & 1 == 1, false],
    ];
  }
}
