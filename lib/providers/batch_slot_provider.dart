import 'package:badgemagic/models/mode.dart';
import 'package:badgemagic/models/speed.dart';
import 'package:material_ui/material_ui.dart';

class SlotConfig {
  String text;
  Mode mode;
  Speed speed;
  bool flash;
  bool marquee;
  bool enabled;

  SlotConfig({
    this.text = '',
    this.mode = Mode.left,
    this.speed = Speed.four,
    this.flash = false,
    this.marquee = false,
    this.enabled = false,
  });

  SlotConfig copyWith({
    String? text,
    Mode? mode,
    Speed? speed,
    bool? flash,
    bool? marquee,
    bool? enabled,
  }) =>
      SlotConfig(
        text: text ?? this.text,
        mode: mode ?? this.mode,
        speed: speed ?? this.speed,
        flash: flash ?? this.flash,
        marquee: marquee ?? this.marquee,
        enabled: enabled ?? this.enabled,
      );
}

class BatchSlotProvider with ChangeNotifier {
  static const maxSlots = 8;

  final List<SlotConfig> _slots =
      List.generate(maxSlots, (_) => SlotConfig());

  List<SlotConfig> get slots => List.unmodifiable(_slots);
  int get enabledCount => _slots.where((s) => s.enabled && s.text.isNotEmpty).length;

  void updateSlot(int index, SlotConfig config) {
    if (index < 0 || index >= maxSlots) return;
    _slots[index] = config;
    notifyListeners();
  }

  void setSlotText(int index, String text) {
    if (index < 0 || index >= maxSlots) return;
    _slots[index].text = text;
    _slots[index].enabled = text.isNotEmpty;
    notifyListeners();
  }

  void setSlotEnabled(int index, bool enabled) {
    if (index < 0 || index >= maxSlots) return;
    _slots[index].enabled = enabled;
    notifyListeners();
  }

  void setSlotMode(int index, Mode mode) {
    if (index < 0 || index >= maxSlots) return;
    _slots[index].mode = mode;
    notifyListeners();
  }

  void setSlotSpeed(int index, Speed speed) {
    if (index < 0 || index >= maxSlots) return;
    _slots[index].speed = speed;
    notifyListeners();
  }

  void clearAll() {
    for (int i = 0; i < maxSlots; i++) {
      _slots[i] = SlotConfig();
    }
    notifyListeners();
  }

  void loadFromSaved(int index, String text, Mode mode, Speed speed,
      bool flash, bool marquee) {
    if (index < 0 || index >= maxSlots) return;
    _slots[index] = SlotConfig(
      text: text,
      mode: mode,
      speed: speed,
      flash: flash,
      marquee: marquee,
      enabled: text.isNotEmpty,
    );
    notifyListeners();
  }

  List<SlotConfig> getEnabledSlots() =>
      _slots.where((s) => s.enabled && s.text.isNotEmpty).toList();
}
