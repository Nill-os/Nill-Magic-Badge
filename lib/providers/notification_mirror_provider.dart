import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationMirrorProvider with ChangeNotifier {
  static const _keyEnabled = 'notification_mirror_enabled';
  static const _keyShowAppName = 'notification_mirror_show_app';
  static const _keyMaxLength = 'notification_mirror_max_length';

  bool _enabled = false;
  bool _showAppName = false;
  int _maxLength = 128;
  String _lastNotification = '';
  String _lastAppName = '';
  DateTime? _lastReceived;
  bool _isLoaded = false;

  bool get enabled => _enabled;
  bool get showAppName => _showAppName;
  int get maxLength => _maxLength;
  String get lastNotification => _lastNotification;
  String get lastAppName => _lastAppName;
  DateTime? get lastReceived => _lastReceived;
  bool get isLoaded => _isLoaded;
  bool get hasNotification => _lastNotification.isNotEmpty;

  String get displayText {
    if (_lastNotification.isEmpty) return '';
    if (_showAppName && _lastAppName.isNotEmpty) {
      return '$_lastAppName: $_lastNotification';
    }
    return _lastNotification;
  }

  NotificationMirrorProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool(_keyEnabled) ?? false;
    _showAppName = prefs.getBool(_keyShowAppName) ?? false;
    _maxLength = prefs.getInt(_keyMaxLength) ?? 128;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnabled, value);
    notifyListeners();
  }

  Future<void> setShowAppName(bool value) async {
    _showAppName = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyShowAppName, value);
    notifyListeners();
  }

  Future<void> setMaxLength(int value) async {
    _maxLength = value.clamp(16, 512);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyMaxLength, _maxLength);
    notifyListeners();
  }

  void onNotificationReceived(String appName, String text) {
    if (!_enabled) return;
    _lastAppName = appName;
    _lastNotification =
        text.length > _maxLength ? text.substring(0, _maxLength) : text;
    _lastReceived = DateTime.now();
    notifyListeners();
  }

  void clear() {
    _lastNotification = '';
    _lastAppName = '';
    _lastReceived = null;
    notifyListeners();
  }
}
