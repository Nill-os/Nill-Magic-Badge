import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeWidgetProvider with ChangeNotifier {
  static const _keySlotIndex = 'widget_slot_index';
  static const _keyQuickText = 'widget_quick_text';
  static const _keyEnabled = 'widget_enabled';

  int _slotIndex = 0;
  String _quickText = '';
  bool _enabled = false;
  bool _isLoaded = false;

  int get slotIndex => _slotIndex;
  String get quickText => _quickText;
  bool get enabled => _enabled;
  bool get isLoaded => _isLoaded;

  HomeWidgetProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _slotIndex = prefs.getInt(_keySlotIndex) ?? 0;
    _quickText = prefs.getString(_keyQuickText) ?? '';
    _enabled = prefs.getBool(_keyEnabled) ?? false;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setSlotIndex(int index) async {
    _slotIndex = index.clamp(0, 7);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keySlotIndex, _slotIndex);
    notifyListeners();
  }

  Future<void> setQuickText(String text) async {
    _quickText = text;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyQuickText, text);
    notifyListeners();
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnabled, value);
    notifyListeners();
  }
}
