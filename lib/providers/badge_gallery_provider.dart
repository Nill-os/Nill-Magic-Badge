import 'dart:convert';
import 'package:badgemagic/models/mode.dart';
import 'package:badgemagic/models/speed.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GalleryBadge {
  final String id;
  final String name;
  final String author;
  final String text;
  final String category;
  final Mode mode;
  final Speed speed;
  final bool flash;
  final bool marquee;
  final int downloads;

  const GalleryBadge({
    required this.id,
    required this.name,
    required this.author,
    required this.text,
    required this.category,
    this.mode = Mode.left,
    this.speed = Speed.four,
    this.flash = false,
    this.marquee = false,
    this.downloads = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'author': author,
        'text': text,
        'category': category,
        'mode': mode.name,
        'speed': speed.name,
        'flash': flash,
        'marquee': marquee,
        'downloads': downloads,
      };
}

class BadgeGalleryProvider with ChangeNotifier {
  static const _keyDownloaded = 'gallery_downloaded';

  List<GalleryBadge> _badges = [];
  Set<String> _downloadedIds = {};
  String _selectedCategory = 'All';
  bool _isLoaded = false;

  List<GalleryBadge> get badges => _selectedCategory == 'All'
      ? List.unmodifiable(_badges)
      : List.unmodifiable(
          _badges.where((b) => b.category == _selectedCategory));
  List<String> get categories =>
      ['All', ..._badges.map((b) => b.category).toSet()];
  String get selectedCategory => _selectedCategory;
  bool get isLoaded => _isLoaded;

  bool isDownloaded(String id) => _downloadedIds.contains(id);

  BadgeGalleryProvider() {
    _loadBuiltIn();
  }

  Future<void> _loadBuiltIn() async {
    final prefs = await SharedPreferences.getInstance();
    _downloadedIds = (prefs.getStringList(_keyDownloaded) ?? []).toSet();

    _badges = const [
      GalleryBadge(
        id: 'g_hello',
        name: 'Hello World',
        author: 'Badge Magic',
        text: 'Hello World!',
        category: 'Basics',
        mode: Mode.left,
        speed: Speed.four,
      ),
      GalleryBadge(
        id: 'g_hacker',
        name: 'Hacker',
        author: 'Community',
        text: 'I am a HACKER',
        category: 'Tech',
        mode: Mode.laser,
        speed: Speed.five,
      ),
      GalleryBadge(
        id: 'g_love',
        name: 'Love',
        author: 'Community',
        text: 'I <3 You',
        category: 'Fun',
        mode: Mode.left,
        speed: Speed.three,
        marquee: true,
      ),
      GalleryBadge(
        id: 'g_defcon',
        name: 'DEF CON',
        author: 'Community',
        text: 'DEF CON',
        category: 'Events',
        mode: Mode.animation,
        speed: Speed.six,
        flash: true,
      ),
      GalleryBadge(
        id: 'g_hire_me',
        name: 'Hire Me',
        author: 'Community',
        text: 'HIRE ME!',
        category: 'Work',
        mode: Mode.left,
        speed: Speed.four,
        marquee: true,
      ),
      GalleryBadge(
        id: 'g_wifi_pass',
        name: 'WiFi Password',
        author: 'Community',
        text: 'WiFi: GuestNet / Pass: welcome123',
        category: 'Utility',
        mode: Mode.left,
        speed: Speed.two,
      ),
      GalleryBadge(
        id: 'g_birthday',
        name: 'Birthday',
        author: 'Community',
        text: 'Happy Birthday!',
        category: 'Fun',
        mode: Mode.snowflake,
        speed: Speed.five,
      ),
      GalleryBadge(
        id: 'g_do_not_disturb',
        name: 'Do Not Disturb',
        author: 'Community',
        text: 'DO NOT DISTURB',
        category: 'Work',
        mode: Mode.fixed,
        speed: Speed.one,
        flash: true,
      ),
    ];
    _isLoaded = true;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> markDownloaded(String id) async {
    _downloadedIds.add(id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyDownloaded, _downloadedIds.toList());
    notifyListeners();
  }
}
