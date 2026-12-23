import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SendHistoryEntry {
  final String text;
  final String badgeDataJson;
  final DateTime sentAt;

  SendHistoryEntry({
    required this.text,
    required this.badgeDataJson,
    required this.sentAt,
  });

  Map<String, dynamic> toJson() => {
        'text': text,
        'badgeDataJson': badgeDataJson,
        'sentAt': sentAt.toIso8601String(),
      };

  factory SendHistoryEntry.fromJson(Map<String, dynamic> json) =>
      SendHistoryEntry(
        text: json['text'] as String,
        badgeDataJson: json['badgeDataJson'] as String,
        sentAt: DateTime.parse(json['sentAt'] as String),
      );
}

class SendHistoryProvider with ChangeNotifier {
  static const _key = 'send_history';
  static const _maxEntries = 20;

  List<SendHistoryEntry> _entries = [];
  bool _isLoaded = false;

  List<SendHistoryEntry> get entries => List.unmodifiable(_entries);
  bool get isLoaded => _isLoaded;

  SendHistoryProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key);
    if (raw != null) {
      _entries = raw
          .map((s) {
            try {
              return SendHistoryEntry.fromJson(
                  jsonDecode(s) as Map<String, dynamic>);
            } catch (_) {
              return null;
            }
          })
          .whereType<SendHistoryEntry>()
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

  Future<void> addEntry(String text, String badgeDataJson) async {
    _entries.removeWhere((e) => e.text == text);
    _entries.insert(
      0,
      SendHistoryEntry(
        text: text,
        badgeDataJson: badgeDataJson,
        sentAt: DateTime.now(),
      ),
    );
    if (_entries.length > _maxEntries) {
      _entries = _entries.sublist(0, _maxEntries);
    }
    await _save();
    notifyListeners();
  }

  Future<void> removeEntry(int index) async {
    if (index < 0 || index >= _entries.length) return;
    _entries.removeAt(index);
    await _save();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _entries.clear();
    await _save();
    notifyListeners();
  }
}
