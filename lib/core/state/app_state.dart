import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/favorites/domain/favorite_verse.dart';

/// Lightweight application state with local persistence via SharedPreferences.
class AppState extends ChangeNotifier {
  AppState([this._prefs]);

  static const String _keyIsTamil = 'is_tamil';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyFontSize = 'font_size';
  static const String _keyFavorites = 'favorites';
  static const String _keyLastReadBookId = 'last_read_book_id';
  static const String _keyLastReadChapter = 'last_read_chapter';

  SharedPreferences? _prefs;

  bool _isTamil = false;
  ThemeMode _themeMode = ThemeMode.system;
  double _fontSize = 18.0;
  List<FavoriteVerse> _favorites = [];
  int _currentTabIndex = 0;
  int _lastReadBookId = 43; // Default: John
  int _lastReadChapter = 1;

  bool get isTamil => _isTamil;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  double get fontSize => _fontSize;
  List<FavoriteVerse> get favorites => List.unmodifiable(_favorites);
  int get currentTabIndex => _currentTabIndex;
  int get lastReadBookId => _lastReadBookId;
  int get lastReadChapter => _lastReadChapter;

  /// Loads persisted preferences and favorites from SharedPreferences.
  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    _isTamil = _prefs!.getBool(_keyIsTamil) ?? false;
    final savedTheme = _prefs!.getString(_keyThemeMode);
    _themeMode = switch (savedTheme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _fontSize = (_prefs!.getDouble(_keyFontSize) ?? 18.0).clamp(14.0, 26.0);

    final rawFavorites = _prefs!.getStringList(_keyFavorites) ?? [];
    _favorites = rawFavorites
        .map((item) => FavoriteVerse.fromJsonString(item))
        .toList();
    _lastReadBookId = _prefs!.getInt(_keyLastReadBookId) ?? 43;
    _lastReadChapter = _prefs!.getInt(_keyLastReadChapter) ?? 1;
    notifyListeners();
  }

  Future<void> setLastRead(int bookId, int chapter) async {
    if (_lastReadBookId == bookId && _lastReadChapter == chapter) return;
    _lastReadBookId = bookId;
    _lastReadChapter = chapter;
    notifyListeners();
    await _prefs?.setInt(_keyLastReadBookId, bookId);
    await _prefs?.setInt(_keyLastReadChapter, chapter);
  }

  Future<void> setLanguage({required bool isTamil}) async {
    if (_isTamil == isTamil) return;
    _isTamil = isTamil;
    notifyListeners();
    await _prefs?.setBool(_keyIsTamil, isTamil);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs?.setString(_keyThemeMode, value);
  }

  Future<void> setFontSize(double size) async {
    final clamped = size.clamp(14.0, 26.0);
    if (_fontSize == clamped) return;
    _fontSize = clamped;
    notifyListeners();
    await _prefs?.setDouble(_keyFontSize, clamped);
  }

  void setTabIndex(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  bool isFavorite(String verseId) {
    return _favorites.any((v) => v.id == verseId);
  }

  Future<void> toggleFavorite(FavoriteVerse verse) async {
    final existingIndex = _favorites.indexWhere((v) => v.id == verse.id);
    if (existingIndex >= 0) {
      _favorites.removeAt(existingIndex);
    } else {
      _favorites.insert(0, verse);
    }
    notifyListeners();
    await _saveFavorites();
  }

  Future<void> removeFavorite(String verseId) async {
    _favorites.removeWhere((v) => v.id == verseId);
    notifyListeners();
    await _saveFavorites();
  }

  Future<void> _saveFavorites() async {
    final encoded = _favorites.map((v) => v.toJsonString()).toList();
    await _prefs?.setStringList(_keyFavorites, encoded);
  }
}

/// InheritedNotifier providing [AppState] to the widget tree.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
