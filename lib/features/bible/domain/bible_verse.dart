/// Represents a single bilingual Bible verse from a licensed dataset.
class BibleVerse {
  const BibleVerse({
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.englishText,
    required this.tamilText,
  });

  final int bookId;
  final int chapter;
  final int verse;
  final String englishText;
  final String tamilText;
}
