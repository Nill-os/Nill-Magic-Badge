import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SensorTriggerProvider with ChangeNotifier {
  static const _keyEnabled = 'sensor_trigger_enabled';
  static const _keySensitivity = 'sensor_trigger_sensitivity';

  bool _enabled = false;
  double _sensitivity = 15.0;
  bool _isLoaded = false;
  int _currentSlot = 0;
  int _totalSlots = 1;

  DateTime _lastTrigger = DateTime(2000);
  static const _cooldown = Duration(milliseconds: 800);

  bool get enabled => _enabled;
  double get sensitivity => _sensitivity;
  bool get isLoaded => _isLoaded;
  int get currentSlot => _currentSlot;

  SensorTriggerProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool(_keyEnabled) ?? false;
    _sensitivity = prefs.getDouble(_keySensitivity) ?? 15.0;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnabled, value);
    notifyListeners();
  }

  Future<void> setSensitivity(double value) async {
    _sensitivity = value.clamp(5.0, 50.0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keySensitivity, _sensitivity);
    notifyListeners();
  }

  void setTotalSlots(int total) {
    _totalSlots = max(1, total);
    if (_currentSlot >= _totalSlots) _currentSlot = 0;
  }

  bool onAccelerometerEvent(double x, double y, double z) {
    if (!_enabled) return false;
    final magnitude = sqrt(x * x + y * y + z * z);
    final now = DateTime.now();
    if (magnitude > _sensitivity && now.difference(_lastTrigger) > _cooldown) {
      _lastTrigger = now;
      _currentSlot = (_currentSlot + 1) % _totalSlots;
      notifyListeners();
      return true;
    }
    return false;
  }

  void reset() {
    _currentSlot = 0;
    notifyListeners();
  }
}
