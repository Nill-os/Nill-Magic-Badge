import 'dart:typed_data';

import 'package:badgemagic/providers/custom_font_provider.dart';
import 'package:badgemagic/providers/image_converter_provider.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:get_it/get_it.dart';

enum ComposeLayerType { text, image }

class ComposeLayer {
  final int id;
  final ComposeLayerType type;
  final String content;
  final int x;
  final int y;
  final int width;
  final Uint8List? imageBytes;
  final List<List<bool>> bitmap;

  const ComposeLayer({
    required this.id,
    required this.type,
    required this.content,
    this.x = 0,
    this.y = 0,
    required this.width,
    this.imageBytes,
    this.bitmap = const [],
  });
}

class ComposeProvider extends ChangeNotifier {
  static const int rows = 11;
  static const int columns = 44;

  final List<ComposeLayer> _layers = [];
  int _nextId = 0;

  List<ComposeLayer> get layers => List.unmodifiable(_layers);

  void addText(String text) {
    _layers.add(ComposeLayer(
      id: _nextId++,
      type: ComposeLayerType.text,
      content: text,
      width: columns,
    ));
    notifyListeners();
  }

  bool addImage(Uint8List bytes, {required String name, int width = 11}) {
    final bitmap = _rasterize(bytes, width);
    if (bitmap == null) return false;
    _layers.add(ComposeLayer(
      id: _nextId++,
      type: ComposeLayerType.image,
      content: name,
      width: width,
      imageBytes: bytes,
      bitmap: bitmap,
    ));
    notifyListeners();
    return true;
  }

  void updateLayer(int id, {String? content, int? x, int? y, int? width}) {
    final index = _layers.indexWhere((layer) => layer.id == id);
    if (index < 0) return;
    final layer = _layers[index];
    final newWidth = (width ?? layer.width).clamp(1, columns);
    final bytes = layer.imageBytes;
    _layers[index] = ComposeLayer(
      id: id,
      type: layer.type,
      content: content ?? layer.content,
      x: (x ?? layer.x).clamp(0, columns - 1),
      y: (y ?? layer.y).clamp(1 - rows, rows - 1),
      width: newWidth,
      imageBytes: bytes,
      bitmap: bytes != null && newWidth != layer.width
          ? _rasterize(bytes, newWidth) ?? layer.bitmap
          : layer.bitmap,
    );
    notifyListeners();
  }

  void removeLayer(int id) {
    _layers.removeWhere((layer) => layer.id == id);
    notifyListeners();
  }

  List<List<bool>> generateGrid() {
    final grid = List.generate(rows, (_) => List<bool>.filled(columns, false));
    for (final layer in _layers) {
      final bitmap = layer.type == ComposeLayerType.text
          ? _renderText(layer.content)
          : layer.bitmap;
      for (var r = 0; r < bitmap.length; r++) {
        final y = layer.y + r;
        if (y < 0 || y >= rows) continue;
        for (var c = 0; c < bitmap[r].length && c < layer.width; c++) {
          final x = layer.x + c;
          if (x < columns && bitmap[r][c]) grid[y][x] = true;
        }
      }
    }
    return grid;
  }

  List<List<bool>> _renderText(String text) {
    final font = GetIt.instance<CustomFontProvider>();
    final bitmap = List.generate(rows, (_) => <bool>[]);
    for (final char in text.split('')) {
      final glyph = font.getCharMatrix(char);
      for (var r = 0; r < glyph.length; r++) {
        bitmap[r].addAll(glyph[r]);
      }
    }
    return bitmap;
  }

  List<List<bool>>? _rasterize(Uint8List bytes, int width) {
    try {
      final image = img.decodeImage(bytes);
      if (image == null) return null;
      var targetColumns = width.clamp(1, columns);
      var targetRows =
          (targetColumns * image.height / image.width).round().clamp(1, 1000);
      if (targetRows > rows) {
        targetRows = rows;
        targetColumns =
            (rows * image.width / image.height).round().clamp(1, targetColumns);
      }
      return ImageToBadgeConverter.convertBytesToGrid(bytes,
          targetRows: targetRows, targetCols: targetColumns);
    } catch (_) {
      return null;
    }
  }
}
