import 'bible_verse.dart';

/// Abstract repository for retrieving Bible verses (Phase 4+ dataset & Phase 5 SQLite).
abstract class BibleRepository {
  Future<List<BibleVerse>> getChapterVerses(int bookId, int chapter);

  Future<BibleVerse?> getVerse(int bookId, int chapter, int verse);
}
