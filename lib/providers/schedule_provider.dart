import 'dart:async';
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScheduleEntry {
  final String badgeFilename;
  final int durationMinutes;

  ScheduleEntry({required this.badgeFilename, required this.durationMinutes});

  Map<String, dynamic> toJson() => {
        'badgeFilename': badgeFilename,
        'durationMinutes': durationMinutes,
      };

  factory ScheduleEntry.fromJson(Map<String, dynamic> json) => ScheduleEntry(
        badgeFilename: json['badgeFilename'] as String,
        durationMinutes: json['durationMinutes'] as int,
      );
}

class ScheduleProvider with ChangeNotifier {
  static const _key = 'badge_schedule';

  List<ScheduleEntry> _entries = [];
  bool _active = false;
  int _currentIndex = 0;
  Timer? _timer;
  bool _isLoaded = false;

  List<ScheduleEntry> get entries => List.unmodifiable(_entries);
  bool get active => _active;
  int get currentIndex => _currentIndex;
  bool get isLoaded => _isLoaded;
  ScheduleEntry? get currentEntry =>
      _entries.isNotEmpty ? _entries[_currentIndex % _entries.length] : null;

  ScheduleProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key);
    if (raw != null) {
      _entries = raw
          .map((s) {
            try {
              return ScheduleEntry.fromJson(
                  jsonDecode(s) as Map<String, dynamic>);
            } catch (_) {
              return null;
            }
          })
          .whereType<ScheduleEntry>()
          .toList();
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      _entries.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<void> addEntry(String badgeFilename, {int durationMinutes = 5}) async {
    _entries.add(ScheduleEntry(
      badgeFilename: badgeFilename,
      durationMinutes: durationMinutes,
    ));
    await _save();
    notifyListeners();
  }

  Future<void> removeEntry(int index) async {
    if (index < 0 || index >= _entries.length) return;
    _entries.removeAt(index);
    if (_currentIndex >= _entries.length && _entries.isNotEmpty) {
      _currentIndex = 0;
    }
    await _save();
    notifyListeners();
  }

  Future<void> updateDuration(int index, int minutes) async {
    if (index < 0 || index >= _entries.length) return;
    _entries[index] = ScheduleEntry(
      badgeFilename: _entries[index].badgeFilename,
      durationMinutes: minutes.clamp(1, 1440),
    );
    await _save();
    notifyListeners();
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex--;
    final entry = _entries.removeAt(oldIndex);
    _entries.insert(newIndex, entry);
    await _save();
    notifyListeners();
  }

  void start() {
    if (_entries.isEmpty) return;
    _active = true;
    _currentIndex = 0;
    _scheduleNext();
    notifyListeners();
  }

  void stop() {
    _active = false;
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  void _scheduleNext() {
    _timer?.cancel();
    if (!_active || _entries.isEmpty) return;
    final entry = _entries[_currentIndex % _entries.length];
    _timer = Timer(Duration(minutes: entry.durationMinutes), () {
      _currentIndex = (_currentIndex + 1) % _entries.length;
      notifyListeners();
      _scheduleNext();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
