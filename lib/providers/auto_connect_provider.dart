import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AutoConnectProvider with ChangeNotifier {
  static const _keyEnabled = 'auto_connect_enabled';
  static const _keyDeviceId = 'auto_connect_device_id';
  static const _keyDeviceName = 'auto_connect_device_name';

  bool _enabled = false;
  String? _deviceId;
  String? _deviceName;
  bool _isLoaded = false;

  bool get enabled => _enabled;
  String? get deviceId => _deviceId;
  String? get deviceName => _deviceName;
  bool get isLoaded => _isLoaded;
  bool get hasDevice => _deviceId != null;

  AutoConnectProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool(_keyEnabled) ?? false;
    _deviceId = prefs.getString(_keyDeviceId);
    _deviceName = prefs.getString(_keyDeviceName);
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnabled, value);
    notifyListeners();
  }

  Future<void> saveDevice(String id, String name) async {
    _deviceId = id;
    _deviceName = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDeviceId, id);
    await prefs.setString(_keyDeviceName, name);
    notifyListeners();
  }

  Future<void> clearDevice() async {
    _deviceId = null;
    _deviceName = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyDeviceId);
    await prefs.remove(_keyDeviceName);
    notifyListeners();
  }
}
