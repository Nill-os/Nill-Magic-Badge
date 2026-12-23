import 'dart:async';
import 'package:badgemagic/others/converters.dart';
import 'package:material_ui/material_ui.dart';

enum LiveModeType { none, clock, countdown }

class LiveModeProvider with ChangeNotifier {
  LiveModeType _mode = LiveModeType.none;
  Timer? _timer;
  DateTime? _countdownTarget;
  bool _use24h = true;
  bool _showSeconds = true;
  String _currentText = '';

  final Converters _converters = Converters();

  LiveModeType get mode => _mode;
  bool get active => _mode != LiveModeType.none;
  bool get use24h => _use24h;
  bool get showSeconds => _showSeconds;
  DateTime? get countdownTarget => _countdownTarget;
  String get currentText => _currentText;

  void setUse24h(bool value) {
    _use24h = value;
    notifyListeners();
  }

  void setShowSeconds(bool value) {
    _showSeconds = value;
    notifyListeners();
  }

  void startClock() {
    stop();
    _mode = LiveModeType.clock;
    _updateClock();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateClock());
    notifyListeners();
  }

  void startCountdown(DateTime target) {
    stop();
    _mode = LiveModeType.countdown;
    _countdownTarget = target;
    _updateCountdown();
    _timer =
        Timer.periodic(const Duration(seconds: 1), (_) => _updateCountdown());
    notifyListeners();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _mode = LiveModeType.none;
    _currentText = '';
    notifyListeners();
  }

  void _updateClock() {
    final now = DateTime.now();
    if (_use24h) {
      _currentText = _showSeconds
          ? '${_pad(now.hour)}:${_pad(now.minute)}:${_pad(now.second)}'
          : '${_pad(now.hour)}:${_pad(now.minute)}';
    } else {
      final h = now.hour % 12 == 0 ? 12 : now.hour % 12;
      final ampm = now.hour < 12 ? 'AM' : 'PM';
      _currentText = _showSeconds
          ? '$h:${_pad(now.minute)}:${_pad(now.second)} $ampm'
          : '$h:${_pad(now.minute)} $ampm';
    }
    notifyListeners();
  }

  void _updateCountdown() {
    if (_countdownTarget == null) return;
    final diff = _countdownTarget!.difference(DateTime.now());
    if (diff.isNegative) {
      _currentText = '00:00:00';
      stop();
      return;
    }
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    final seconds = diff.inSeconds % 60;
    if (hours > 99) {
      final days = diff.inDays;
      _currentText = '${days}d ${_pad(hours % 24)}h';
    } else {
      _currentText = '${_pad(hours)}:${_pad(minutes)}:${_pad(seconds)}';
    }
    notifyListeners();
  }

  Future<List<String>> getCurrentHex(bool isInverted) async {
    if (_currentText.isEmpty) return [];
    return _converters.messageTohex(_currentText, isInverted);
  }

  String _pad(int n) => n.toString().padLeft(2, '0');

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
