import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesProvider with ChangeNotifier {
  static const _key = 'favorite_badges';

  Set<String> _favorites = {};
  bool _isLoaded = false;

  Set<String> get favorites => Set.unmodifiable(_favorites);
  bool get isLoaded => _isLoaded;

  FavoritesProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key);
    if (raw != null) {
      _favorites = raw.toSet();
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _favorites.toList());
  }

  bool isFavorite(String badgeFilename) => _favorites.contains(badgeFilename);

  Future<void> toggle(String badgeFilename) async {
    if (_favorites.contains(badgeFilename)) {
      _favorites.remove(badgeFilename);
    } else {
      _favorites.add(badgeFilename);
    }
    await _save();
    notifyListeners();
  }

  Future<void> add(String badgeFilename) async {
    if (_favorites.add(badgeFilename)) {
      await _save();
      notifyListeners();
    }
  }

  Future<void> remove(String badgeFilename) async {
    if (_favorites.remove(badgeFilename)) {
      await _save();
      notifyListeners();
    }
  }

  List<String> sortWithFavorites(List<String> filenames) {
    final favs = <String>[];
    final rest = <String>[];
    for (final f in filenames) {
      if (_favorites.contains(f)) {
        favs.add(f);
      } else {
        rest.add(f);
      }
    }
    return [...favs, ...rest];
  }
}
