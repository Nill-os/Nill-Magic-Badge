import 'dart:async';

import 'package:badgemagic/models/mode.dart';
import 'package:badgemagic/models/speed.dart';
import 'package:material_ui/material_ui.dart';

class AnimationFrame {
  final int id;
  final String text;
  final Mode mode;
  final Speed speed;
  final int durationMs;

  const AnimationFrame({
    required this.id,
    this.text = '',
    this.mode = Mode.left,
    this.speed = Speed.one,
    this.durationMs = 2000,
  });

  AnimationFrame copyWith(
          {String? text, Mode? mode, Speed? speed, int? durationMs}) =>
      AnimationFrame(
        id: id,
        text: text ?? this.text,
        mode: mode ?? this.mode,
        speed: speed ?? this.speed,
        durationMs: durationMs ?? this.durationMs,
      );
}

class AnimationBuilderProvider extends ChangeNotifier {
  static const int minDurationMs = 500;
  static const int maxDurationMs = 10000;

  final List<AnimationFrame> _frames = [];
  Timer? _timer;
  int _currentIndex = 0;
  int _nextId = 0;

  List<AnimationFrame> get frames => List.unmodifiable(_frames);
  bool get isPlaying => _timer != null;
  int get currentIndex => _currentIndex;
  AnimationFrame? get currentFrame =>
      _frames.isEmpty ? null : _frames[_currentIndex];

  void addFrame({String text = '', int durationMs = 2000}) {
    _frames.add(AnimationFrame(
      id: _nextId++,
      text: text,
      durationMs: durationMs.clamp(minDurationMs, maxDurationMs),
    ));
    notifyListeners();
  }

  void updateFrame(int id,
      {String? text, Mode? mode, Speed? speed, int? durationMs}) {
    final index = _frames.indexWhere((frame) => frame.id == id);
    if (index < 0) return;
    _frames[index] = _frames[index].copyWith(
      text: text,
      mode: mode,
      speed: speed,
      durationMs: durationMs?.clamp(minDurationMs, maxDurationMs),
    );
    notifyListeners();
  }

  void removeFrame(int id) {
    final index = _frames.indexWhere((frame) => frame.id == id);
    if (index < 0) return;
    _frames.removeAt(index);
    final removedCurrent = index == _currentIndex;
    if (index < _currentIndex) _currentIndex--;
    if (_currentIndex >= _frames.length) _currentIndex = 0;
    if (_frames.isEmpty) {
      _cancel();
    } else if (removedCurrent && isPlaying) {
      _schedule();
    }
    notifyListeners();
  }

  void play() {
    if (_frames.isEmpty) return;
    _currentIndex = 0;
    _schedule();
    notifyListeners();
  }

  void stop({bool notify = true}) {
    _cancel();
    _currentIndex = 0;
    if (notify) notifyListeners();
  }

  void _schedule() {
    _timer?.cancel();
    _timer =
        Timer(Duration(milliseconds: _frames[_currentIndex].durationMs), () {
      _currentIndex = (_currentIndex + 1) % _frames.length;
      _schedule();
      notifyListeners();
    });
  }

  void _cancel() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _cancel();
    super.dispose();
  }
}
