import 'package:material_ui/material_ui.dart';
import 'package:badgemagic/badge_animation/ani_left.dart';
import 'package:badgemagic/badge_animation/animation_abstract.dart';

enum DrawShape { freehand, line, square, rectangle, circle, triangle, fill }

class DrawBadgeProvider extends ChangeNotifier {
  final int rows = 11;
  final int cols = 44;

  List<List<bool>> _drawViewGrid =
      List.generate(11, (_) => List.generate(44, (_) => false));
  final List<List<bool?>> _previewGrid =
      List.generate(11, (_) => List.generate(44, (_) => null));
  final List<List<List<bool>>> _undoStack = [];
  final List<List<List<bool>>> _redoStack = [];

  bool isDrawing = true;
  DrawShape _selectedShape = DrawShape.freehand;
  BadgeAnimation currentAnimation = LeftAnimation();

  List<List<bool>> getDrawViewGrid() {
    return List.generate(
      rows,
      (i) => List.generate(
        cols,
        (j) {
          final preview = _previewGrid[i][j];
          return preview ?? _drawViewGrid[i][j];
        },
      ),
    );
  }

  DrawShape get selectedShape => _selectedShape;
  bool getIsDrawing() => isDrawing;
  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  void toggleIsDrawing(bool drawing) {
    isDrawing = drawing;
    notifyListeners();
  }

  void setShape(DrawShape shape) {
    _selectedShape = shape;
    notifyListeners();
  }

  void setCell(int row, int col, bool value, {bool preview = false}) {
    if (row >= 0 && row < rows && col >= 0 && col < cols) {
      if (preview) {
        _previewGrid[row][col] = value;
      } else {
        _drawViewGrid[row][col] = value;
        notifyListeners();
      }
    }
  }

  void refreshPreviewGrid() {
    notifyListeners();
  }

  void clearPreviewGrid() {
    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < cols; j++) {
        _previewGrid[i][j] = null;
      }
    }
  }

  void commitGridUpdate() {
    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < cols; j++) {
        if (_previewGrid[i][j] != null) {
          _drawViewGrid[i][j] = _previewGrid[i][j]!;
        }
      }
    }

    clearPreviewGrid();
    notifyListeners();
  }

  void resetDrawViewGrid() {
    _pushToUndoStack();
    _drawViewGrid =
        List.generate(rows, (_) => List.generate(cols, (_) => false));
    notifyListeners();
  }

  void updateDrawViewGrid(List<List<bool>> badgeData) {
    _pushToUndoStack();
    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < cols; j++) {
        _drawViewGrid[i][j] =
            (j < badgeData[0].length) ? badgeData[i][j] : false;
      }
    }
    notifyListeners();
  }

  GridPosition getGridPosition(Offset position, double cellSize) {
    final row = (position.dy / cellSize).floor();
    final col = (position.dx / cellSize).floor();
    return GridPosition(row, col);
  }

  void _pushToUndoStack() {
    _undoStack.add(_copyGrid(_drawViewGrid));
    _redoStack.clear();
  }

  void pushToUndoStack() {
    _pushToUndoStack();
  }

  void undo() {
    if (_undoStack.isNotEmpty) {
      _redoStack.add(_copyGrid(_drawViewGrid));
      _drawViewGrid = _undoStack.removeLast();
      notifyListeners();
    }
  }

  void redo() {
    if (_redoStack.isNotEmpty) {
      _undoStack.add(_copyGrid(_drawViewGrid));
      _drawViewGrid = _redoStack.removeLast();
      notifyListeners();
    }
  }

  void drawLine(int r0, int c0, int r1, int c1, bool value,
      {bool preview = false}) {
    int dr = (r1 - r0).abs();
    int dc = (c1 - c0).abs();
    int sr = r0 < r1 ? 1 : -1;
    int sc = c0 < c1 ? 1 : -1;
    int err = dr - dc;
    int r = r0, c = c0;
    while (true) {
      setCell(r, c, value, preview: preview);
      if (r == r1 && c == c1) break;
      int e2 = 2 * err;
      if (e2 > -dc) {
        err -= dc;
        r += sr;
      }
      if (e2 < dr) {
        err += dr;
        c += sc;
      }
    }
  }

  void floodFill(int row, int col, bool fillValue) {
    if (row < 0 || row >= rows || col < 0 || col >= cols) return;
    bool target = _drawViewGrid[row][col];
    if (target == fillValue) return;
    _pushToUndoStack();
    final queue = <(int, int)>[(row, col)];
    while (queue.isNotEmpty) {
      final (r, c) = queue.removeLast();
      if (r < 0 || r >= rows || c < 0 || c >= cols) continue;
      if (_drawViewGrid[r][c] != target) continue;
      _drawViewGrid[r][c] = fillValue;
      queue.add((r - 1, c));
      queue.add((r + 1, c));
      queue.add((r, c - 1));
      queue.add((r, c + 1));
    }
    notifyListeners();
  }

  List<List<bool>> _copyGrid(List<List<bool>> grid) {
    return grid.map((row) => List<bool>.from(row)).toList();
  }
}

class GridPosition {
  final int x;
  final int y;

  GridPosition(this.x, this.y);
}
