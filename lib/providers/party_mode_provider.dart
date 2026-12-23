import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';

class PartyModeProvider with ChangeNotifier {
  bool _active = false;
  Timer? _timer;
  int _intervalSeconds = 5;
  int _currentIndex = 0;
  final _random = Random();

  bool get active => _active;
  int get intervalSeconds => _intervalSeconds;
  int get currentIndex => _currentIndex;

  void setInterval(int seconds) {
    _intervalSeconds = seconds.clamp(1, 60);
    if (_active) {
      _timer?.cancel();
      _startTimer();
    }
    notifyListeners();
  }

  void start(int totalModes) {
    _active = true;
    _currentIndex = _random.nextInt(totalModes);
    _startTimer(totalModes: totalModes);
    notifyListeners();
  }

  void stop() {
    _active = false;
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  void _startTimer({int totalModes = 16}) {
    _timer = Timer.periodic(Duration(seconds: _intervalSeconds), (_) {
      _currentIndex = _random.nextInt(totalModes);
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
