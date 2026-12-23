import 'package:badgemagic/models/mode.dart';
import 'package:badgemagic/models/speed.dart';
import 'package:material_ui/material_ui.dart';

class BadgeTemplate {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final String defaultText;
  final Mode mode;
  final Speed speed;
  final bool flash;
  final bool marquee;

  const BadgeTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.defaultText,
    this.mode = Mode.left,
    this.speed = Speed.four,
    this.flash = false,
    this.marquee = false,
  });
}

class BadgeTemplateProvider with ChangeNotifier {
  static const templates = [
    BadgeTemplate(
      id: 'nametag',
      name: 'Name Tag',
      description: 'Simple scrolling name',
      icon: Icons.badge,
      defaultText: 'Your Name',
      mode: Mode.left,
      speed: Speed.three,
    ),
    BadgeTemplate(
      id: 'conference',
      name: 'Conference',
      description: 'Name with title below',
      icon: Icons.groups,
      defaultText: 'Jane Doe - Developer',
      mode: Mode.fixed,
      speed: Speed.one,
    ),
    BadgeTemplate(
      id: 'scroll_marquee',
      name: 'Marquee',
      description: 'Smooth scrolling with marquee effect',
      icon: Icons.text_rotation_none,
      defaultText: 'Hello World!',
      mode: Mode.left,
      speed: Speed.five,
      marquee: true,
    ),
    BadgeTemplate(
      id: 'alert',
      name: 'Alert',
      description: 'Flashing attention-grabber',
      icon: Icons.warning_amber,
      defaultText: 'NOTICE',
      mode: Mode.fixed,
      speed: Speed.six,
      flash: true,
    ),
    BadgeTemplate(
      id: 'party',
      name: 'Party',
      description: 'Animated celebration',
      icon: Icons.celebration,
      defaultText: 'PARTY!',
      mode: Mode.snowflake,
      speed: Speed.seven,
    ),
    BadgeTemplate(
      id: 'countdown_static',
      name: 'Event',
      description: 'Static event display',
      icon: Icons.event,
      defaultText: 'DEC 31',
      mode: Mode.picture,
      speed: Speed.one,
    ),
    BadgeTemplate(
      id: 'social',
      name: 'Social',
      description: 'Show your handle',
      icon: Icons.alternate_email,
      defaultText: '@yourhandle',
      mode: Mode.left,
      speed: Speed.four,
    ),
    BadgeTemplate(
      id: 'laser',
      name: 'Laser',
      description: 'Laser reveal effect',
      icon: Icons.flash_on,
      defaultText: 'LASER',
      mode: Mode.laser,
      speed: Speed.five,
    ),
  ];

  String? _selectedId;

  String? get selectedId => _selectedId;
  BadgeTemplate? get selected =>
      _selectedId == null ? null : getById(_selectedId!);

  BadgeTemplate? getById(String id) {
    try {
      return templates.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  void select(String id) {
    _selectedId = id;
    notifyListeners();
  }

  void clear() {
    _selectedId = null;
    notifyListeners();
  }
}
