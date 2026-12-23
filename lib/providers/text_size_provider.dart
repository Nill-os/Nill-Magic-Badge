import 'dart:math';
import 'package:material_ui/material_ui.dart';

List<List<bool>> applyWidthScale(List<List<bool>> glyph, int scale) {
  if (scale == 5) return glyph;
  final srcH = glyph.length;
  final srcW = glyph.first.length;

  if (scale < 5) {
    final factor = (scale + 1) / 6.0;
    final dstW = max(2, (srcW * factor).round());
    return List.generate(srcH, (r) {
      return List.generate(dstW, (c) {
        final src = ((c + 0.5) * srcW / dstW).floor().clamp(0, srcW - 1);
        return glyph[r][src];
      });
    });
  }

  final extra = scale - 5;
  final dstW = srcW + extra;
  return List.generate(srcH, (r) {
    return List.generate(dstW, (c) {
      final src = (c * srcW / dstW).floor().clamp(0, srcW - 1);
      if (glyph[r][src]) return true;
      if (src > 0 && glyph[r][src - 1] && extra >= 3) return true;
      return false;
    });
  });
}

List<List<bool>> applyHeightScale(List<List<bool>> glyph, int scale) {
  if (scale == 5) return glyph;
  final srcH = glyph.length;
  final srcW = glyph.first.length;

  if (scale < 5) {
    final factor = (scale + 1) / 6.0;
    final dstH = max(2, (srcH * factor).round());
    final scaled = List.generate(dstH, (r) {
      final src = ((r + 0.5) * srcH / dstH).floor().clamp(0, srcH - 1);
      return List<bool>.from(glyph[src]);
    });
    final padTop = (srcH - dstH) ~/ 2;
    final result = List.generate(srcH, (r) {
      if (r >= padTop && r < padTop + dstH) {
        return scaled[r - padTop];
      }
      return List.filled(srcW, false);
    });
    return result;
  }

  final factor = 1.0 + (scale - 5) * 0.1;
  final dstH = min(srcH, (srcH * factor).round());
  final contentH = srcH;
  final scaled = List.generate(dstH, (r) {
    final src = ((r + 0.5) * contentH / dstH).floor().clamp(0, contentH - 1);
    return List<bool>.from(glyph[src]);
  });
  final cropStart = (dstH - srcH) ~/ 2;
  return List.generate(srcH, (r) {
    final sr = r + cropStart;
    if (sr >= 0 && sr < dstH) return scaled[sr];
    return List.filled(srcW, false);
  });
}

class TextSizeProvider extends ChangeNotifier {
  int _widthScale = 5;
  int _heightScale = 5;
  int _emojiScale = 5;

  int get widthScale => _widthScale;
  int get heightScale => _heightScale;
  int get emojiScale => _emojiScale;

  void setWidthScale(int scale) {
    final clamped = scale.clamp(1, 10);
    if (clamped == _widthScale) return;
    _widthScale = clamped;
    notifyListeners();
  }

  void setHeightScale(int scale) {
    final clamped = scale.clamp(1, 10);
    if (clamped == _heightScale) return;
    _heightScale = clamped;
    notifyListeners();
  }

  void setEmojiScale(int scale) {
    final clamped = scale.clamp(1, 10);
    if (clamped == _emojiScale) return;
    _emojiScale = clamped;
    notifyListeners();
  }
}
