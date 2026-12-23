import 'package:material_ui/material_ui.dart';

class BadgeSettingsProvider extends ChangeNotifier {
  bool _centerHorizontal = false;
  bool _centerVertical = false;
  bool _mirrorHorizontal = false;
  bool _bold = false;
  int _holdFrames = 0;

  bool get centerHorizontal => _centerHorizontal;
  bool get centerVertical => _centerVertical;
  bool get mirrorHorizontal => _mirrorHorizontal;
  bool get bold => _bold;
  int get holdFrames => _holdFrames;

  void setCenterHorizontal(bool v) {
    if (v == _centerHorizontal) return;
    _centerHorizontal = v;
    notifyListeners();
  }

  void setCenterVertical(bool v) {
    if (v == _centerVertical) return;
    _centerVertical = v;
    notifyListeners();
  }

  void setMirrorHorizontal(bool v) {
    if (v == _mirrorHorizontal) return;
    _mirrorHorizontal = v;
    notifyListeners();
  }

  void setBold(bool v) {
    if (v == _bold) return;
    _bold = v;
    notifyListeners();
  }

  void setHoldFrames(int v) {
    final clamped = v.clamp(0, 40);
    if (clamped == _holdFrames) return;
    _holdFrames = clamped;
    notifyListeners();
  }

  void applyPreEffects(List<List<bool>> canvas) {
    final rows = canvas.length;
    if (rows == 0) return;
    final cols = canvas[0].length;

    if (_bold) {
      for (int r = rows - 1; r >= 0; r--) {
        for (int c = cols - 1; c >= 0; c--) {
          if (canvas[r][c]) {
            if (c + 1 < cols) canvas[r][c + 1] = true;
            if (r + 1 < rows) canvas[r + 1][c] = true;
          }
        }
      }
    }

    if (_centerVertical) {
      int minRow = rows, maxRow = -1;
      for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
          if (canvas[r][c]) {
            if (r < minRow) minRow = r;
            if (r > maxRow) maxRow = r;
          }
        }
      }
      if (maxRow >= 0) {
        final contentHeight = maxRow - minRow + 1;
        if (contentHeight < rows) {
          final offset = (rows - contentHeight) ~/ 2 - minRow;
          if (offset != 0) {
            final copy = List.generate(rows, (r) => List.generate(cols, (c) {
              final src = r - offset;
              return src >= 0 && src < rows ? canvas[src][c] : false;
            }));
            for (int r = 0; r < rows; r++) {
              for (int c = 0; c < cols; c++) {
                canvas[r][c] = copy[r][c];
              }
            }
          }
        }
      }
    }

    if (_centerHorizontal) {
      int minCol = cols, maxCol = -1;
      for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
          if (canvas[r][c]) {
            if (c < minCol) minCol = c;
            if (c > maxCol) maxCol = c;
          }
        }
      }
      if (maxCol >= 0) {
        final contentWidth = maxCol - minCol + 1;
        if (contentWidth < cols) {
          final offset = (cols - contentWidth) ~/ 2 - minCol;
          if (offset != 0) {
            final copy = List.generate(rows, (r) => List.generate(cols, (c) {
              final src = c - offset;
              return src >= 0 && src < cols ? canvas[r][src] : false;
            }));
            for (int r = 0; r < rows; r++) {
              for (int c = 0; c < cols; c++) {
                canvas[r][c] = copy[r][c];
              }
            }
          }
        }
      }
    }
  }

  void applyPostEffects(List<List<bool>> canvas) {
    if (!_mirrorHorizontal) return;
    final rows = canvas.length;
    if (rows == 0) return;
    final cols = canvas[0].length;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols ~/ 2; c++) {
        final tmp = canvas[r][c];
        canvas[r][c] = canvas[r][cols - 1 - c];
        canvas[r][cols - 1 - c] = tmp;
      }
    }
  }
}
