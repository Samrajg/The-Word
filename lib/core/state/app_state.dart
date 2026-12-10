import 'dart:convert';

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
  static const String _keyHighlights = 'highlights';
  static const String _keyReminderEnabled = 'reminder_enabled';
  static const String _keyReminderHour = 'reminder_hour';
  static const String _keyReminderMinute = 'reminder_minute';

  SharedPreferences? _prefs;

  bool _isTamil = false;
  ThemeMode _themeMode = ThemeMode.system;
  double _fontSize = 18.0;
  List<FavoriteVerse> _favorites = [];
  int _currentTabIndex = 0;
  int _lastReadBookId = 43; // Default: John
  int _lastReadChapter = 1;
  Map<String, String> _highlights = {};
  bool _reminderEnabled = false;
  int _reminderHour = 7;
  int _reminderMinute = 0;

  bool get isTamil => _isTamil;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  double get fontSize => _fontSize;
  List<FavoriteVerse> get favorites => List.unmodifiable(_favorites);
  int get currentTabIndex => _currentTabIndex;
  int get lastReadBookId => _lastReadBookId;
  int get lastReadChapter => _lastReadChapter;
  Map<String, String> get highlights => Map.unmodifiable(_highlights);
  bool get reminderEnabled => _reminderEnabled;
  int get reminderHour => _reminderHour;
  int get reminderMinute => _reminderMinute;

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
    final rawHighlights = _prefs!.getString(_keyHighlights);
    if (rawHighlights != null) {
      _highlights = Map<String, String>.from(
        jsonDecode(rawHighlights) as Map<String, dynamic>,
      );
    }
    _reminderEnabled = _prefs!.getBool(_keyReminderEnabled) ?? false;
    _reminderHour = _prefs!.getInt(_keyReminderHour) ?? 7;
    _reminderMinute = _prefs!.getInt(_keyReminderMinute) ?? 0;
    notifyListeners();
  }

  String? highlightFor(String verseId) => _highlights[verseId];

  Future<void> setHighlight(String verseId, String? colorKey) async {
    if (colorKey == null) {
      _highlights.remove(verseId);
    } else {
      _highlights[verseId] = colorKey;
    }
    notifyListeners();
    await _prefs?.setString(_keyHighlights, jsonEncode(_highlights));
  }

  Future<void> setReminder({
    required bool enabled,
    int? hour,
    int? minute,
  }) async {
    _reminderEnabled = enabled;
    if (hour != null) _reminderHour = hour;
    if (minute != null) _reminderMinute = minute;
    notifyListeners();
    await _prefs?.setBool(_keyReminderEnabled, _reminderEnabled);
    await _prefs?.setInt(_keyReminderHour, _reminderHour);
    await _prefs?.setInt(_keyReminderMinute, _reminderMinute);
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
