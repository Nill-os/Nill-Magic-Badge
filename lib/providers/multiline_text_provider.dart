import 'package:badgemagic/others/converters.dart';
import 'package:badgemagic/others/data_to_bytearray_converter.dart';
import 'package:badgemagic/providers/custom_font_provider.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

class MultilineTextProvider extends ChangeNotifier {
  static const int maxLines = 3;
  static const int badgeRows = 11;
  static const Map<int, int> _lineHeights = {2: 5, 3: 3};
  static const double _coverage = 0.4;

  final List<String> _lines = List.filled(maxLines, '');
  int _lineCount = 1;

  int get lineCount => _lineCount;
  List<String> get lines => List.unmodifiable(_lines.take(_lineCount));

  void setLineCount(int count) {
    _lineCount = count.clamp(1, maxLines);
    notifyListeners();
  }

  void setLine(int index, String text) {
    _lines[index] = text;
    notifyListeners();
  }

  static List<List<bool>> glyphFor(String char) {
    final hex = GetIt.instance.isRegistered<CustomFontProvider>()
        ? GetIt.instance<CustomFontProvider>().getCharHex(char).join()
        : DataToByteArrayConverter().charCodes[char] ?? '';
    if (hex.isEmpty) return const [];
    return List.generate(badgeRows, (r) {
      final byte = int.parse(hex.substring(r * 2, r * 2 + 2), radix: 16);
      return List.generate(8, (c) => (byte >> (7 - c)) & 1 == 1);
    });
  }

  static List<List<bool>> scaleGlyph(String char, int height) {
    final glyph = glyphFor(char);
    if (glyph.isEmpty) return const [];
    final body = [for (var r = 1; r <= 9; r++) List<bool>.of(glyph[r])];
    for (var c = 0; c < 8; c++) {
      body.first[c] = body.first[c] || glyph[0][c];
      body.last[c] = body.last[c] || glyph[10][c];
    }
    final inked = [
      for (var c = 0; c < 8; c++)
        if (body.any((row) => row[c])) c
    ];
    if (inked.isEmpty) return List.generate(height, (_) => [false, false]);
    final left = inked.first;
    final sourceWidth = inked.last - left + 1;
    final proportional = (sourceWidth * height / body.length).round();
    final minimum = sourceWidth < 3 ? 1 : 3;
    final width = proportional < minimum ? minimum : proportional;
    final rowStep = body.length / height;
    final colStep = sourceWidth / width;

    double overlap(int cell, double from, double to) {
      final start = from > cell ? from : cell.toDouble();
      final end = to < cell + 1 ? to : cell + 1.0;
      return end > start ? end - start : 0;
    }

    bool lit(int y, int x) {
      var area = 0.0;
      for (var r = 0; r < body.length; r++) {
        for (var c = 0; c < sourceWidth; c++) {
          if (!body[r][left + c]) continue;
          area += overlap(r, y * rowStep, (y + 1) * rowStep) *
              overlap(c, x * colStep, (x + 1) * colStep);
        }
      }
      return area / (rowStep * colStep) >= _coverage;
    }

    return List.generate(
        height, (y) => [...List.generate(width, (x) => lit(y, x)), false]);
  }

  List<List<bool>> generateGrid() {
    final height = _lineHeights[_lineCount] ?? badgeRows;
    final rendered = [
      for (final text in lines) _renderLine(text, height),
    ];
    var width = 0;
    for (final line in rendered) {
      if (line.first.length > width) width = line.first.length;
    }
    final grid =
        List.generate(badgeRows, (_) => List<bool>.filled(width, false));
    for (var i = 0; i < rendered.length; i++) {
      final top = i * (height + 1);
      for (var r = 0; r < height; r++) {
        for (var c = 0; c < rendered[i][r].length; c++) {
          grid[top + r][c] = rendered[i][r][c];
        }
      }
    }
    return grid;
  }

  List<List<bool>> _renderLine(String text, int height) {
    final line = List.generate(height, (_) => <bool>[]);
    for (final char in text.split('')) {
      final glyph = height == badgeRows
          ? GetIt.instance<CustomFontProvider>().getCharMatrix(char)
          : scaleGlyph(char, height);
      if (glyph.isEmpty) continue;
      for (var r = 0; r < height; r++) {
        line[r].addAll(glyph[r]);
      }
    }
    return line;
  }

  Future<List<String>> generateHex() async {
    if (_lineCount == 1) {
      return Converters().messageTohex(_lines.first, false);
    }
    final grid = generateGrid();
    if (grid.first.isEmpty) return const [];
    return Converters.convertBitmapToLEDHex([
      for (final row in grid) [for (final lit in row) lit ? 1 : 0],
    ], false);
  }
}
