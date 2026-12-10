import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/bible_repository.dart';
import '../domain/bible_verse.dart';
import 'bible_books_data.dart';
import 'demo_scripture_data.dart';

/// Loads licensed English & Tamil Bible JSON assets from `assets/data/`,
/// falling back cleanly to demonstration placeholders when datasets are not yet bundled.
class AssetBibleRepository implements BibleRepository {
  static final AssetBibleRepository instance = AssetBibleRepository();

  AssetBibleRepository({
    AssetBundle? bundle,
    this.englishAssetPath = 'assets/data/bible_en.json',
    this.tamilAssetPath = 'assets/data/bible_ta.json',
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String englishAssetPath;
  final String tamilAssetPath;

  Map<String, String>? _englishIndex;
  Map<String, String>? _tamilIndex;
  bool _loaded = false;

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    _englishIndex = await _loadLanguageAsset(englishAssetPath);
    _tamilIndex = await _loadLanguageAsset(tamilAssetPath);
  }

  Future<Map<String, String>?> _loadLanguageAsset(String path) async {
    try {
      final raw = await _bundle.loadString(path);
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      final index = <String, String>{};
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final bookId = item['bookId'];
          final chapter = item['chapter'];
          final verse = item['verse'];
          final text = item['text'];
          if (bookId is int && chapter is int && verse is int && text is String) {
            index['$bookId:$chapter:$verse'] = text;
          }
        }
      }
      return index.isEmpty ? null : index;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<BibleVerse>> getChapterVerses(int bookId, int chapter) async {
    await _ensureLoaded();

    if (_englishIndex != null && _tamilIndex != null) {
      final prefix = '$bookId:$chapter:';
      final keys = _englishIndex!.keys
          .where((k) => k.startsWith(prefix))
          .toList()
        ..sort((a, b) {
          final va = int.parse(a.split(':').last);
          final vb = int.parse(b.split(':').last);
          return va.compareTo(vb);
        });

      if (keys.isNotEmpty) {
        return keys.map((key) {
          final verseNum = int.parse(key.split(':').last);
          return BibleVerse(
            bookId: bookId,
            chapter: chapter,
            verse: verseNum,
            englishText: _englishIndex![key] ?? '',
            tamilText: _tamilIndex![key] ?? '',
          );
        }).toList();
      }
    }

    // Fallback to clearly labelled demonstration placeholders
    final book = allBibleBooks.firstWhere(
      (b) => b.id == bookId,
      orElse: () => allBibleBooks.first,
    );
    return DemoScriptureData.getDemoVerses(book, chapter)
        .map(
          (v) => BibleVerse(
            bookId: bookId,
            chapter: chapter,
            verse: v.number,
            englishText: v.englishText,
            tamilText: v.tamilText,
          ),
        )
        .toList();
  }

  @override
  Future<BibleVerse?> getVerse(int bookId, int chapter, int verse) async {
    final verses = await getChapterVerses(bookId, chapter);
    for (final v in verses) {
      if (v.verse == verse) return v;
    }
    return null;
  }

  /// Searches across all 31,102 English and Tamil verses.
  Future<List<BibleVerse>> searchVerses(String query, {int limit = 50}) async {
    await _ensureLoaded();
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty || _englishIndex == null || _tamilIndex == null) {
      return [];
    }

    final results = <BibleVerse>[];
    for (final entry in _englishIndex!.entries) {
      final enText = entry.value;
      final taText = _tamilIndex![entry.key] ?? '';
      if (enText.toLowerCase().contains(trimmed) ||
          taText.toLowerCase().contains(trimmed)) {
        final parts = entry.key.split(':');
        results.add(
          BibleVerse(
            bookId: int.parse(parts[0]),
            chapter: int.parse(parts[1]),
            verse: int.parse(parts[2]),
            englishText: enText,
            tamilText: taText,
          ),
        );
        if (results.length >= limit) break;
      }
    }
    return results;
  }
}
