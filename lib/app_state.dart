import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/duaa_model.dart';

/// حالة التطبيق: الأدعية والمفضلة والعدّادات ووضع الإضاءة.
class AppState extends ChangeNotifier {
  AppState(this._prefs, this.duas)
      : _favorites = (_prefs.getStringList(_favoritesKey) ?? []).toSet(),
        _themeMode = ThemeMode.values.asNameMap()[_prefs.getString(_themeKey)] ??
            ThemeMode.system;

  static const _favoritesKey = 'favorites';
  static const _themeKey = 'themeMode';

  final SharedPreferences _prefs;
  final List<DuaaModel> duas;
  final Set<String> _favorites;
  final Map<String, int> _counts = {};
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;
  bool isFavorite(String id) => _favorites.contains(id);
  int countOf(String id) => _counts[id] ?? 0;

  List<DuaaModel> get favorites =>
      duas.where((d) => _favorites.contains(d.id)).toList();

  /// دعاء مختلف كل يوم.
  DuaaModel get duaaOfTheDay {
    final now = DateTime.now();
    final day = DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(2026))
        .inDays;
    final daily = duas.where((d) => !d.isPoetry).toList();
    return daily[day % daily.length];
  }

  void toggleFavorite(String id) {
    if (!_favorites.remove(id)) _favorites.add(id);
    _prefs.setStringList(_favoritesKey, _favorites.toList());
    notifyListeners();
  }

  void increment(String id) {
    _counts[id] = countOf(id) + 1;
    notifyListeners();
  }

  void resetCount(String id) {
    _counts.remove(id);
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _prefs.setString(_themeKey, mode.name);
    notifyListeners();
  }
}
