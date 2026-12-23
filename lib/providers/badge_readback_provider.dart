import 'package:material_ui/material_ui.dart';

enum ReadbackState { idle, scanning, connecting, reading, done, error }

class BadgeReadbackProvider with ChangeNotifier {
  ReadbackState _state = ReadbackState.idle;
  List<List<bool>>? _grid;
  String? _errorMessage;

  ReadbackState get state => _state;
  List<List<bool>>? get grid => _grid;
  String? get errorMessage => _errorMessage;
  bool get hasData => _grid != null;

  void setState(ReadbackState state) {
    _state = state;
    notifyListeners();
  }

  void setGrid(List<List<bool>> grid) {
    _grid = grid;
    _state = ReadbackState.done;
    _errorMessage = null;
    notifyListeners();
  }

  void setError(String message) {
    _errorMessage = message;
    _state = ReadbackState.error;
    notifyListeners();
  }

  void clear() {
    _grid = null;
    _errorMessage = null;
    _state = ReadbackState.idle;
    notifyListeners();
  }
}
